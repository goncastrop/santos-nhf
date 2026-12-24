import 'package:material_ui/material_ui.dart';

import '../help_content.dart';
import '../state/app_state.dart';
import '../state/local_cache.dart';
import '../theme.dart';
import '../url_reporter.dart';
import '../utils/app_paths.dart';
import '../utils/feast.dart';
import '../widgets/common.dart';
import 'album_screen.dart';
import 'explore_screen.dart';
import 'guide_screen.dart';
import 'live/live_widgets.dart';
import 'friends/friends_screen.dart';
import 'play/play_screen.dart';
import 'profile_screen.dart';
import 'sign_in_screen.dart';
import '../widgets/account_gate.dart';
import 'today_screen.dart';
import 'welcome_screen.dart';

/// Bottom-navigation shell shown once the user is signed in.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static const todayTab = 0;
  static const catalogTab = 1;
  static const albumTab = 2;
  static const playTab = 3;
  static const friendsTab = 4;

  /// A tab asked for from outside the shell, such as a tapped notification
  /// or a web address, with the view of the Santos tab when it names one.
  /// Kept until the shell takes it, so it also works when it comes before the
  /// shell is built.
  static final _requestedTab = ValueNotifier<(int, ExploreView?)?>(null);

  static void showTab(int index, {ExploreView? view}) {
    // Set to null first so asking twice for the same tab still notifies.
    _requestedTab.value = null;
    _requestedTab.value = (index, view);
  }

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = HomeShell.todayTab;
  ExploreView _view = ExploreView.list;

  /// Whether the account was there on the last build. Null before the first.
  bool? _wasSignedIn;

  /// The reader chose a tab (or a notification did): the default no longer
  /// moves when the account shows up.
  bool _chosen = false;

  static const _titles = ['Hoy', 'Santos', 'Álbum', 'Jugar', 'Amigos'];

  @override
  void initState() {
    super.initState();
    HomeShell._requestedTab.addListener(_takeRequestedTab);
    _takeRequestedTab();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = AppState.of(context);
      if (state.catalog == null && !state.loading) state.loadAll();
      _maybeWelcome();
    });
  }

  @override
  void dispose() {
    HomeShell._requestedTab.removeListener(_takeRequestedTab);
    super.dispose();
  }

  void _takeRequestedTab() {
    final requested = HomeShell._requestedTab.value;
    if (requested == null) return;
    HomeShell._requestedTab.value = null;
    final (tab, view) = requested;
    _choose(tab, view: view);
  }

  void _choose(int tab, {ExploreView? view}) {
    setState(() {
      _chosen = true;
      _index = tab;
      _view = view ?? _view;
    });
    // Until the reader picks a tab the address stays at "/": which tab opens
    // there depends on having an account.
    urlReporter.home = tab == HomeShell.catalogTab
        ? _view.path
        : AppPaths.tabs[tab];
  }

  /// La primera vez que se abre la app en este dispositivo, la bienvenida.
  /// Se marca como vista al mostrarla y no al terminarla: el que la saltea
  /// tampoco quiere verla de nuevo.
  Future<void> _maybeWelcome() async {
    // Someone who follows a link to a saint came to read about that saint:
    // the welcome waits for a visit that starts here.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final cache = LocalCache();
    if (await cache.welcomeSeen()) return;
    await cache.markWelcomeSeen();
    if (!mounted) return;
    await WelcomeScreen.open(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    // Visitors land on the catalog and players on Hoy. The saved session is
    // restored after the first frame, so a player first looks like a visitor:
    // the default follows the account until the reader picks a tab.
    if (_wasSignedIn != state.signedIn) {
      _wasSignedIn = state.signedIn;
      if (!_chosen) {
        _index = state.signedIn ? HomeShell.todayTab : HomeShell.catalogTab;
      }
    }
    final pending = state.pendingTurns;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index].toUpperCase()),
        actions: [
          const LiveAppBarButton(),
          IconButton(
            tooltip: 'Cómo funciona',
            icon: const Icon(Icons.help_outline_rounded, color: Palette.gold),
            // Abre en la sección de la pestaña donde está parado el lector.
            onPressed: () =>
                GuideScreen.open(context, section: HelpSection.ofTab(_index)),
          ),
          if (!state.signedIn)
            TextButton(
              onPressed: () => SignInScreen.open(context),
              child: const Text('INGRESAR'),
            )
          else
            IconButton(
              tooltip: 'Perfil',
              icon: Icon(
                state.isAdmin
                    ? Icons.admin_panel_settings_outlined
                    : Icons.person_outline_rounded,
                color: Palette.gold,
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  settings: const RouteSettings(name: AppPaths.profile),
                  builder: (_) => const ProfileScreen(),
                ),
              ),
            ),
        ],
      ),
      body: switch ((state.catalog == null, state.error)) {
        (true, null) => const LoadingView(),
        (true, final Object error) => ErrorView(
          error: error,
          onRetry: state.loadAll,
        ),
        _ => Column(
          children: [
            const LiveBanner(),
            if (state.offline) _OfflineBanner(state: state),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  const AccountGate(
                    title: 'Tu carta del día',
                    message:
                        'Con una cuenta recibís una carta nueva cada día, '
                        'respondés la pregunta diaria y armás tu álbum.',
                    icon: Icons.wb_twilight_rounded,
                    child: TodayScreen(),
                  ),
                  ExploreScreen(
                    view: _view,
                    onChanged: (view) =>
                        _choose(HomeShell.catalogTab, view: view),
                  ),
                  const AccountGate(
                    title: 'Tu álbum',
                    message:
                        'Las cartas que vas coleccionando se guardan en tu '
                        'cuenta, con los puntajes de cada santo.',
                    child: AlbumScreen(),
                  ),
                  const AccountGate(
                    title: 'Jugar',
                    message:
                        'Los duelos y los juegos usan las cartas de tu '
                        'álbum. Creá tu cuenta para empezar a jugar.',
                    icon: Icons.sports_esports_rounded,
                    child: PlayScreen(),
                  ),
                  const AccountGate(
                    title: 'Amigos',
                    message:
                        'Sumá amigos con su código, mirá sus álbumes y '
                        'desafialos a un duelo.',
                    icon: Icons.group_rounded,
                    child: FriendsScreen(),
                  ),
                ],
              ),
            ),
          ],
        ),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _choose,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.wb_twilight_outlined),
            selectedIcon: Icon(Icons.wb_twilight_rounded),
            label: 'HOY',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'SANTOS',
          ),
          const NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'ÁLBUM',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pending > 0,
              label: Text('$pending'),
              backgroundColor: Palette.crimson,
              child: const Icon(Icons.sports_esports_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pending > 0,
              label: Text('$pending'),
              backgroundColor: Palette.crimson,
              child: const Icon(Icons.sports_esports_rounded),
            ),
            label: 'JUGAR',
          ),
          const NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group_rounded),
            label: 'AMIGOS',
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final when = state.cachedAt;
    return Material(
      color: const Color(0xFF3A2A12),
      child: InkWell(
        onTap: state.loading ? null : state.loadAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: Palette.gold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  when == null
                      ? 'Sin conexión. Ves tu álbum guardado en el dispositivo.'
                      : 'Sin conexión. Datos guardados el ${dateTimeShort(when)}.',
                  style: textTheme.bodySmall?.copyWith(
                    color: Palette.parchment,
                  ),
                ),
              ),
              Text(
                state.loading ? '…' : 'REINTENTAR',
                style: textTheme.labelSmall?.copyWith(color: Palette.goldLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
