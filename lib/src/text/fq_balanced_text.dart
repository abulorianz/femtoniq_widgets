import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A heading or a message whose lines are about as long as each other, so that no
/// word is left alone on the last one. It takes as many lines as it would anyway.
class FqBalancedText extends StatelessWidget {
  /// Balances [data].
  const FqBalancedText(
    String this.data, {
    this.style,
    this.textAlign = TextAlign.start,
    super.key,
  }) : span = null;

  /// Balances [span].
  const FqBalancedText.rich(
    InlineSpan this.span, {
    this.style,
    this.textAlign = TextAlign.start,
    super.key,
  }) : data = null;

  /// The text, or null when it is a [span].
  final String? data;

  /// The text with styles of its own, or null when it is [data].
  final InlineSpan? span;

  /// Merged with the style around it.
  final TextStyle? style;

  /// Where the lines start.
  final TextAlign textAlign;

  /// The longest line that the eye follows back to the next one, in letters of this
  /// size: on a wide window the box is wide and its lines are not.
  static const double _longest = 31;

  double _room(BuildContext context) {
    final size =
        style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14;
    return MediaQuery.textScalerOf(context).scale(size) * _longest;
  }

  @override
  Widget build(BuildContext context) => _Balanced(
    align: textAlign,
    direction: Directionality.of(context),
    longest: _room(context),
    child: switch (span) {
      final span? => Text.rich(span, style: style, textAlign: textAlign),
      null => Text(data!, style: style, textAlign: textAlign),
    },
  );
}

class _Balanced extends SingleChildRenderObjectWidget {
  const _Balanced({
    required this.align,
    required this.direction,
    required this.longest,
    required super.child,
  });

  final TextAlign align;
  final TextDirection direction;
  final double longest;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBalanced(align, direction, longest);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBalanced)
      ..align = align
      ..direction = direction
      ..longest = longest
      ..markNeedsLayout();
  }
}

class _RenderBalanced extends RenderShiftedBox {
  _RenderBalanced(this.align, this.direction, this.longest) : super(null);

  TextAlign align;
  TextDirection direction;
  double longest;

  /// Close enough: a few dots more or less are not seen.
  static const double _step = 4;

  /// The narrowest room in which the text is no taller than in all of it.
  double _roomIn(BoxConstraints constraints) {
    final text = child!;
    final widest = math.min(constraints.maxWidth, longest);
    if (text.getMaxIntrinsicWidth(double.infinity) <= widest) {
      return widest;
    }
    double heightIn(double width) =>
        text.getDryLayout(BoxConstraints(maxWidth: width)).height;
    final height = heightIn(widest);
    var least = text.getMinIntrinsicWidth(double.infinity);
    var room = widest;
    while (room - least > _step) {
      final half = (room + least) / 2;
      if (heightIn(half) > height) {
        least = half;
      } else {
        room = half;
      }
    }
    return room;
  }

  @override
  void performLayout() {
    final text = child!
      ..layout(
        BoxConstraints(maxWidth: _roomIn(constraints)),
        parentUsesSize: true,
      );
    size = constraints.constrain(text.size);
    final left = switch (align) {
      TextAlign.left => true,
      TextAlign.right => false,
      TextAlign.end => direction == TextDirection.rtl,
      _ => direction == TextDirection.ltr,
    };
    final over = size.width - text.size.width;
    (text.parentData! as BoxParentData).offset = Offset(
      align == TextAlign.center ? over / 2 : (left ? 0 : over),
      0,
    );
  }

  /// As tall as it will be drawn: in lines no longer than [longest].
  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    child!.getDryLayout(BoxConstraints(maxWidth: _roomIn(constraints))),
  );
}
