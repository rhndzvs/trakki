/// Facts about this build.
abstract final class AppInfo {
  /// The `version` in `pubspec.yaml`, written into every backup. Kept here
  /// by hand so no package is needed to read it; a test checks they match.
  static const String version = '1.0.0+1';
}
