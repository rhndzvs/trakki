import 'package:material_ui/material_ui.dart';

/// Brief confirmations at the bottom of the screen. Colors and shape come
/// from the theme.
abstract final class AppSnackbar {
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
