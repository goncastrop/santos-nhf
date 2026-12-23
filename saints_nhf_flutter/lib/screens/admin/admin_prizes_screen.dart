import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../../client.dart';
import '../../theme.dart';
import '../../utils/feast.dart';
import '../../widgets/common.dart';

/// The physical prizes of the live trivia: check a code, see who claimed
/// with which email, mark them delivered, and pass an expired one on.
class AdminPrizesScreen extends StatefulWidget {
  const AdminPrizesScreen({super.key});

  @override
  State<AdminPrizesScreen> createState() => _AdminPrizesScreenState();
}

class _AdminPrizesScreenState extends State<AdminPrizesScreen> {
  List<AdminPrize>? _prizes;
  Object? _error;
  final _code = TextEditingController();
  AdminPrize? _found;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final prizes = await client.adminPrize.list();
      if (mounted) {
        setState(() {
          _prizes = prizes;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _lookup() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    try {
      final found = await client.adminPrize.lookup(code);
      if (mounted) {
        setState(() {
          _found = found;
          _notFound = found == null;
        });
      }
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  Future<void> _run(
    AdminPrize prize,
    Future<AdminPrize> Function() action,
    String done,
  ) async {
    try {
      final updated = await action();
      if (!mounted) return;
      if (_found?.id == prize.id) setState(() => _found = updated);
      showMessage(context, done);
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  Future<void> _deliver(AdminPrize p) async {
    final ok = await _confirm(
      '¿Marcar como entregado?',
      '${p.prizeName} para ${p.winnerName} (${p.code}).',
      'ENTREGADO',
    );
    if (ok) {
      await _run(
        p,
        () => client.adminPrize.markDelivered(p.id),
        'Marcado como entregado.',
      );
    }
  }

  Future<void> _passOn(AdminPrize p) async {
    final ok = await _confirm(
      '¿Pasar el premio?',
      '${p.winnerName} no lo reclamó a tiempo. ${p.nextName} '
          '(${p.nextRank}.º) recibe un código nuevo y 7 días para '
          'reclamarlo.',
      'PASARLO',
    );
    if (ok) {
      await _run(
        p,
        () => client.adminPrize.passToNext(p.id),
        'Le pasamos el premio a ${p.nextName}.',
      );
    }
  }

  Future<bool> _confirm(String title, String body, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('CANCELAR'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dim = textTheme.bodySmall?.copyWith(color: Palette.parchmentDim);
    return Scaffold(
      appBar: AppBar(title: const Text('PREMIOS FÍSICOS')),
      body: _error != null && _prizes == null
          ? ErrorView(error: _error!, onRetry: _load)
          : _prizes == null
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  Text(
                    'El email aparece solo cuando el ganador reclama el premio '
                    'y acepta compartirlo, y es solo para coordinar la '
                    'entrega. Si alguien escribe al programa con un código, '
                    'buscalo acá.',
                    style: dim,
                  ),
                  const SizedBox(height: 16),
                  const Eyebrow('Validar un código'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _code,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'NHF-XXXXXX',
                          ),
                          onSubmitted: (_) => _lookup(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _lookup,
                        child: const Text('BUSCAR'),
                      ),
                    ],
                  ),
                  if (_notFound) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No hay ningún premio con ese código.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Palette.crimsonLight,
                      ),
                    ),
                  ],
                  if (_found != null) ...[
                    const SizedBox(height: 12),
                    _PrizeTile(
                      prize: _found!,
                      highlighted: true,
                      onDeliver: _deliver,
                      onPassOn: _passOn,
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Eyebrow('Todos los premios'),
                  const SizedBox(height: 8),
                  if (_prizes!.isEmpty)
                    Text(
                      'Todavía no hubo trivias con premio físico. Se '
                      'configuran al anunciar la trivia.',
                      style: dim,
                    ),
                  for (final p in _prizes!)
                    _PrizeTile(
                      prize: p,
                      onDeliver: _deliver,
                      onPassOn: _passOn,
                    ),
                ],
              ),
            ),
    );
  }
}

class _PrizeTile extends StatelessWidget {
  const _PrizeTile({
    required this.prize,
    required this.onDeliver,
    required this.onPassOn,
    this.highlighted = false,
  });

  final AdminPrize prize;
  final bool highlighted;
  final ValueChanged<AdminPrize> onDeliver;
  final ValueChanged<AdminPrize> onPassOn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final p = prize;
    final dim = textTheme.bodySmall?.copyWith(color: Palette.parchmentDim);
    final (status, color) = switch (p.status) {
      _ when p.expired => ('Venció sin reclamar', Palette.crimsonLight),
      LivePrizeStatus.pending => (
        'Sin reclamar · vence ${dateTimeShort(p.expiresAt)}',
        Palette.gold,
      ),
      LivePrizeStatus.claimed => (
        'Reclamado ${p.claimedAt == null ? '' : dateTimeShort(p.claimedAt!)}',
        Palette.goldLight,
      ),
      LivePrizeStatus.delivered => (
        'Entregado ${p.deliveredAt == null ? '' : dateTimeShort(p.deliveredAt!)}',
        Palette.parchmentDim,
      ),
      LivePrizeStatus.forfeited => ('Pasó al siguiente', Palette.parchmentDim),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Palette.gold),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${p.rank}.º · ${p.winnerName}',
                    style: textTheme.titleSmall?.copyWith(
                      color: Palette.parchment,
                    ),
                  ),
                ),
                SelectableText(
                  p.code,
                  style: textTheme.titleSmall?.copyWith(
                    color: Palette.goldLight,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                p.prizeName,
                'trivia del ${dateLong(p.wonAt)}',
                if (p.saintName != null) p.saintName!,
              ].join(' · '),
              style: dim,
            ),
            const SizedBox(height: 6),
            Text(status, style: textTheme.bodySmall?.copyWith(color: color)),
            if (p.claimEmail != null)
              Row(
                children: [
                  const Icon(
                    Icons.mail_outline_rounded,
                    size: 16,
                    color: Palette.gold,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: SelectableText(p.claimEmail!)),
                  IconButton(
                    tooltip: 'Copiar el email',
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: p.claimEmail!),
                      );
                      if (context.mounted) {
                        showMessage(context, 'Email copiado.');
                      }
                    },
                  ),
                ],
              ),
            Wrap(
              spacing: 8,
              children: [
                if (p.status == LivePrizeStatus.pending && p.expired)
                  TextButton(
                    onPressed: p.nextName == null ? null : () => onPassOn(p),
                    child: Text(
                      p.nextName == null
                          ? 'NO QUEDA NADIE EN EL RANKING'
                          : 'PASARLO A ${p.nextName!.toUpperCase()} '
                                '(${p.nextRank}.º)',
                    ),
                  ),
                if (p.status == LivePrizeStatus.pending ||
                    p.status == LivePrizeStatus.claimed)
                  TextButton(
                    onPressed: () => onDeliver(p),
                    child: const Text('MARCAR ENTREGADO'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
