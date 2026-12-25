import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_palette.dart';
import '../../../app/theme/app_spacing.dart';

/// A modal sheet (DESIGN.md section 5, overlay level): `surface1` over the
/// scrim, `radiusLg` top corners, and a drag handle, all from the theme.
///
/// It opens above the whole app, tab shell included, so the scrim covers the
/// Add button and the tab bar.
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
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: builder,
  );

  /// Closes the sheet that [context] is in, with an optional [result].
  ///
  /// Does nothing when the sheet is already closing. A save can finish just
  /// after the user swiped the sheet away, and a plain `Navigator.pop` would
  /// then close the screen behind it.
  static void close<T>(BuildContext context, [T? result]) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(result);
    }
  }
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
    // The system navigation area counts as 0 while the keyboard covers it,
    // so the two never add up.
    final bottom =
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom;
    final pinned = footer;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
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
                      style: context.textStyles.title,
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
