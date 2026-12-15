import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// A modal sheet (DESIGN.md section 5, overlay level): `surface1` over the
/// scrim, `radiusLg` top corners, and a drag handle, all from the theme.
///
/// The content stays clear of the system bars and scrolls when the keyboard
/// is open, so the field being typed in is never hidden.
abstract final class AppBottomSheet {
  /// A sheet with a fixed [title] over [child].
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
  }) => showBody<T>(
    context: context,
    builder: (context) => AppSheetBody(title: title, child: child),
  );

  /// A sheet whose content builds its own [AppSheetBody], for forms whose
  /// title or pinned buttons change as the user fills them in.
  static Future<T?> showBody<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: builder,
  );
}

/// The inside of an [AppBottomSheet]: a heading [title], the scrolling
/// [child], and an optional [footer] (such as a Save button) pinned below
/// it, so the main action is always in reach. Everything moves above the
/// keyboard.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({
    required this.title,
    required this.child,
    super.key,
    this.footer,
  });

  final String title;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final pinned = footer;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                pinned == null ? AppSpacing.xl : AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTextStyles.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  child,
                ],
              ),
            ),
          ),
          if (pinned != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: pinned,
            ),
        ],
      ),
    );
  }
}
