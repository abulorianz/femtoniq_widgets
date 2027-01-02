import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A filter above a list. Tapping selects it; with [onDeleted] it also shows a remove
/// mark, for a filter the user added.
class FqFilterChip extends StatelessWidget {
  /// A filter that says [label].
  const FqFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.onDeleted,
    this.deleteTooltip,
    super.key,
  });

  /// The name of the filter.
  final String label;

  /// Whether the list is filtered by it.
  final bool selected;

  /// Told the new state. `null` turns the chip off.
  final ValueChanged<bool>? onSelected;

  /// Removes the filter. `null` shows no remove mark.
  final VoidCallback? onDeleted;

  /// The remove mark's label; required with [onDeleted].
  final String? deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final remove = onDeleted;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      onDeleted: remove,
      deleteButtonTooltipMessage: deleteTooltip,
      deleteIconColor: selected ? colors.primary : colors.muted,
      deleteIcon: remove == null ? null : const Icon(Icons.close, size: 16),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? colors.primary : colors.ink,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      backgroundColor: colors.surface,
      selectedColor: colors.soft,
      side: BorderSide(color: selected ? colors.soft : colors.line),
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: FqSpacing.s1),
    );
  }
}
