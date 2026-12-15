import 'package:material_ui/material_ui.dart';

/// Spacing tokens from DESIGN.md section 4. Base unit is 4.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double screenPadding = lg;
  static const double cardPadding = lg;
  static const double cardGap = md;
  static const double sectionGap = xl;
  static const double minTouchTarget = 48;

  /// Minimum height of a list row (`AppListTile`).
  static const double listTileMinHeight = 56;

  /// Size of the floating Add button (Material's standard FAB).
  static const double addButtonSize = 56;

  /// Extra bottom padding for scrolling content on screens with the Add
  /// button: the margin under the button, the button, and a gap above it.
  /// The button sits above the tab bar, so this clears both.
  static const double addButtonClearance = lg + addButtonSize + lg;
}

/// Icon sizes from DESIGN.md section 7. Use only these three.
abstract final class AppIconSize {
  /// Inside text and dense rows.
  static const double inline = 20;

  /// Everything else.
  static const double standard = 24;

  /// Feature tiles and empty states.
  static const double large = 32;
}

/// Line widths: the focus ring on inputs and progress spinners.
abstract final class AppStroke {
  static const double thin = 2;

  /// Chart lines.
  static const double chartLine = 3;

  /// Horizontal chart guides (DESIGN.md section 12: light).
  static const double chartGuide = 1;
}

/// Chart sizes (DESIGN.md section 12).
abstract final class AppChartSize {
  /// Plot height inside a `ChartCard`, axis labels included.
  static const double height = 200;

  /// Room for the left axis labels (`₱15k`).
  static const double axisReserved = 44;

  /// Room for the bottom axis labels.
  static const double bottomReserved = AppSpacing.xl;

  /// Above this many groups a chart scrolls sideways inside its card.
  static const int maxGroupsWithoutScroll = 8;

  /// Width of one group (a period or a category) when the chart scrolls.
  static const double minGroupWidth = AppSpacing.xxxl;

  /// Width of one bar.
  static const double barWidth = AppSpacing.md;

  /// Space between bars in one group.
  static const double barGap = AppSpacing.xs;

  /// Dash and gap lengths of a dashed line (the savings target).
  static const List<int> dash = [6, 4];

  /// Legend swatch size.
  static const double swatch = AppSpacing.md;

  /// Horizontal guide lines on the value axis.
  static const int guideLines = 4;
}

/// Radius tokens from DESIGN.md section 4.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 20;
  static const double lg = 28;
  static const double full = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}
