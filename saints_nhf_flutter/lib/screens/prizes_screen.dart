import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../utils/app_paths.dart';
import '../utils/feast.dart';
import '../widgets/common.dart';

/// The physical prizes the player won in the live trivia: the code, the
/// deadline and the button to claim each one.
class MyPrizesScreen extends StatefulWidget {
  const MyPrizesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(
        context,
      ).push(
        MaterialPageRoute(
          settings: const RouteSettings(name: AppPaths.prizes),
          builder: (_) => const MyPrizesScreen(),
        ),
      );

  @override
  State<MyPrizesScreen> createState() => _MyPrizesScreenState();
}

class _MyPrizesScreenState extends State<MyPrizesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AppState.of(context).refreshPrizes(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final textTheme = Theme.of(context).textTheme;
    final prizes = state.prizes;
    return Scaffold(
      appBar: AppBar(title: const Text('MIS PREMIOS')),
      body: prizes == null
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: state.refreshPrizes,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  Text(
                    'Los premios físicos de la trivia en vivo. Tenés '
                    '${_claimDays()} días para reclamar cada uno: al hacerlo '
                    'compartís un email con el equipo del programa, que te '
                    'escribe para coordinar la entrega. Si preferís, podés '
                    'escribirles vos con el código.',
                    style: textTheme.bodySmall?.copyWith(
                      color: Palette.parchmentDim,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final p in prizes.prizes)
                    _PrizeCard(prize: p, accountEmail: prizes.accountEmail),
                  if (prizes.prizes.isEmpty)
                    Text(
                      'Todavía no ganaste premios físicos. Se juegan en la '
                      'trivia en vivo, durante el programa.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Palette.parchmentDim,
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  /// The claim window, read from the first prize so the app keeps no copy
  /// of the number; a week when there is nothing to read it from.
  int _claimDays() {
    final p = AppState.of(context).prizes?.prizes.firstOrNull;
    if (p == null) return 7;
    // Rounded: the two dates are set a few milliseconds apart.
    return (p.expiresAt.difference(p.wonAt).inHours / 24).round();
  }
}

class _PrizeCard extends StatelessWidget {
  const _PrizeCard({required this.prize, required this.accountEmail});

  final MyPrize prize;
  final String? accountEmail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final p = prize;
    final (statusText, statusColor) = switch (p.status) {
      _ when p.expired => (
        'Venció el ${dateTimeShort(p.expiresAt)}',
        Palette.crimsonLight,
      ),
      LivePrizeStatus.pending => (
        'Reclamalo antes del ${dateTimeShort(p.expiresAt)}',
        Palette.gold,
      ),
      LivePrizeStatus.claimed => (
        'Reclamado: te escribimos a ${p.claimEmail}',
        Palette.goldLight,
      ),
      LivePrizeStatus.delivered => ('Entregado', Palette.parchmentDim),
      LivePrizeStatus.forfeited => (
        'Pasó a otro jugador',
        Palette.parchmentDim,
      ),
    };
    final canClaim =
        !p.expired &&
        (p.status == LivePrizeStatus.pending ||
            p.status == LivePrizeStatus.claimed);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.card_giftcard_rounded, color: Palette.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.prizeName,
                    style: textTheme.titleMedium?.copyWith(
                      color: Palette.parchment,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                'Trivia del ${dateLong(p.wonAt)}',
                if (p.saintName != null) p.saintName!,
              ].join(' · '),
              style: textTheme.bodySmall?.copyWith(
                color: Palette.parchmentDim,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  p.code,
                  style: textTheme.titleLarge?.copyWith(
                    color: Palette.goldLight,
                    letterSpacing: 2,
                  ),
                ),
                IconButton(
                  tooltip: 'Copiar el código',
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: p.code));
                    if (context.mounted) {
                      showMessage(context, 'Código copiado.');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              statusText,
              style: textTheme.bodySmall?.copyWith(color: statusColor),
            ),
            if (canClaim) ...[
              const SizedBox(height: 12),
              p.status == LivePrizeStatus.pending
                  ? FilledButton(
                      onPressed: () => _claim(context),
                      child: const Text('RECLAMAR PREMIO'),
                    )
                  : TextButton(
                      onPressed: () => _claim(context),
                      child: const Text('CAMBIAR EL EMAIL'),
                    ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _claim(BuildContext context) async {
    final claimed = await showDialog<bool>(
      context: context,
      builder: (_) => _ClaimDialog(
        prize: prize,
        email: prize.claimEmail ?? accountEmail ?? '',
      ),
    );
    if (claimed == true && context.mounted) {
      showMessage(context, 'Listo. El equipo te va a escribir.');
    }
  }
}

class _ClaimDialog extends StatefulWidget {
  const _ClaimDialog({required this.prize, required this.email});

  final MyPrize prize;
  final String email;

  @override
  State<_ClaimDialog> createState() => _ClaimDialogState();
}

class _ClaimDialogState extends State<_ClaimDialog> {
  late final _email = TextEditingController(text: widget.email);
  var _agreed = false;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await AppState.of(context).claimPrize(widget.prize.id, _email.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, friendlyError(e), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('Reclamar premio'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿A qué email te escribimos para coordinar la entrega de '
              '"${widget.prize.prizeName}"?',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _agreed,
              onChanged: _busy ? null : (v) => setState(() => _agreed = v!),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                'Acepto que el equipo del programa vea este email, solo para '
                'entregarme el premio.',
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('CANCELAR'),
        ),
        FilledButton(
          onPressed: _busy || !_agreed ? null : _submit,
          child: const Text('RECLAMAR'),
        ),
      ],
    );
  }
}

/// On Hoy: the prizes waiting to be claimed, with a way to the list.
class PrizeBanner extends StatelessWidget {
  const PrizeBanner({super.key, required this.prizes});

  final List<MyPrize> prizes;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final first = prizes.first;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Palette.gold),
      ),
      child: ListTile(
        leading: const Icon(Icons.card_giftcard_rounded, color: Palette.gold),
        title: Text(
          prizes.length == 1
              ? '¡Ganaste ${first.prizeName}!'
              : '¡Tenés ${prizes.length} premios para reclamar!',
          style: textTheme.titleSmall?.copyWith(color: Palette.goldLight),
        ),
        subtitle: Text(
          'Reclamalo antes del ${dateTimeShort(first.expiresAt)}.',
          style: textTheme.bodySmall,
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => MyPrizesScreen.open(context),
      ),
    );
  }
}
