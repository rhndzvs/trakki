import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Keeps screen content in one centered column no wider than
/// [AppSpacing.maxContentWidth], as DESIGN.md asks for wide screens.
///
/// It works as padding on full-width scroll views, so the whole window still
/// scrolls and the scrollbar stays at the window edge.
abstract final class ContentWidth {
  static EdgeInsets padding(
    BuildContext context, {
    double top = AppSpacing.screenPadding,
    // Room under the last item, so the center Add button never covers it.
    double bottom = AppSpacing.screenPadding + AppSpacing.xxl,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final extra = math.max(0.0, (width - AppSpacing.maxContentWidth) / 2);
    final side = extra + AppSpacing.screenPadding;
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }

  /// Title spacing that lines an app bar title up with the content column.
  /// For top-level screens without a back button.
  static double titleSpacing(BuildContext context) => padding(context).left;
}
