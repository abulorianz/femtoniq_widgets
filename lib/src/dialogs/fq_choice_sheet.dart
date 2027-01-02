import 'package:material_ui/material_ui.dart';

import '../choices/fq_choice_tile.dart';
import '../theme/fq_tokens.dart';

/// One way on in `FqDialogs.choose` and `FqDialogs.pick`.
final class FqChoice<T> {
  /// A way on that says [label].
  const FqChoice({required this.label, required this.value, this.icon});

  /// What it is called.
  final String label;

  /// What picking it returns.
  final T value;

  /// Shown beside the label.
  final IconData? icon;
}

/// What `FqDialogs.pick` shows: a tap picks one and closes.
class FqChoiceList<T> extends StatelessWidget {
  /// A list of [choices].
  const FqChoiceList({required this.choices, this.isSelected, super.key});

  /// One of these is picked.
  final List<FqChoice<T>> choices;

  /// Whether a value is the one picked now.
  final bool Function(T value)? isSelected;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      for (final choice in choices)
        Padding(
          padding: const EdgeInsets.only(bottom: FqSpacing.s2),
          child: FqChoiceTile(
            label: choice.label,
            leading: switch (choice.icon) {
              final icon? => Icon(icon),
              null => null,
            },
            selected: isSelected?.call(choice.value) ?? false,
            onTap: () => Navigator.of(context).pop(choice.value),
          ),
        ),
    ],
  );
}
