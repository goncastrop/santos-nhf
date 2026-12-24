import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../patron_content.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/app_paths.dart';
import '../utils/feast.dart';
import '../utils/patron.dart';
import '../widgets/card_reveal.dart';
import '../widgets/common.dart';
import '../widgets/saint_card.dart';
import '../widgets/share_card.dart';
import '../widgets/two_column_body.dart';
import 'saint_detail_screen.dart';

/// Recibir el santo patrono de [year]: la costumbre, una oración y el sorteo.
class ReceivePatronScreen extends StatefulWidget {
  const ReceivePatronScreen({super.key, required this.year});

  final int year;

  static Future<void> open(BuildContext context, int year) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: AppPaths.patron),
          builder: (_) => ReceivePatronScreen(year: year),
        ),
      );

  @override
  State<ReceivePatronScreen> createState() => _ReceivePatronScreenState();
}

class _ReceivePatronScreenState extends State<ReceivePatronScreen> {
  final _scroll = ScrollController();
  late AppState _state;
  bool _working = false;
  bool _revealed = false;
  bool _refreshed = false;
  PatronResult? _result;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppState.of(context);
  }

  @override
  void dispose() {
    // Quien sale en medio del giro igual tiene que ver la carta en el álbum.
    _refreshCollection();
    _scroll.dispose();
    super.dispose();
  }

  /// La colección se recarga recién con la carta a la vista: si completa el
  /// álbum, el festejo taparía el giro.
  void _refreshCollection() {
    if (_refreshed || !(_result?.cardIsNew ?? false)) return;
    _refreshed = true;
    unawaited(_state.refreshCollection().catchError((_) {}));
  }

  Future<void> _receive(Future<PatronResult> Function() call) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final result = await call();
      if (!mounted) return;
      setState(() => _result = result);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _keep(SaintInfo saint) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Seguir con ${saint.name}?'),
        content: Text(
          'Te va a acompañar también en ${widget.year}, en lugar de recibir '
          'un santo nuevo. No se puede cambiar después.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Seguir juntos'),
          ),
        ],
      ),
    );
    if (sure ?? false) await _receive(_state.keepPatron);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('SANTO PATRONO')),
      body: result == null
          ? _invitation(context)
          : TwoColumnBody(
              controller: _scroll,
              start: _received(context, result),
            ),
    );
  }

  Widget _invitation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final keepable = AppState.of(context).patrons?.keepable;
    return TwoColumnBody(
      controller: _scroll,
      header: [
        Text(
          'Un santo para ${widget.year}',
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(color: Palette.goldLight),
        ),
        const SizedBox(height: 14),
        const Center(child: Ornament()),
        const SizedBox(height: 20),
      ],
      start: [
        Text(
          patronTradition,
          style: textTheme.bodyLarge?.copyWith(height: 1.55),
        ),
      ],
      end: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Antes de recibirlo, rezá'),
                const SizedBox(height: 10),
                Text(
                  patronPrayer,
                  style: textTheme.bodyLarge?.copyWith(
                    color: Palette.parchment,
                    fontStyle: FontStyle.italic,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _working ? null : () => _receive(_state.receivePatron),
          icon: _working
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome_rounded),
          label: const Text('RECIBIR MI SANTO PATRONO'),
        ),
        if (keepable != null) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _working ? null : () => _keep(keepable),
            child: Text(
              'Seguir otro año con ${keepable.name}',
              textAlign: TextAlign.center,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          '$patronCaveat Se recibe uno por año y no se vuelve a sortear.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: Palette.parchmentDim),
        ),
      ],
    );
  }

  List<Widget> _received(BuildContext context, PatronResult result) {
    final textTheme = Theme.of(context).textTheme;
    final saint = result.card.saint;
    final width = (MediaQuery.sizeOf(context).width - 128).clamp(180.0, 260.0);
    return [
      Center(
        child: CardReveal(
          card: result.card,
          width: width,
          revealed: true,
          onDone: () {
            if (!mounted) return;
            setState(() => _revealed = true);
            _refreshCollection();
          },
        ),
      ),
      // El nombre no se adelanta al giro de la carta.
      AnimatedOpacity(
        opacity: _revealed ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: IgnorePointer(
          ignoring: !_revealed,
          child: ExcludeSemantics(
            excluding: !_revealed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${saint.name} te acompaña en ${result.year}',
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: Palette.goldLight,
                  ),
                ),
                if (result.cardIsNew) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Su carta no estaba en tu álbum: ya es tuya.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      settings: RouteSettings(
                        name: AppPaths.patronOf(result.year),
                      ),
                      builder: (_) => PatronScreen(year: result.year),
                    ),
                  ),
                  child: const Text('EMPEZAR A CAMINAR JUNTOS'),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

/// El patrono de [year]: su oración, cómo caminar con él y los anteriores.
class PatronScreen extends StatelessWidget {
  const PatronScreen({super.key, required this.year});

  final int year;

  static Future<void> open(BuildContext context, int year) =>
      Navigator.of(
        context,
      ).push(
        MaterialPageRoute(
          settings: RouteSettings(name: AppPaths.patronOf(year)),
          builder: (_) => PatronScreen(year: year),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final patrons = state.patrons?.patrons ?? const <PatronView>[];
    final patron = patrons.where((p) => p.year == year).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('PATRONO $year')),
      body: patron == null
          ? const LoadingView()
          : _content(context, state, patron, [
              for (final p in patrons)
                if (p.year < year) p,
            ]),
    );
  }

  Widget _content(
    BuildContext context,
    AppState state,
    PatronView patron,
    List<PatronView> earlier,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final saint = patron.saint;
    final scores = state.cardFor(saint.id)?.scores;
    final feast = feastLong(saint.feastMonth, saint.feastDay);
    final prayer = saint.prayer?.trim() ?? '';
    return TwoColumnBody(
      startFlex: 2,
      endFlex: 3,
      start: [
        Center(
          child: GestureDetector(
            onTap: () => SaintDetailScreen.open(context, saint.id),
            child: SaintCard(saint: saint, scores: scores, width: 220),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          patronInvocation(saint.name),
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(color: Palette.goldLight),
        ),
        if (feast != null) ...[
          const SizedBox(height: 6),
          Text(
            isFeastOn(saint, nowInArgentina())
                ? '¡Hoy es su fiesta!'
                : 'Su fiesta es el $feast',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => SaintDetailScreen.open(context, saint.id),
          icon: const Icon(Icons.auto_stories_rounded),
          label: const Text('LEER SU VIDA'),
        ),
        const SizedBox(height: 10),
        ShareImageButton(
          capture: (context) => capturePatron(
            context,
            saint: saint,
            scores: scores,
            year: patron.year,
          ),
          fileName: 'patrono-${patron.year}-${saint.slug}',
          text:
              'Mi ${patronWord(saint.name)} para ${patron.year}: ${saint.name}',
          subject: 'Mi ${patronWord(saint.name)}',
          link: saintUrl(saint),
          label: 'COMPARTIR',
        ),
      ],
      end: [
        if (prayer.isNotEmpty) ...[
          PrayerBlock(prayer: prayer),
          const SizedBox(height: 32),
        ],
        const Eyebrow('Cómo caminar juntos este año'),
        const SizedBox(height: 8),
        for (final step in patronSteps)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(step.icon, color: Palette.gold),
            title: Text(step.title),
            subtitle: Text(step.text),
          ),
        if (earlier.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Eyebrow('Te acompañaron antes'),
          const SizedBox(height: 8),
          for (final p in earlier)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(
                '${p.year}',
                style: textTheme.titleMedium?.copyWith(color: Palette.gold),
              ),
              title: Text(p.saint.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => SaintDetailScreen.open(context, p.saint.id),
            ),
        ],
      ],
    );
  }
}
