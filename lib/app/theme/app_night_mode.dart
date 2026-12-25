import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/app_theme_mode.dart';

/// Tells Android which theme the user chose, so its own splash matches.
///
/// Android draws that splash before the app can read the database. On
/// Android 12 and later it remembers this choice between app starts. Older
/// versions have no such setting: their splash follows the phone
/// (ARCHITECTURE.md section 14).
abstract final class AppNightMode {
  /// The other end is `MainActivity.kt`.
  static const MethodChannel channel = MethodChannel(
    'com.rhundei.trakki/night_mode',
  );

  static const String setMethod = 'setNightMode';

  /// Never throws: a failure only leaves the native splash in the phone's
  /// color.
  static Future<void> apply(AppThemeMode mode) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await channel.invokeMethod<void>(setMethod, mode.name);
    } on PlatformException catch (error) {
      debugPrint('Setting the night mode failed: $error');
    } on MissingPluginException {
      // Not running inside MainActivity, as in tests.
    }
  }
}
