import 'package:material_ui/material_ui.dart';

import '../text/fq_balanced_text.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A titled group of what belongs together: a calm surface with a thin border,
/// the title above its content.
class FqSectionCard extends StatelessWidget {
  /// A card for [child], under [title].
  const FqSectionCard({
    required this.title,
    required this.child,
    this.caption,
    this.action,
    super.key,
  });

  /// What the group is.
  final String title;

  /// What helps with it, under the title.
  final String? caption;

  /// A quiet action at the end of the title's line.
  final Widget? action;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final hint = caption;
    final end = action;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: FqRadii.lgAll,
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(FqSpacing.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // The action goes under the title when both do not fit, so a
            // large text never breaks the title's word.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: FqSpacing.s3,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleMedium),
                ),
                ?end,
              ],
            ),
            if (hint != null) ...<Widget>[
              const SizedBox(height: FqSpacing.s1),
              FqBalancedText(
                hint,
                style: text.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
            const SizedBox(height: FqSpacing.s4),
            child,
          ],
        ),
      ),
    );
  }
}
