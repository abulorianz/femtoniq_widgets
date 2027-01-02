import 'package:material_ui/material_ui.dart';

import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// A small word for a state. It may say an amount, so it goes on to another
/// line and is never cut.
class FqPill extends StatelessWidget {
  /// A pill that says [label].
  const FqPill({required this.label, this.tone = FqTone.neutral, super.key});

  /// The state, in a word or two.
  final String label;

  /// Its colors.
  final FqTone tone;

  @override
  Widget build(BuildContext context) {
    final (:ink, :ground) = fqToneColors(context, tone);
    return DecoratedBox(
      decoration: BoxDecoration(color: ground, borderRadius: FqRadii.pillAll),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FqSpacing.s2,
          vertical: FqSpacing.s0_5,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: ink),
        ),
      ),
    );
  }
}
