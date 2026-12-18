import 'package:material_ui/material_ui.dart';

/// Brief confirmations at the bottom of the screen. Colors and shape come
/// from the theme.
abstract final class AppSnackbar {
  static void show(BuildContext context, String message) =>
      showOn(ScaffoldMessenger.of(context), message);

  /// For a message shown after an `await` that may have closed the screen
  /// or sheet: look the messenger up before the await, then show on it.
  static void showOn(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
