/// Route paths.
abstract final class AppRoutes {
  static const loading = '/loading';
  static const intro = '/intro';
  static const setup = '/setup';

  /// The intro slides opened again from setup's first step, on top of it.
  static const setupIntro = '$setup/intro';
  static const welcome = '/welcome';
  static const dashboard = '/dashboard';
  static const months = '/months';
  static const settings = '/settings';

  /// One month, by its stored id.
  static String month(String id) => '$months/$id';

  /// The editor for one part of the settings, by its name.
  static String settingsTopic(String name) => '$settings/$name';

  /// The id of the month on screen when [path] is a month's detail page.
  static String? monthIdIn(String path) =>
      RegExp(r'^/months/([^/]+)$').firstMatch(path)?.group(1);

  /// Where the app opens once setup is done.
  static const home = dashboard;
}
