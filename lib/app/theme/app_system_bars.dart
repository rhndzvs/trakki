import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How the status bar and the system navigation bar look.
///
/// Android 15 and later always draw apps edge to edge and ignore bar colors,
/// so instead of coloring the bars, both are made transparent and the app
/// paints behind them: the screen background (`surface0`) behind the status
/// bar, and the tab bar (`surface1`) or the screen background behind the
/// gesture area. `AppScaffold`'s safe area keeps content clear of both.
abstract final class AppSystemBars {
  static const SystemUiOverlayStyle style = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    // Dark icons on the light pink background. Android reads the icon
    // brightness, iOS reads the bar brightness.
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    // Otherwise Android lays a grey scrim over the button navigation bar.
    systemNavigationBarContrastEnforced: false,
  );

  /// Called once at startup. Older Android versions only draw behind the
  /// bars when asked to.
  static Future<void> enableEdgeToEdge() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
}
