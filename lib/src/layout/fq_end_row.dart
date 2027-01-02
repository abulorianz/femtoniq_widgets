import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A start, a content and an end beside each other; an end that needs more than
/// [endShare] of the width goes under them, whole. So an amount is never cut,
/// whatever the phone and the size of its text.
///
/// The end is measured as it is, so it has to know its own width: no [LayoutBuilder]
/// in it.
class FqEndRow extends MultiChildRenderObjectWidget {
  /// Lays out the start, if any, then the content and the end.
  FqEndRow({
    required Widget content,
    required Widget end,
    Widget? start,
    this.endShare = 0.42,
    this.gap = 0,
    this.runGap = 0,
    super.key,
  }) : hasStart = start != null,
       super(children: <Widget>[?start, content, end]);

  /// Whether there is a start.
  final bool hasStart;

  /// The most of the width the end takes beside the content.
  final double endShare;

  /// The distance between two beside each other.
  final double gap;

  /// The distance between the two lines.
  final double runGap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEndRow(
    hasStart: hasStart,
    endShare: endShare,
    gap: gap,
    runGap: runGap,
    direction: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEndRow)
      ..hasStart = hasStart
      ..endShare = endShare
      ..gap = gap
      ..runGap = runGap
      ..direction = Directionality.of(context)
      ..markNeedsLayout();
  }
}

class _PartData extends ContainerBoxParentData<RenderBox> {}

typedef _Places = ({Size size, List<Rect> parts});

class _RenderEndRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PartData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PartData> {
  _RenderEndRow({
    required this.hasStart,
    required this.endShare,
    required this.gap,
    required this.runGap,
    required this.direction,
  });

  bool hasStart;
  double endShare;
  double gap;
  double runGap;
  TextDirection direction;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PartData) child.parentData = _PartData();
  }

  /// Where each part goes, measured with [layout].
  _Places _place(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layout,
  ) {
    final width = constraints.maxWidth;
    final parts = getChildrenAsList();
    final end = parts.last;
    final content = parts[parts.length - 2];
    final first = hasStart
        ? layout(parts.first, BoxConstraints(maxWidth: width))
        : Size.zero;
    final before = hasStart ? first.width + gap : 0.0;
    final isBeside =
        end.getMaxIntrinsicWidth(double.infinity) <= width * endShare;
    final last = layout(
      end,
      BoxConstraints(maxWidth: isBeside ? width * endShare : width),
    );
    final after = isBeside ? last.width + gap : 0.0;
    final middle = layout(
      content,
      BoxConstraints.tightFor(width: math.max(0, width - before - after)),
    );
    var line = math.max(first.height, middle.height);
    if (isBeside) line = math.max(line, last.height);
    Rect at(double x, double y, Size size) => Rect.fromLTWH(
      direction == TextDirection.ltr ? x : width - x - size.width,
      y,
      size.width,
      size.height,
    );
    final height = isBeside ? line : line + runGap + last.height;
    return (
      size: constraints.constrain(Size(width, height)),
      parts: <Rect>[
        if (hasStart) at(0, (line - first.height) / 2, first),
        at(before, (line - middle.height) / 2, middle),
        at(
          width - last.width,
          isBeside ? (line - last.height) / 2 : line + runGap,
          last,
        ),
      ],
    );
  }

  @override
  void performLayout() {
    final places = _place(constraints, (child, constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    });
    size = places.size;
    for (final (index, child) in getChildrenAsList().indexed) {
      (child.parentData! as _PartData).offset = places.parts[index].topLeft;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _place(
    constraints,
    (child, constraints) => child.getDryLayout(constraints),
  ).size;

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList()
      .map((child) => child.getMinIntrinsicWidth(double.infinity))
      .reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      getChildrenAsList()
          .map((child) => child.getMaxIntrinsicWidth(double.infinity))
          .reduce((a, b) => a + b) +
      gap * (childCount - 1);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
