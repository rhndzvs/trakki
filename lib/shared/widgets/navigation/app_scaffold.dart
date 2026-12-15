import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// The page frame. Screen background color, an optional title bar, and body
/// padding. The body always stays clear of the status bar, notches, and the
/// system navigation bar.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.screenPadding,
    ),
  });

  final Widget body;

  /// Shows a title bar when set.
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  /// Around the body. Use [EdgeInsets.zero] for frames that hold other
  /// screens, such as the tab shell.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    return Scaffold(
      backgroundColor: AppElevation.level0,
      appBar: heading == null
          ? null
          : AppBar(
              title: Semantics(
                header: true,
                child: Text(
                  heading,
                  style: AppTextStyles.headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              leading: leading,
              automaticallyImplyLeading: false,
              actions: actions,
              titleSpacing: AppSpacing.screenPadding,
            ),
      // Scaffold already removes the insets an app bar or navigation bar
      // covers, so SafeArea only adds what is still exposed.
      body: SafeArea(
        child: Padding(padding: padding, child: body),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
