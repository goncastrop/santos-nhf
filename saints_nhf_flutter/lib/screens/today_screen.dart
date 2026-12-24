import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../credits.dart';
import '../notifications.dart';
import '../state/app_state.dart';
import '../state/local_cache.dart';
import '../theme.dart';
import '../utils/album.dart';
import '../utils/feast.dart';
import '../widgets/card_reveal.dart';
import '../widgets/common.dart';
import '../widgets/daily_quiz_card.dart';
import '../widgets/holiness_card.dart';
import '../widgets/patch_notes.dart';
import '../widgets/patron_card.dart';
import '../widgets/policy_notice.dart';
import '../widgets/saint_card.dart';
import '../widgets/share_card.dart';
import 'prizes_screen.dart';
import 'saint_detail_screen.dart';

/// The daily card: claim it, see it, and glance at the collection.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _claiming = false;
  bool _revealed = false;
  CollectedCard? _justClaimed;

  bool _starterScheduled = false;
  String? _day;

  /// El total de santos para el que ya se miró si hay que festejar, así
  /// cada aviso de AppState no vuelve a leer el disco.
  int? _celebrationCheckedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // After midnight the card claimed yesterday is no longer today's card.
    final day = AppState.of(context).day;
    if (_day != null && _day != day) {
      _justClaimed = null;
      _revealed = false;
    }
    _day = day;
    // Runs whenever AppState notifies; the starter cards arrive with the
    // first successful load, which may happen after this screen is built.
    _maybeShowStarter();
    _maybeCelebrate();
  }

  /// Festeja una vez el álbum completo, venga la última carta de donde venga
  /// (la del día, un código o la trivia en vivo), y otra vez si el catálogo
  /// crece y lo vuelve a completar.
  Future<void> _maybeCelebrate() async {
    final state = AppState.of(context);
    final overview = state.overview;
    final user = state.userId;
    if (overview == null || user == null) return;
    final total = overview.totalPublished;
    if (!isAlbumComplete(overview.cards.length, total)) return;
    if (_celebrationCheckedFor == total) return;
    _celebrationCheckedFor = total;

    final cache = LocalCache();
    final celebrated = await cache.albumCelebrated(user);
    if (celebrated != null && celebrated >= total) return;
    await cache.markAlbumCelebrated(user, total);
    // Si la última carta se acaba de revelar, el festejo espera a que
    // termine el giro.
    if (_justClaimed != null) {
      await Future<void>.delayed(const Duration(milliseconds: 2400));
    }
    if (!mounted) return;
    final cards = AppState.of(context).overview?.cards ?? overview.cards;
    await showDialog<void>(
      context: context,
      builder: (_) => _AlbumCompleteDialog(cards: cards, total: total),
    );
  }

  void _maybeShowStarter() {
    final state = AppState.of(context);
    if (_starterScheduled || state.pendingStarterCards.isEmpty) return;
    _starterScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cards = state.pendingStarterCards;
      state.consumeStarterCards();
      _starterScheduled = false;
      if (cards.isEmpty) return;
      showDialog<void>(
        context: context,
        builder: (_) => _StarterPackDialog(cards: cards),
      );
    });
  }

  Future<void> _claim() async {
    final state = AppState.of(context);
    setState(() => _claiming = true);
    try {
      final result = await state.claimDaily();
      if (!mounted) return;
      setState(() {
        _justClaimed = result.card;
        _revealed = true;
      });
      if (result.isFeastDay) {
        showMessage(
          context,
          '¡Hoy es la fiesta de ${result.card.saint.name}!',
        );
      }
      // Después de ver la carta, no encima de la animación.
      unawaited(
        Future<void>.delayed(const Duration(seconds: 3), () async {
          if (!mounted) return;
          await Notifications.instance.offer(
            context,
            why:
                'Cada día te espera una carta nueva. Te recordamos a la '
                'mañana si todavía no la abriste, y te avisamos de tus '
                'duelos.',
          );
          if (mounted) await AppState.of(context).syncDailyReminder();
        }),
      );
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  Future<void> _redeem() async {
    final state = AppState.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _RedeemDialog(),
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    try {
      final card = await state.redeem(code);
      if (!mounted) return;
      setState(() {
        _justClaimed = card;
        _revealed = true;
      });
      showMessage(context, '¡Desbloqueaste a ${card.saint.name}!');
    } on CollectionException catch (e) {
      // Con el álbum completo no hay carta que dar, pero no es un error de
      // quien canjea: el código no se gasta.
      if (!mounted) return;
      if (e.code == CollectionErrorCode.noCardsLeft) {
        showMessage(
          context,
          'Ya tenés todas las cartas, así que este código no tiene ninguna '
          'para darte. No se gastó.',
        );
      } else {
        showMessage(context, friendlyError(e), error: true);
      }
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final overview = state.overview;
    final textTheme = Theme.of(context).textTheme;
    if (overview == null) return const LoadingView();

    final todayCard = _justClaimed ?? overview.todayCard;
    final saintsOfToday = state.saintsOfToday(nowInArgentina());
    final cardWidth = (MediaQuery.sizeOf(context).width - 48).clamp(
      200.0,
      260.0,
    );

    return RefreshIndicator(
      color: Palette.gold,
      backgroundColor: Palette.inkRaised,
      onRefresh: state.loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          if (state.userId case final user?)
            PolicyNotice(
              user: user,
              newAccount: state.pendingStarterCards.isNotEmpty,
            ),
          if (state.prizesToClaim.isNotEmpty) ...[
            PrizeBanner(prizes: state.prizesToClaim),
            const SizedBox(height: 16),
          ],
          Center(child: Text(todayLong(), style: textTheme.bodyMedium)),
          const SizedBox(height: 6),
          if (saintsOfToday.isNotEmpty) ...[
            Center(
              child: Text(
                'Hoy la Iglesia celebra a '
                '${saintsOfToday.map((s) => s.name).join(' y ')}',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  color: Palette.goldLight,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: todayCard != null
                ? _RevealedCard(
                    card: todayCard,
                    width: cardWidth,
                    revealed: _justClaimed == null || _revealed,
                    animate: _justClaimed != null,
                  )
                : overview.canClaimToday
                ? _ClaimCard(
                    width: cardWidth,
                    claiming: _claiming,
                    onClaim: _claim,
                  )
                : _AlbumComplete(
                    width: cardWidth,
                    cards: overview.cards,
                    completedAt: overview.albumCompletedAt,
                  ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: _redeem,
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: const Text('Tengo un código del programa'),
            ),
          ),
          const SizedBox(height: 20),
          if (state.patrons case final patrons?) ...[
            PatronSection(status: patrons, today: nowInArgentina()),
            const SizedBox(height: 24),
          ],
          AlbumProgress(
            owned: overview.cards.length,
            total: overview.totalPublished,
          ),
          const SizedBox(height: 24),
          const DailyQuizCard(),
          const SizedBox(height: 24),
          HolinessCard(day: state.day),
          const SizedBox(height: 24),
          if (overview.cards.isNotEmpty) ...[
            const Eyebrow('Últimas cartas'),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: overview.cards.length.clamp(0, 10),
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final card = overview.cards[i];
                  return GestureDetector(
                    onTap: () => SaintDetailScreen.open(context, card.saint.id),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SaintCard(
                        saint: card.saint,
                        scores: card.scores,
                        width: 115,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          // Only admins see the patch notes.
          if (state.isAdmin &&
              state.patchNotes != null &&
              state.patchNotes!.isNotEmpty) ...[
            const SizedBox(height: 24),
            PatchNotes(entries: state.patchNotes!),
          ],
        ],
      ),
    );
  }
}

class _RedeemDialog extends StatefulWidget {
  const _RedeemDialog();

  @override
  State<_RedeemDialog> createState() => _RedeemDialogState();
}

class _RedeemDialogState extends State<_RedeemDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Código del programa'),
      content: TextField(
        controller: _code,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(hintText: 'Ej.: NHF-2026'),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _code.text),
          child: const Text('CANJEAR'),
        ),
      ],
    );
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({
    required this.width,
    required this.claiming,
    required this.onClaim,
  });

  final double width;
  final bool claiming;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Eyebrow('Carta del día'),
        const SizedBox(height: 16),
        _Breathing(child: SaintCardBack(width: width)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: claiming ? null : onClaim,
          icon: claiming
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome_rounded),
          label: const Text('REVELAR LA CARTA DE HOY'),
        ),
        const SizedBox(height: 8),
        Text(
          'Una carta nueva por día. Si hoy es la fiesta de un santo, es la suya.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Palette.parchmentDim,
          ),
        ),
      ],
    );
  }
}

class _RevealedCard extends StatelessWidget {
  const _RevealedCard({
    required this.card,
    required this.width,
    required this.revealed,
    required this.animate,
  });

  final CollectedCard card;
  final double width;
  final bool revealed;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final front = SaintCard(
      saint: card.saint,
      scores: card.scores,
      width: width,
    );
    return Column(
      children: [
        const Eyebrow('Tu carta de hoy'),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => SaintDetailScreen.open(context, card.saint.id),
          child: animate
              ? CardReveal(card: card, width: width, revealed: revealed)
              : front,
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => SaintDetailScreen.open(context, card.saint.id),
          icon: const Icon(Icons.auto_stories_outlined, size: 18),
          label: const Text('CONOCER SU VIDA'),
        ),
      ],
    );
  }
}

/// El lugar de la carta del día cuando ya no quedan cartas por recibir: el
/// santo que la Iglesia celebra hoy o, si no hay ninguno, uno de la colección
/// para releer, distinto cada día.
class _AlbumComplete extends StatelessWidget {
  const _AlbumComplete({
    required this.width,
    required this.cards,
    required this.completedAt,
  });

  final double width;
  final List<CollectedCard> cards;
  final DateTime? completedAt;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final textTheme = Theme.of(context).textTheme;
    final now = nowInArgentina();
    final feastCard = state
        .saintsOfToday(now)
        .map((s) => state.cardFor(s.id))
        .nonNulls
        .firstOrNull;
    final card = feastCard ?? cardToReread(cards, now);
    if (card == null) return const SizedBox.shrink();
    final saint = card.saint;

    return Column(
      children: [
        Eyebrow(feastCard != null ? 'Su fiesta es hoy' : 'Para releer hoy'),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => SaintDetailScreen.open(context, saint.id),
          child: SaintCard(saint: saint, scores: card.scores, width: width),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => SaintDetailScreen.open(context, saint.id),
              icon: const Icon(Icons.auto_stories_outlined, size: 18),
              label: const Text('CONOCER SU VIDA'),
            ),
            if (saint.youtubeUrl != null)
              FilledButton.icon(
                onPressed: () =>
                    openShowLink(context, saint.id, saint.youtubeUrl!),
                icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                label: const Text('VER EN EL PROGRAMA'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (completedAt case final at?) ...[
          Text(
            'Completaste el álbum el ${dateLong(at)}.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: Palette.goldLight),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          'Tu álbum está completo: cada día te traemos a uno de tus santos. '
          'Cuando el programa presente uno nuevo, su carta aparecerá acá.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: Palette.parchmentDim),
        ),
        const SizedBox(height: 8),
        _ShareAlbumButton(cards: cards, total: cards.length),
      ],
    );
  }
}

class _ShareAlbumButton extends StatelessWidget {
  const _ShareAlbumButton({required this.cards, required this.total});

  final List<CollectedCard> cards;
  final int total;

  @override
  Widget build(BuildContext context) => ShareImageButton(
    capture: (context) =>
        captureAlbumComplete(context, cards: cards, total: total),
    fileName: 'album-completo',
    text:
        'Completé el álbum de El santo del día de $programName: '
        'los $total santos.',
    subject: 'Álbum completo',
    label: 'COMPARTIR EL ÁLBUM',
  );
}

class _AlbumCompleteDialog extends StatelessWidget {
  const _AlbumCompleteDialog({required this.cards, required this.total});

  final List<CollectedCard> cards;
  final int total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Eyebrow('Álbum completo'),
            const SizedBox(height: 8),
            Text(
              '¡Lo completaste!',
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            CardFan(cards: fanCards(cards), width: 120),
            const SizedBox(height: 20),
            Text(
              'Juntaste los $total santos del álbum. Desde ahora, en Hoy vas '
              'a encontrar cada día a uno de ellos para volver a su vida, y el '
              'día de su fiesta, al que celebra la Iglesia. Cuando el programa '
              'presente un santo nuevo, su carta aparecerá ahí.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Palette.parchmentDim,
              ),
            ),
            const SizedBox(height: 20),
            _ShareAlbumButton(cards: cards, total: total),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('¡GLORIA A DIOS!'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slow scale pulse to invite the tap.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.child});

  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Transform.scale(scale: 0.97 + t * 0.03, child: child);
      },
      child: widget.child,
    );
  }
}

class _StarterPackDialog extends StatelessWidget {
  const _StarterPackDialog({required this.cards});

  final List<CollectedCard> cards;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Eyebrow('Bienvenido'),
            const SizedBox(height: 8),
            Text('Tu mazo inicial', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Estas ${cards.length} cartas ya son tuyas. '
                'Desde mañana, una nueva por día.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: Palette.parchmentDim,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 310,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: cards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 0),
                itemBuilder: (context, i) => CardReveal(
                  card: cards[i],
                  width: 150,
                  revealed: true,
                  delay: Duration(milliseconds: 250 * i),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('¡A COLECCIONAR!'),
            ),
          ],
        ),
      ),
    );
  }
}
