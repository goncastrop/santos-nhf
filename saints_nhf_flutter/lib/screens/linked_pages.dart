import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../state/app_state.dart';
import '../utils/feast.dart';
import '../utils/patron.dart';
import '../widgets/account_gate.dart';
import '../widgets/common.dart';
import 'patron_screen.dart';
import 'saint_detail_screen.dart';

/// Pages opened from a web address. Inside the app a screen opens with its
/// data already loaded and an account when it needs one; from a link it is the
/// first thing on screen, before the catalog and before the saved session is
/// restored. These wait for that and then show the usual screen.

/// The ficha of the saint with [slug].
class LinkedSaintPage extends StatefulWidget {
  const LinkedSaintPage({super.key, required this.slug});

  final String slug;

  @override
  State<LinkedSaintPage> createState() => _LinkedSaintPageState();
}

class _LinkedSaintPageState extends State<LinkedSaintPage> {
  /// Kept once found: signing in or out reloads the catalog, and the ficha
  /// must not blink away meanwhile.
  int? _saintId;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    _saintId ??= state.catalog
        ?.where((s) => s.slug == widget.slug)
        .firstOrNull
        ?.id;
    if (_saintId case final id?) return SaintDetailScreen(saintId: id);
    return Scaffold(
      appBar: AppBar(),
      body: _waiting(state, ready: state.catalog != null && !state.loading)
          ? _Waiting(state: state)
          : const _NotFound(message: 'No encontramos a este santo.'),
    );
  }
}

/// A page that needs an account: the invitation without one, [child] with it.
class LinkedAccountPage extends StatelessWidget {
  const LinkedAccountPage({
    super.key,
    required this.title,
    required this.message,
    required this.child,
    this.needsCollection = false,
  });

  final String title;
  final String message;
  final Widget child;

  /// Whether [child] reads the album as soon as it opens.
  final bool needsCollection;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final waiting = needsCollection && state.overview == null;
    if (state.signedIn && !waiting) return child;
    return Scaffold(
      appBar: AppBar(title: Text(title.toUpperCase())),
      body: AccountGate(
        title: title,
        message: message,
        child: _Waiting(state: state),
      ),
    );
  }
}

/// The patron of [year], or the draw when it was not received yet. Without a
/// year, the one there is to receive or else the current one.
class LinkedPatronPage extends StatefulWidget {
  const LinkedPatronPage({super.key, this.year});

  final int? year;

  @override
  State<LinkedPatronPage> createState() => _LinkedPatronPageState();
}

class _LinkedPatronPageState extends State<LinkedPatronPage> {
  /// Chosen once: receiving the patron changes the status, and switching
  /// screens then would cut the turn of the card.
  Widget? _page;

  Widget? _choose(PatronStatus status) {
    final year =
        widget.year ??
        status.receivableYear ??
        patronFor(status, nowInArgentina().year)?.year;
    if (year == null) return null;
    if (status.patrons.any((p) => p.year == year)) {
      return PatronScreen(year: year);
    }
    return year == status.receivableYear
        ? ReceivePatronScreen(year: year)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final status = state.signedIn ? state.patrons : null;
    if (status != null) _page ??= _choose(status);
    if (_page case final page? when state.signedIn) return page;
    return Scaffold(
      appBar: AppBar(title: const Text('SANTO PATRONO')),
      body: AccountGate(
        title: 'Tu santo patrono',
        message:
            'Cada año recibís un santo al azar para que te acompañe. Ingresá '
            'para conocer al tuyo.',
        child: _waiting(state, ready: status != null && !state.loading)
            ? _Waiting(state: state)
            : _NotFound(
                message: widget.year == null
                    ? 'Todavía no tenés un santo patrono.'
                    : 'No tenés un santo patrono de ${widget.year}.',
              ),
      ),
    );
  }
}

/// Not found is only certain with fresh data: offline, the saint may be one
/// that the saved catalog does not know yet.
bool _waiting(AppState state, {required bool ready}) => !ready || state.offline;

class _Waiting extends StatelessWidget {
  const _Waiting({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final failed = state.offline || state.error != null;
    if (state.loading || !failed) return const LoadingView();
    return ErrorView(
      error: state.error ?? 'offline',
      onRetry: state.loadAll,
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('IR AL INICIO'),
          ),
        ],
      ),
    ),
  );
}
