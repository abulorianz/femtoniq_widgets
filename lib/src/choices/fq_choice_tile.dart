import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One choice in a sheet that picks one thing, such as an order or a language: its
/// icon, its name, a detail or a count, and a check when it is the current one.
class FqChoiceTile extends StatelessWidget {
  /// A choice that says [label].
  const FqChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.detail,
    this.trailing,
    super.key,
  });

  /// The name of the choice.
  final String label;

  /// Whether it is the current one.
  final bool selected;

  /// Picks it.
  final VoidCallback onTap;

  /// Before the name, such as an icon.
  final Widget? leading;

  /// A note under the name.
  final String? detail;

  /// Such as a count; the check follows it when [selected].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final start = leading;
    final end = trailing;
    final note = detail;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.soft : Colors.transparent,
        borderRadius: FqRadii.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: FqSizes.touchMin + FqSpacing.s2,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FqSpacing.s3,
                vertical: FqSpacing.s2,
              ),
              child: Row(
                children: <Widget>[
                  if (start != null) ...<Widget>[
                    IconTheme.merge(
                      data: IconThemeData(
                        color: selected ? colors.primary : colors.muted,
                      ),
                      child: start,
                    ),
                    const SizedBox(width: FqSpacing.s3),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          label,
                          style: text.titleSmall?.copyWith(
                            color: selected ? colors.primary : colors.ink,
                            fontWeight: selected ? FontWeight.w700 : null,
                          ),
                        ),
                        if (note != null && note.isNotEmpty)
                          Text(
                            note,
                            style: text.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (end != null) ...<Widget>[
                    const SizedBox(width: FqSpacing.s3),
                    DefaultTextStyle.merge(
                      style: text.titleSmall?.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                      child: end,
                    ),
                  ],
                  if (selected) ...<Widget>[
                    const SizedBox(width: FqSpacing.s2),
                    Icon(Icons.check_rounded, color: colors.primary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
