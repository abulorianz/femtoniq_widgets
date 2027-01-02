import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// One part of a whole: its name, its figure and a bar as long as its share, so
/// that several under each other compare at a glance.
///
/// The figure says it all; the bar repeats it, so a screen reader skips it.
class FqMeterRow extends StatelessWidget {
  /// A bar for [label].
  const FqMeterRow({
    required this.label,
    required this.value,
    required this.share,
    this.caption,
    this.tone = FqTone.info,
    super.key,
  });

  /// The name of the part.
  final String label;

  /// Its figure, already formatted, with its unit.
  final String value;

  /// From 0 to 1, of the longest bar beside it.
  final double share;

  /// A note under the bar.
  final String? caption;

  /// The color of the bar.
  final FqTone tone;

  static const double _barHeight = FqSpacing.s2;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = fqToneColors(context, tone).ink;
    final note = caption;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FqSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // The figure goes under the name when both do not fit.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: FqSpacing.s3,
            children: <Widget>[
              Text(label, style: text.titleSmall),
              Text(
                value,
                style: text.titleSmall?.copyWith(
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FqSpacing.s1),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: FqRadii.pillAll,
              child: SizedBox(
                height: _barHeight,
                child: ColoredBox(
                  color: colors.line,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: share.clamp(0, 1).toDouble(),
                    child: ColoredBox(color: ink),
                  ),
                ),
              ),
            ),
          ),
          if (note != null) ...<Widget>[
            const SizedBox(height: FqSpacing.s1),
            Text(note, style: text.bodySmall?.copyWith(color: colors.muted)),
          ],
        ],
      ),
    );
  }
}
