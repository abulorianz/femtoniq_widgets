import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// One choice among a few, shown together.
class FqChoiceBar<T> extends StatelessWidget {
  /// A bar of [options].
  const FqChoiceBar({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Each value with its words.
  final List<(T, String)> options;

  /// The value picked.
  final T selected;

  /// Told the value that is pressed.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return SegmentedButton<T>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size.fromHeight(FqSizes.touchMin),
        backgroundColor: colors.soft,
        selectedBackgroundColor: colors.primary,
        selectedForegroundColor: colors.onPrimary,
        side: BorderSide(color: colors.line),
        shape: const RoundedRectangleBorder(borderRadius: FqRadii.mdAll),
      ),
      segments: <ButtonSegment<T>>[
        for (final (value, label) in options)
          ButtonSegment<T>(value: value, label: Text(label)),
      ],
      selected: <T>{selected},
      onSelectionChanged: (values) => onSelected(values.first),
    );
  }
}
