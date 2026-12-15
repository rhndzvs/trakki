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

  /// Bottom padding for scrolling content in this screen, so its last item
  /// can scroll fully clear of the floating Add button.
  ///
  /// [AppSpacing.addButtonClearance] inside any [AppScaffold] that shows a
  /// floating action button (the tab shell passes this down to the tab
  /// screen in its body), and 0 everywhere else.
  static double contentBottomPadding(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_AddButtonClearance>()
          ?.bottom ??
      0;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    final content = Padding(padding: padding, child: body);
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
        child: floatingActionButton == null
            ? content
            : _AddButtonClearance(
                bottom: AppSpacing.addButtonClearance,
                child: content,
              ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

/// Carries the Add button clearance down to the screens inside a scaffold
/// that shows the button. Read through [AppScaffold.contentBottomPadding].
class _AddButtonClearance extends InheritedWidget {
  const _AddButtonClearance({required this.bottom, required super.child});

  final double bottom;

  @override
  bool updateShouldNotify(_AddButtonClearance oldWidget) =>
      bottom != oldWidget.bottom;
}
