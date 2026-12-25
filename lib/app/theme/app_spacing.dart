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

  /// Space on each side of a choice chip's content.
  static const double chipPadding = 20;

  static const double screenPadding = lg;
  static const double cardPadding = lg;
  static const double cardGap = md;
  static const double sectionGap = xl;
  static const double minTouchTarget = 48;

  /// The grey circles in Home's header. Their touch target is still
  /// [minTouchTarget].
  static const double circleButton = 40;

  /// Minimum height of a list row (`AppListTile`).
  static const double listTileMinHeight = 56;

  /// Height of the bottom tab bar, without the system navigation area below
  /// it. Material's default is 80. The tallest content is 57: the 32 dp
  /// indicator, a 4 dp gap, and a label at 1.3x text size, where Flutter
  /// stops growing tab labels.
  static const double tabBarHeight = 64;

  /// Size of the floating Add button (Material's standard FAB).
  static const double addButtonSize = 56;

  /// Extra bottom padding for scrolling content on screens with the Add
  /// button: the margin under the button, the button, and a gap above it.
  /// The button sits above the tab bar, so this clears both.
  static const double addButtonClearance = lg + addButtonSize + lg;

  /// Page indicator dot, and the wider pill of the current page.
  static const double pageDot = sm;
  static const double pageDotActive = xl;

  /// The dot on an icon button that has something to show (Home's bell).
  static const double badgeDot = sm;
}

/// Sizes of the onboarding intro tour (DESIGN.md section 10).
abstract final class AppTourSize {
  /// Every demo is drawn on this fixed canvas, then scaled to fit, so it
  /// keeps its shape on any screen.
  static const Size canvas = Size(320, 360);

  /// The demo's height range. It shrinks first when space runs out.
  static const double demoMaxHeight = 300;
  static const double demoMinHeight = 120;

  /// Height kept for the heading and description at text scale 1, with room
  /// to spare. Multiplied by the text scale, so large text shrinks the demo.
  /// The same on every page, so the heading always starts in one place.
  static const double textReserve = 220;

  /// Width over height of the standing mascot's pictures.
  static const double guideAspect = 1200 / 1360;

  /// Page 1: her height, how high she bobs, and the bubble's tail.
  static const double welcomeGuide = 280;
  static const double bob = 6;
  static const double bubbleTail = AppSpacing.sm;

  /// Page 2: the peeking mascot, how high she bobs, and the top edge of the
  /// card she looks over. Her paws hang [_pawOverlap] over that edge.
  static const Size peek = Size(110, 88);
  static const double peekBob = 3;
  static const double peekEdge = 90;
  static const double _pawOverlap = 5;

  /// Where the paws end, as a share of the picture's height.
  static const double _pawBottom = 942 / 960;

  /// Top of her picture once she has risen.
  static double get peekTop =>
      peekEdge + _pawOverlap - peek.height * _pawBottom;

  /// Page 3: her height, her left edge, the width of the rows beside her,
  /// and how high she hops. Her picture has an empty margin on its left, so
  /// the rows can end a little past its edge.
  static const double trackGuide = 110;
  static const double trackGuideLeft = 230;
  static const double trackRowWidth = 234;
  static const double hop = AppSpacing.sm;

  /// The pulsing "+" on the track demo.
  static const double addButton = AppSpacing.addButtonSize;
}

/// Sizes of setup step 3, the budget month start (DESIGN.md section 10).
abstract final class AppCalendarSize {
  /// Days in one row of the grid.
  static const int columns = 7;

  /// The circle on the selected day. As wide as a day gets on a 320 dp phone.
  static const double dayCircle = 40;

  /// One small calendar page.
  static const double pageWidth = 96;
}

/// Sizes of the splash (DESIGN.md section 10).
abstract final class AppSplashSize {
  /// The standing pig's square canvas.
  static const double pig = 288;

  /// The peeking pig over the word "Trakki".
  static const Size lockup = Size(300, 240);

  /// The peeking pig is cut off below this share of the lockup's height, so
  /// it rises from behind the word.
  static const double peekClip = 0.61;

  /// How high the standing pig hops.
  static const double hop = AppSpacing.xl;

  /// How small the standing pig gets while it fades out.
  static const double pigOutScale = 0.6;

  /// How far below its place each letter starts.
  static const double letterRise = AppSpacing.xxl;
}

/// Sizes of the "You're all set!" screen (DESIGN.md section 10).
abstract final class AppCheerSize {
  /// The mascot's height, and how high she jumps. Both shrink together on a
  /// small screen.
  static const double guide = 299;
  static const double jump = 51;

  /// Room kept above her for the jump and the stretch at its top.
  static const double jumpRoom = 56;

  static const int confettiCount = 100;
  static const Size confettiPiece = Size(6, 10);
  static const double confettiDot = 7;

  /// The confetti spreads over this share of the screen, from the top.
  static const double confettiArea = 2 / 3;
}

/// Icon sizes from DESIGN.md section 7. Use only these three.
abstract final class AppIconSize {
  /// Inside text and dense rows.
  static const double inline = 20;

  /// Everything else.
  static const double standard = 24;

  /// Feature tiles and empty states.
  static const double large = 32;

  /// Empty space between the left side of `AppIcons.caretLeft`'s [standard]
  /// box and its drawn line: 288 of the font's 1024 units.
  static const double caretInset = standard * 288 / 1024;
}

/// Line widths.
abstract final class AppStroke {
  /// The outline of cards, unselected chips, and inputs at rest.
  static const double hairline = 1;

  /// The focus ring on inputs, and progress spinners.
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

  /// Least room for the left axis labels (`₱15k`). It grows for longer
  /// symbols and large text (`ChartStyle.axisWidth`).
  static const double axisReserved = 44;

  /// Space between the axis labels and the plot.
  static const double axisGap = AppSpacing.sm;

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

  /// The "This week" bars on Insights: plot height, and width of one bar.
  static const double weekHeight = 120;
  static const double weekBarWidth = AppSpacing.xl;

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
