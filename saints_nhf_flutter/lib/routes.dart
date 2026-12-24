import 'package:material_ui/material_ui.dart';

import 'screens/explore_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/home_shell.dart';
import 'screens/linked_pages.dart';
import 'screens/live/live_screen.dart';
import 'screens/play/duel_screen.dart';
import 'screens/play/guess_score_screen.dart';
import 'screens/play/litany_screen.dart';
import 'screens/prizes_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/credits_screen.dart';
import 'utils/app_paths.dart';

/// What a web address opens: a tab of the shell and, on top of it, a page.
/// The page always has the shell below, so going back never leaves the app.
class AppLocation {
  const AppLocation({this.tab, this.view, this.path, this.page});

  /// Null leaves the default tab, which depends on having an account.
  final int? tab;

  /// The view of the Santos tab.
  final ExploreView? view;

  /// The address of [page], written the one way the app writes it.
  final String? path;
  final Widget? page;

  /// Reads [location]. An address the app does not know opens the start.
  static AppLocation parse(String location) {
    final List<String> segments;
    try {
      segments = [
        for (final s in Uri.parse(location).pathSegments)
          if (s.isNotEmpty) s.toLowerCase(),
      ];
    } on FormatException {
      return const AppLocation();
    }
    return switch (segments) {
      ['hoy'] => const AppLocation(tab: HomeShell.todayTab),
      ['santos'] => const AppLocation(
        tab: HomeShell.catalogTab,
        view: ExploreView.list,
      ),
      ['santos', 'linea-de-tiempo'] => const AppLocation(
        tab: HomeShell.catalogTab,
        view: ExploreView.timeline,
      ),
      ['santos', 'mapa'] => const AppLocation(
        tab: HomeShell.catalogTab,
        view: ExploreView.map,
      ),
      ['santos', final slug] => AppLocation(
        tab: HomeShell.catalogTab,
        path: AppPaths.saint(slug),
        page: LinkedSaintPage(slug: slug),
      ),
      ['album'] => const AppLocation(tab: HomeShell.albumTab),
      ['jugar'] => const AppLocation(tab: HomeShell.playTab),
      ['jugar', 'letania'] => const AppLocation(
        tab: HomeShell.playTab,
        path: AppPaths.litany,
        page: LinkedAccountPage(
          title: 'La Letanía',
          message:
              'La Letanía pregunta sobre los santos de tu álbum. Ingresá '
              'para jugar.',
          child: LitanyScreen(),
        ),
      ),
      ['jugar', 'adivinar'] => const AppLocation(
        tab: HomeShell.playTab,
        path: AppPaths.guess,
        page: LinkedAccountPage(
          title: 'Adivinar el puntaje',
          message: 'Se juega con las cartas de tu álbum. Ingresá para jugar.',
          needsCollection: true,
          child: GuessScoreScreen(),
        ),
      ),
      ['jugar', 'duelo', final text] when int.tryParse(text) != null =>
        AppLocation(
          tab: HomeShell.playTab,
          path: AppPaths.duel(int.parse(text)),
          page: LinkedAccountPage(
            title: 'Duelo',
            message: 'Ingresá con tu cuenta para ver este duelo.',
            child: DuelScreen(duelId: int.parse(text)),
          ),
        ),
      ['amigos'] => const AppLocation(tab: HomeShell.friendsTab),
      ['patrono'] => const AppLocation(
        path: AppPaths.patron,
        page: LinkedPatronPage(),
      ),
      ['patrono', final text] when int.tryParse(text) != null => AppLocation(
        path: AppPaths.patronOf(int.parse(text)),
        page: LinkedPatronPage(year: int.parse(text)),
      ),
      ['perfil'] => const AppLocation(
        path: AppPaths.profile,
        page: LinkedAccountPage(
          title: 'Perfil',
          message: 'Ingresá con tu cuenta para ver tu perfil.',
          child: ProfileScreen(),
        ),
      ),
      ['premios'] => const AppLocation(
        path: AppPaths.prizes,
        page: LinkedAccountPage(
          title: 'Mis premios',
          message: 'Ingresá con tu cuenta para ver los premios que ganaste.',
          child: MyPrizesScreen(),
        ),
      ),
      ['guia'] => const AppLocation(
        path: AppPaths.guide,
        page: GuideScreen(),
      ),
      ['trivia'] => const AppLocation(
        path: AppPaths.live,
        page: LiveScreen(),
      ),
      ['creditos'] => const AppLocation(
        path: AppPaths.credits,
        page: CreditsScreen(),
      ),
      _ => const AppLocation(),
    };
  }

  /// Asks the shell for the tab. The page, if any, is up to the caller.
  void showTab() {
    if (tab case final tab?) HomeShell.showTab(tab, view: view);
  }

  Route<void>? get route => page == null
      ? null
      : MaterialPageRoute<void>(
          settings: RouteSettings(name: path),
          builder: (_) => page!,
        );
}
