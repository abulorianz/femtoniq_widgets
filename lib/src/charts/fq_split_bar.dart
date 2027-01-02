import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// One part of a [FqSplitBar].
final class FqSplitPart {
  /// A part named [label].
  const FqSplitPart({
    required this.label,
    required this.value,
    required this.share,
    required this.hue,
    this.selected = false,
    this.onTap,
  });

  /// The name of the part.
  final String label;

  /// Already formatted, such as an amount with its currency.
  final String value;

  /// Its size next to the other parts, for drawing only; zero or less
  /// takes no room in the bar and keeps its line under it.
  final double share;

  /// Its color in the bar.
  final FqHue hue;

  /// Whether the page is filtered by it.
  final bool selected;

  /// Filters by it. `null` where it cannot be pressed.
  final VoidCallback? onTap;
}

/// What a total is made of: one bar split by share, and under it each part's
/// color, name and value, so that nothing depends on the color alone. A part
/// with [FqSplitPart.onTap] filters by it.
class FqSplitBar extends StatelessWidget {
  /// A bar of [parts].
  const FqSplitBar({required this.parts, super.key});

  /// What the total is made of, in the order it is drawn.
  final List<FqSplitPart> parts;

  static const double _height = 12;

  /// The thinnest a part gets, so a small one is still seen.
  static const double _leastShare = 0.02;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final drawn = <FqSplitPart>[
      for (final part in parts)
        if (part.share > 0 && part.share.isFinite) part,
    ];
    final whole = drawn.fold<double>(0, (sum, part) => sum + part.share);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: FqRadii.pillAll,
            child: SizedBox(
              height: _height,
              child: drawn.isEmpty
                  ? ColoredBox(color: colors.line)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final (index, part) in drawn.indexed) ...<Widget>[
                          if (index > 0) const SizedBox(width: FqSpacing.s0_5),
                          Expanded(
                            flex: _flexOf(part.share / whole),
                            child: ColoredBox(
                              color: part.hue.colorsOf(context).ink,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: FqSpacing.s2),
        for (final part in parts) _Line(part: part),
      ],
    );
  }

  static int _flexOf(double fraction) =>
      ((fraction < _leastShare ? _leastShare : fraction) * 1000).round();
}

class _Line extends StatelessWidget {
  const _Line({required this.part});

  final FqSplitPart part;

  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final tap = part.onTap;
    final line = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FqSpacing.s2,
        vertical: FqSpacing.s1,
      ),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: part.hue.colorsOf(context).ink,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: _dot),
          ),
          const SizedBox(width: FqSpacing.s2),
          Expanded(
            child: Text(
              part.label,
              style: text.bodyMedium?.copyWith(
                fontWeight: part.selected ? FontWeight.w600 : null,
              ),
            ),
          ),
          const SizedBox(width: FqSpacing.s2),
          Expanded(
            child: Text(
              part.value,
              textAlign: TextAlign.end,
              style: text.titleSmall?.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    if (tap == null) return MergeSemantics(child: line);
    return Semantics(
      button: true,
      selected: part.selected,
      child: Material(
        color: part.selected ? colors.soft : Colors.transparent,
        borderRadius: FqRadii.smAll,
        child: InkWell(
          onTap: tap,
          borderRadius: FqRadii.smAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
            child: Center(child: line),
          ),
        ),
      ),
    );
  }
}
