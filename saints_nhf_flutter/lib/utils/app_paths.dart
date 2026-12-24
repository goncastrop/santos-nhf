/// The web address of each part of the app. Shared links and bookmarks depend
/// on them: changing one breaks whatever already points at it.
abstract final class AppPaths {
  /// In the order of the tabs of the shell.
  static const tabs = ['/hoy', '/santos', '/album', '/jugar', '/amigos'];

  static const timeline = '/santos/linea-de-tiempo';
  static const map = '/santos/mapa';
  static const litany = '/jugar/letania';
  static const guess = '/jugar/adivinar';
  static const patron = '/patrono';
  static const profile = '/perfil';
  static const prizes = '/premios';
  static const guide = '/guia';
  static const live = '/trivia';
  static const credits = '/creditos';

  static String saint(String slug) => '/santos/${Uri.encodeComponent(slug)}';
  static String duel(int id) => '/jugar/duelo/$id';
  static String patronOf(int year) => '$patron/$year';
}
