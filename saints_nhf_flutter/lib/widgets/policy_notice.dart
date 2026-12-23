import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../credits.dart';
import '../state/local_cache.dart';
import '../theme.dart';
import 'common.dart';

/// La versión de la política de privacidad que se avisa: la fecha de "Última
/// actualización". Con un cambio importante se cambian esta fecha y el texto
/// de abajo, y el cartel vuelve a salir para todos.
const policyVersion = '2026-12-21';

const _whatChanged =
    'Ahora contamos qué fichas de santos abrís y si tocás el link al '
    'programa, para saber qué se lee. Y si ganás un premio físico en la '
    'trivia y lo reclamás, el equipo ve el email que elijas para coordinar '
    'la entrega.';

/// Avisa en Hoy que cambió la política de privacidad, como promete la propia
/// política. Queda hasta que la persona lo cierra, una vez por cuenta y
/// dispositivo.
class PolicyNotice extends StatefulWidget {
  PolicyNotice({required this.user, required this.newAccount})
    : super(key: ValueKey('policy-notice-$user'));

  /// La cuenta que tiene que verlo.
  final String user;

  /// Una cuenta recién creada ya aceptó la política vigente al registrarse:
  /// no hay cambio que avisarle.
  final bool newAccount;

  @override
  State<PolicyNotice> createState() => _PolicyNoticeState();
}

class _PolicyNoticeState extends State<PolicyNotice> {
  final _cache = LocalCache();
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    if (widget.newAccount) {
      await _cache.markPolicySeen(widget.user, policyVersion);
      return;
    }
    final seen = await _cache.policySeen(widget.user);
    if (mounted && seen != policyVersion) setState(() => _visible = true);
  }

  void _close() {
    setState(() => _visible = false);
    unawaited(_cache.markPolicySeen(widget.user, policyVersion));
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cambió la política de privacidad',
                style: textTheme.titleSmall?.copyWith(
                  color: Palette.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(_whatChanged, style: textTheme.bodySmall),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => openLink(
                        context,
                        privacyUrl,
                        what: 'la política de privacidad',
                      ),
                      child: const Text('Ver la política'),
                    ),
                    TextButton(
                      onPressed: _close,
                      child: const Text('Entendido'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
