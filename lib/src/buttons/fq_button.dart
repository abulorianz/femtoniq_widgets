import 'package:material_ui/material_ui.dart';

import '../layout/fq_flow.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// How prominent an [FqButton] is.
enum FqButtonVariant {
  /// The one main action of a screen.
  filled,

  /// A secondary action next to the main one.
  outlined,

  /// A quiet action on a soft ground.
  tonal,

  /// An action that removes or cancels something.
  danger,

  /// A quiet action beside a title or under a list, with no ground.
  text,
}

/// A labelled button. While [busy] it is off; there is no spinner.
class FqButton extends StatelessWidget implements FqStaysBelow {
  /// A button that says [label].
  const FqButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = FqButtonVariant.filled,
    this.busy = false,
    this.expand = false,
    super.key,
  });

  /// What it does, in a word or two. Never cut: a long one takes another line.
  final String label;

  /// `null` turns the button off.
  final VoidCallback? onPressed;

  /// Shown before the label.
  final IconData? icon;

  /// How prominent it is.
  final FqButtonVariant variant;

  /// Whether what it started is still running.
  final bool busy;

  /// Takes the full width of its parent.
  final bool expand;

  static const double _side = FqSpacing.s6;
  static const double _mark = 20;
  static const double _gap = FqSpacing.s2;

  /// How wide it is with [label] on one line, on a ground.
  double _lineWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style:
            Theme.of(context).filledButtonTheme.style?.textStyle
                ?.resolve(const <WidgetState>{}) ??
            Theme.of(context).textTheme.labelLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final line = painter.width.ceilToDouble();
    painter.dispose();
    return line + _side * 2 + (icon == null ? 0 : _mark + _gap);
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final (ground, ink, border) = switch (variant) {
      FqButtonVariant.filled => (colors.buttonFill, colors.buttonInk, null),
      FqButtonVariant.outlined => (colors.surface, colors.ink, colors.line),
      FqButtonVariant.tonal => (colors.soft, colors.primary, null),
      FqButtonVariant.danger => (colors.dangerInk, colors.surface, null),
      FqButtonVariant.text => (Colors.transparent, colors.primary, null),
    };
    final style = FilledButton.styleFrom(
      backgroundColor: ground,
      foregroundColor: ink,
      // Of its own strength: a button without a ground stays without one.
      disabledBackgroundColor: ground.withValues(alpha: ground.a * 0.45),
      disabledForegroundColor: ink.withValues(alpha: 0.7),
      minimumSize: Size(expand ? double.infinity : 0, FqSizes.touchMin),
      padding: EdgeInsets.symmetric(
        horizontal: variant == FqButtonVariant.text ? FqSpacing.s3 : _side,
        vertical: FqSpacing.s3,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: FqRadii.pillAll,
        side: border == null ? BorderSide.none : BorderSide(color: border),
      ),
      elevation: 0,
    );
    final mark = icon;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (mark != null) ...<Widget>[
          Icon(mark, size: _mark),
          const SizedBox(width: _gap),
        ],
        // A long label at a large text size goes on to another line: what
        // a button does is never cut.
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: style,
      child: child,
    );
  }
}

/// Two answers to one question, such as yes and no: beside each other where each fits
/// on one line, and [first] above [second] where it does not. Both take the full
/// width: [FqButton.expand].
///
/// It measures the room it gets, so it cannot stand in an [IntrinsicHeight].
class FqButtonPair extends StatelessWidget implements FqStaysBelow {
  /// Lays [first] and [second] out.
  const FqButtonPair({required this.first, required this.second, super.key});

  /// Where the line starts, or on top.
  final FqButton first;

  /// Where the line ends, or below.
  final FqButton second;

  static const double _between = FqSpacing.s3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final half = (constraints.maxWidth - _between) / 2;
      final fits =
          first._lineWidth(context) <= half &&
          second._lineWidth(context) <= half;
      return fits
          ? Row(
              spacing: _between,
              children: <Widget>[
                Expanded(child: first),
                Expanded(child: second),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: _between,
              children: <Widget>[first, second],
            );
    },
  );
}
