import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import 'fq_text_field.dart';

/// An amount of money with its unit beside it. It is an [FqTextField] of money,
/// so it groups, reads and reports the amount exactly as every other one.
class FqMoneyField extends StatelessWidget {
  /// An amount for [label].
  const FqMoneyField({
    required this.label,
    required this.unit,
    required this.onChanged,
    this.initialValue,
    this.errorText,
    this.mandatory = false,
    super.key,
  });

  /// What is filled in, in a word or two.
  final String label;

  /// Such as `IQD`; nothing is shown while it is not known.
  final String? unit;

  /// The amount as typed, without the commas it shows.
  final ValueChanged<String> onChanged;

  /// What it holds when it comes on screen.
  final String? initialValue;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Whether it has to be filled: a red mark after [label].
  final bool mandatory;

  @override
  Widget build(BuildContext context) => FqTextField(
    label: label,
    mandatory: mandatory,
    initialValue: initialValue,
    number: FqNumberKind.money,
    suffixText: unit,
    errorText: errorText,
    onChanged: onChanged,
  );
}
