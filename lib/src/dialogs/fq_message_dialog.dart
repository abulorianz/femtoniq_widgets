import 'package:material_ui/material_ui.dart';

import '../text/fq_balanced_text.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tone.dart';
import 'fq_dialog_frame.dart';

/// A message and the buttons that answer it: a confirmation, a notice, or a
/// few ways on.
class FqMessageDialog extends StatelessWidget {
  /// A dialog that says [message].
  const FqMessageDialog({
    required this.title,
    required this.message,
    required this.tone,
    required this.actions,
    this.icon,
    super.key,
  });

  /// What it is about.
  final String? title;

  /// What it says.
  final String message;

  /// The color of its mark.
  final FqTone tone;

  /// Shown in place of the [tone]'s own.
  final IconData? icon;

  /// Stacked full width, the main one first.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => FqDialogFrame(
    title: title,
    tone: tone,
    icon: icon,
    content: FqBalancedText(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: FqColors.of(context).muted, height: 1.6),
    ),
    actions: actions,
  );
}
