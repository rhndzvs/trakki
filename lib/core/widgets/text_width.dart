import 'package:material_ui/material_ui.dart';

/// Width of [text] on one line in [style], at the system text size.
double textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Width of the widest of [texts]: a column that fits each on one line, so
/// right-aligned figures line up row after row.
double columnWidth(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style, {
  double min = 0,
}) => texts.fold(
  min,
  (widest, t) => switch (textWidth(context, t, style)) {
    final w when w > widest => w.ceilToDouble(),
    _ => widest,
  },
);
