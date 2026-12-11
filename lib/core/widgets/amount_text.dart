import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../formatters/formatters.dart';

/// How far a hero figure may shrink before it switches to compact form:
/// the hero keeps the full amount up to about ₱10,000,000.00 on a phone.
const heroMinScale = 0.75;

/// A peso amount on one line. When the full amount doesn't fit its box at
/// the current text size, it shows the compact form (`₱1.2M`) instead of
/// shrinking it to an unreadable size (DESIGN.md "Typography"). The full
/// amount is always the semantic label.
///
/// Works inside intrinsic layouts (such as the KPI row's equal heights),
/// which a LayoutBuilder would not.
class AmountText extends StatelessWidget {
  const AmountText(
    this.centavos, {
    super.key,
    required this.style,
    this.minScale = 1,
  });

  final int centavos;
  final TextStyle style;

  /// How far the full amount may shrink before the compact form is used:
  /// 1 never shrinks it. The compact form may still shrink as a last
  /// resort, so nothing ever overflows.
  final double minScale;

  @override
  Widget build(BuildContext context) {
    final full = Formatters.currency(centavos);
    Widget line(String text) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, style: style, maxLines: 1, softWrap: false),
    );
    return Semantics(
      label: full,
      excludeSemantics: true,
      child: _FullOrCompact(
        minScale: minScale,
        full: line(full),
        compact: line(Formatters.compactPeso(centavos)),
      ),
    );
  }
}

/// Shows [full] when its natural width, shrunk by at most [minScale], fits
/// the width it is given; otherwise [compact].
class _FullOrCompact extends MultiChildRenderObjectWidget {
  _FullOrCompact({
    required this.minScale,
    required Widget full,
    required Widget compact,
  }) : super(children: [full, compact]);

  final double minScale;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFullOrCompact(minScale);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFullOrCompact renderObject,
  ) => renderObject.minScale = minScale;
}

class _ChildData extends ContainerBoxParentData<RenderBox> {}

class _RenderFullOrCompact extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ChildData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ChildData> {
  _RenderFullOrCompact(this._minScale);

  double _minScale;
  set minScale(double value) {
    if (value == _minScale) return;
    _minScale = value;
    markNeedsLayout();
  }

  RenderBox? _shown;

  RenderBox get _full => firstChild!;
  RenderBox get _compact => childAfter(firstChild!)!;

  RenderBox _pick(double maxWidth) =>
      _full.getMaxIntrinsicWidth(double.infinity) * _minScale <= maxWidth
      ? _full
      : _compact;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ChildData) child.parentData = _ChildData();
  }

  @override
  void performLayout() {
    final shown = _pick(constraints.maxWidth);
    shown.layout(constraints.loosen(), parentUsesSize: true);
    _shown = shown;
    size = constraints.constrain(shown.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _pick(constraints.maxWidth).getDryLayout(constraints.loosen()),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _compact.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _full.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _pick(width).getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _pick(width).getMaxIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _shown?.getDistanceToActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) {
    final shown = _shown;
    if (shown != null) context.paintChild(shown, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final shown = _shown;
    if (shown != null) visitor(shown);
  }
}
