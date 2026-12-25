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
  /// The bars over a [theme] screen: dark icons on light, light on dark.
  static SystemUiOverlayStyle styleFor(Brightness theme) => switch (theme) {
    Brightness.light => _onLight,
    Brightness.dark => _onDark,
  };

  // Android reads the icon brightness, iOS reads the bar brightness.
  static const SystemUiOverlayStyle _onLight = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    // Otherwise Android lays a grey scrim over the button navigation bar.
    systemNavigationBarContrastEnforced: false,
  );

  static final SystemUiOverlayStyle _onDark = _onLight.copyWith(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  /// Called once at startup. Older Android versions only draw behind the
  /// bars when asked to.
  static Future<void> enableEdgeToEdge() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
}
