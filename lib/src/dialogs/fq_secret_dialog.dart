import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../fields/fq_text_field.dart';
import '../text/fq_balanced_text.dart';
import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';
import 'fq_dialog_frame.dart';

/// What `FqDialogs.secret` answered: the typed text, or the other
/// way ([alternative]).
final class FqSecretAnswer {
  /// The secret was typed.
  const FqSecretAnswer.typed(String this.text) : alternative = false;

  /// The other way was picked.
  const FqSecretAnswer.alternative() : text = null, alternative = true;

  /// What was typed, or null for the other way.
  final String? text;

  /// Whether the other way was picked.
  final bool alternative;
}

/// Asks for a secret made of digits, and shows none of them.
class FqSecretDialog extends StatefulWidget {
  /// A dialog with one hidden field.
  const FqSecretDialog({
    required this.title,
    required this.message,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.cancelLabel,
    this.alternativeLabel,
    this.alternativeIcon,
    super.key,
  });

  /// What it is about.
  final String title;

  /// What it says.
  final String message;

  /// The name of the field.
  final String fieldLabel;

  /// The words on the button that answers.
  final String confirmLabel;

  /// The words on the button that closes it.
  final String cancelLabel;

  /// The words on the button for another way, or null for none.
  final String? alternativeLabel;

  /// Shown on that button.
  final IconData? alternativeIcon;

  @override
  State<FqSecretDialog> createState() => _SecretDialogState();
}

/// It owns the field's controller, and keeps nothing else.
class _SecretDialogState extends State<FqSecretDialog> {
  late final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    void typed() => navigator.pop(FqSecretAnswer.typed(_controller.text));
    final alternative = widget.alternativeLabel;
    return FqDialogFrame(
      title: widget.title,
      tone: FqTone.warning,
      icon: Icons.lock_outline_rounded,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FqBalancedText(
            widget.message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: FqColors.of(context).muted, height: 1.6),
          ),
          const SizedBox(height: FqSpacing.s3),
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: true,
            // A keyboard keeps nothing of a secret.
            enableSuggestions: false,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            inputFormatters: const <TextInputFormatter>[FqDigitsFormatter()],
            decoration: fqInputDecoration(context, label: widget.fieldLabel),
            onSubmitted: (_) => typed(),
          ),
        ],
      ),
      actions: <Widget>[
        FqButton(label: widget.confirmLabel, expand: true, onPressed: typed),
        if (alternative != null)
          FqButton(
            label: alternative,
            icon: widget.alternativeIcon,
            variant: FqButtonVariant.tonal,
            expand: true,
            onPressed: () => navigator.pop(const FqSecretAnswer.alternative()),
          ),
        FqButton(
          label: widget.cancelLabel,
          variant: FqButtonVariant.outlined,
          expand: true,
          onPressed: navigator.pop,
        ),
      ],
    );
  }
}
