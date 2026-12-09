/// Route paths.
abstract final class AppRoutes {
  static const loading = '/loading';
  static const intro = '/intro';
  static const setup = '/setup';
  static const welcome = '/welcome';
  static const dashboard = '/dashboard';
  static const months = '/months';
  static const settings = '/settings';

  /// One month, by its stored id.
  static String month(int id) => '$months/$id';

  /// Where the app opens once setup is done.
  static const home = dashboard;
}
