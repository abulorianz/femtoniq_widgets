import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// The bar over a list: how many rows, the filters that are on, and clearing
/// them.
class FqListHeader extends StatelessWidget {
  /// A bar that says [countLabel].
  const FqListHeader({
    required this.countLabel,
    this.filters = const <Widget>[],
    this.clearLabel,
    this.onClearAll,
    super.key,
  });

  /// How many rows, already worded.
  final String countLabel;

  /// The filters that are on, such as chips.
  final List<Widget> filters;

  /// Shown with [onClearAll] while a filter is on.
  final String? clearLabel;

  /// Takes every filter off.
  final VoidCallback? onClearAll;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final clear = onClearAll;
    final label = clearLabel;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: FqRadii.pillAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FqSpacing.s3,
                vertical: FqSpacing.s1,
              ),
              child: Text(
                countLabel,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: colors.primary),
              ),
            ),
          ),
          for (final filter in filters) ...<Widget>[
            const SizedBox(width: FqSpacing.s2),
            filter,
          ],
          if (filters.isNotEmpty && clear != null && label != null) ...<Widget>[
            const SizedBox(width: FqSpacing.s2),
            TextButton(
              onPressed: clear,
              style: TextButton.styleFrom(foregroundColor: colors.dangerInk),
              child: Text(label),
            ),
          ],
        ],
      ),
    );
  }
}
