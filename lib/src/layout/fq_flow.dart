import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/fq_tokens.dart';
import 'fq_adaptive_columns.dart';

/// What belongs to what is above it, such as the button that saves it: in an
/// [FqFlow] it never opens a column of its own.
abstract interface class FqStaysBelow {}

/// What a page or a card says, one under the other, over the whole width it has:
/// one column on a phone, and on a wide window as many as fit, each about as tall as
/// the others. Its order goes down a column before the next one.
///
/// A block ends at a [SizedBox] of [blockGap] or more, so what is closer than that
/// stays together. Each child keeps its place in the tree however many columns there
/// are: what is typed stays when the window is resized.
class FqFlow extends StatelessWidget {
  /// The blocks of a page: together they reach from side to side.
  const FqFlow({required this.children, this.minColumnWidth = 360, super.key})
    : _isFields = false,
      _isRows = false;

  /// The rows of one list, each a block with its own distance.
  const FqFlow.rows({
    required this.children,
    this.minColumnWidth = 360,
    super.key,
  }) : _isFields = false,
       _isRows = true;

  /// The fields of one card: none is stretched, even when it is alone.
  const FqFlow.fields({
    required this.children,
    this.minColumnWidth = 260,
    super.key,
  }) : _isFields = true,
       _isRows = false;

  /// What is laid out, in its order.
  final List<Widget> children;

  /// The narrowest a column gets before one is dropped.
  final double minColumnWidth;
  final bool _isFields;
  final bool _isRows;

  /// The distance that parts two blocks.
  static const double blockGap = FqSpacing.s3;

  static bool _isGap(Widget child) =>
      child is SizedBox &&
      child.child == null &&
      (child.height ?? 0) >= blockGap;

  static bool _staysBelow(Widget child) =>
      child is FqStaysBelow || child is Text;

  @override
  Widget build(BuildContext context) {
    var isAfterGap = true;
    final starts = <bool>[];
    for (final (at, child) in children.indexed) {
      starts.add(at == 0 || _isRows || (isAfterGap && !_staysBelow(child)));
      isAfterGap = _isGap(child);
    }
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: _Flow(
        starts: starts,
        buttons: <bool>[for (final child in children) child is FqStaysBelow],
        minColumnWidth: minColumnWidth,
        isFields: _isFields,
        direction: Directionality.of(context),
        children: children,
      ),
    );
  }
}

class _Flow extends MultiChildRenderObjectWidget {
  const _Flow({
    required this.starts,
    required this.buttons,
    required this.minColumnWidth,
    required this.isFields,
    required this.direction,
    required super.children,
  });

  final List<bool> starts;
  final List<bool> buttons;
  final double minColumnWidth;
  final bool isFields;
  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFlow()
    ..starts = starts
    ..buttons = buttons
    ..minColumnWidth = minColumnWidth
    ..isFields = isFields
    ..direction = direction;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFlow)
      ..starts = starts
      ..buttons = buttons
      ..minColumnWidth = minColumnWidth
      ..isFields = isFields
      ..direction = direction
      ..markNeedsLayout();
  }
}

class _FlowData extends ContainerBoxParentData<RenderBox> {}

typedef _Columns = ({int count, double width});

class _RenderFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FlowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FlowData> {
  /// Which children open a block, and which are its buttons.
  List<bool> starts = const <bool>[];
  List<bool> buttons = const <bool>[];
  double minColumnWidth = 0;
  bool isFields = false;
  TextDirection direction = TextDirection.ltr;

  static const double _gap = FqSpacing.s4;

  /// The widest one field gets.
  static const double _widestField = 560;

  /// A button over more than this is a strip: it takes [_button] of it.
  static const double _widestButton = 760;
  static const double _button = 400;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FlowData) child.parentData = _FlowData();
  }

  int get _blocks => starts.where((isStart) => isStart).length;

  _Columns _columnsIn(double width) {
    final fit = FqAdaptiveColumns.count(
      width,
      minCardWidth: minColumnWidth,
      gap: _gap,
    );
    final needed = isFields
        ? math.max(_blocks, (width / _widestField).ceil())
        : _blocks;
    final count = math.max(1, math.min(fit, needed));
    return (count: count, width: (width - _gap * (count - 1)) / count);
  }

  double _widthOf(int at, double column) =>
      buttons[at] && column > _widestButton ? _button : column;

  /// The column of each block: in their order, no column empty while there
  /// are blocks for all, and the tallest as short as can be.
  List<int> _share(List<double> heights, int count) {
    final columns = math.min(count, heights.length);
    List<int>? within(double tallest) {
      final places = <int>[];
      var column = 0;
      var height = 0.0;
      for (final (at, block) in heights.indexed) {
        final isFull = height > 0 && height + block > tallest;
        final isOwed = at > 0 && heights.length - at == columns - column - 1;
        if (isFull || isOwed) {
          column++;
          height = 0;
        }
        if (column >= columns) return null;
        places.add(column);
        height += block;
      }
      return places;
    }

    var low = heights.fold<double>(0, math.max);
    var high = heights.fold<double>(0, (sum, height) => sum + height);
    while (high - low > 1) {
      final middle = (low + high) / 2;
      if (within(middle) == null) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return within(high + 1)!;
  }

  /// The height of it all; with [isFinal] each child goes to its place.
  double _flow(
    double width,
    double Function(RenderBox child, double width) heightOf, {
    bool isFinal = false,
  }) {
    final parts = getChildrenAsList();
    if (parts.isEmpty) return 0;
    final (:count, width: column) = _columnsIn(width);
    final sizes = <double>[
      for (final (at, child) in parts.indexed)
        heightOf(child, _widthOf(at, column)),
    ];
    final blocks = <double>[];
    for (final (at, height) in sizes.indexed) {
      if (starts[at]) blocks.add(0);
      blocks.last += height;
    }
    final places = _share(blocks, count);
    final filled = List<double>.filled(count, 0);
    var block = -1;
    for (final (at, child) in parts.indexed) {
      if (starts[at]) block++;
      final place = places[block];
      if (isFinal) {
        final before = place * (column + _gap);
        (child.parentData! as _FlowData).offset = Offset(
          direction == TextDirection.ltr
              ? before
              : width - before - child.size.width,
          filled[place],
        );
      }
      filled[place] += sizes[at];
    }
    return filled.reduce(math.max);
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final height = _flow(width, (child, width) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      return child.size.height;
    }, isFinal: true);
    size = constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _flow(
        constraints.maxWidth,
        (child, width) =>
            child.getDryLayout(BoxConstraints.tightFor(width: width)).height,
      ),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList()
      .map((child) => child.getMinIntrinsicWidth(double.infinity))
      .fold(0, math.max);

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList()
      .map((child) => child.getMaxIntrinsicWidth(double.infinity))
      .fold(0, math.max);

  @override
  double computeMinIntrinsicHeight(double width) => width.isFinite
      ? _flow(width, (child, width) => child.getMinIntrinsicHeight(width))
      : 0;

  @override
  double computeMaxIntrinsicHeight(double width) => width.isFinite
      ? _flow(width, (child, width) => child.getMaxIntrinsicHeight(width))
      : 0;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
