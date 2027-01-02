import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One figure with its label, its unit and what it means.
class FqStatCard extends StatelessWidget {
  /// A card for [value].
  const FqStatCard({
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.valueColor,
    this.icon,
    this.selected = false,
    this.onTap,
    super.key,
  });

  /// What the figure is.
  final String label;

  /// The figure, already formatted.
  final String value;

  /// Shown after the figure, and smaller.
  final String? unit;

  /// What the figure means, under it.
  final String? caption;

  /// From the theme, such as the color of a success.
  final Color? valueColor;

  /// Shown before the label.
  final IconData? icon;

  /// Whether the page is filtered by it.
  final bool selected;

  /// Opens what the figure is made of.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final suffix = unit;
    final note = caption;
    final mark = icon;
    return Semantics(
      button: onTap != null ? true : null,
      child: Material(
        color: selected ? colors.soft : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: FqRadii.lgAll,
          side: BorderSide(color: selected ? colors.primary : colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FqSpacing.s4,
              vertical: FqSpacing.s3 + FqSpacing.s0_5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (mark != null) ...<Widget>[
                      Icon(mark, size: 16, color: colors.muted),
                      const SizedBox(width: FqSpacing.s1 + 2),
                    ],
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FqSpacing.s1),
                // A figure is never cut: it gets smaller where it has no room.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      text: value,
                      children: <InlineSpan>[
                        if (suffix != null)
                          TextSpan(
                            text: ' $suffix',
                            style: text.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    style: text.titleLarge?.copyWith(
                      color: valueColor ?? colors.ink,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                if (note != null) ...<Widget>[
                  const SizedBox(height: FqSpacing.s1),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: colors.muted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
