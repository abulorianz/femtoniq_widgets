import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../fields/fq_text_field.dart';
import '../text/fq_balanced_text.dart';
import '../text/fq_digits.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';
import 'fq_dialog_frame.dart';

/// Asks for a text. It owns the field's controller, so that it is disposed with
/// the dialog.
class FqTextInputDialog extends StatefulWidget {
  /// A dialog with one field.
  const FqTextInputDialog({
    required this.title,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.initialValue,
    this.message,
    this.number,
    this.requiredMessage,
    this.validate,
    this.maxLength,
    this.maxLines = 1,
    super.key,
  });

  /// What it is about.
  final String title;

  /// The name of the field.
  final String fieldLabel;

  /// The words on the button that answers.
  final String confirmLabel;

  /// The words on the button that closes it.
  final String cancelLabel;

  /// What the field starts with.
  final String initialValue;

  /// Shown above the field.
  final String? message;

  /// The field must be filled: its label gets a mark, and confirming it empty
  /// shows this under it instead of closing.
  final String? requiredMessage;

  /// What is wrong with an answer, or `null`.
  final String? Function(String text)? validate;

  /// Takes a number of this kind, such as an amount shown `1,250,000` while it
  /// is typed. The answer has no commas.
  final FqNumberKind? number;

  /// The longest answer; the field counts down to it.
  final int? maxLength;

  /// Lines the field grows to; more than one makes Enter a new line.
  final int maxLines;

  @override
  State<FqTextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<FqTextInputDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: switch (widget.number) {
      final kind? => FqNumberFormatter.group(
        FqNumberFormatter.clean(widget.initialValue, kind),
      ),
      null => widget.initialValue,
    },
  );

  String get _answer => switch (widget.number) {
    final kind? => FqNumberFormatter.clean(_controller.text, kind),
    null => _controller.text,
  };

  /// Shown under the field once it was confirmed empty, or wrong.
  final ValueNotifier<String?> _error = ValueNotifier<String?>(null);

  void _confirm(NavigatorState navigator) {
    final missing = widget.requiredMessage;
    final wrong = missing != null && _answer.trim().isEmpty
        ? missing
        : widget.validate?.call(_answer);
    if (wrong != null) {
      _error.value = wrong;
      return;
    }
    navigator.pop(_answer);
  }

  @override
  void dispose() {
    _controller.dispose();
    _error.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final number = widget.number;
    final note = widget.message;
    final field = ValueListenableBuilder<String?>(
      valueListenable: _error,
      builder: (context, error, _) => TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        minLines: 1,
        maxLines: widget.maxLines,
        keyboardType: number != null
            ? TextInputType.number
            : widget.maxLines > 1
            ? TextInputType.multiline
            : null,
        textDirection: number == null ? null : TextDirection.ltr,
        inputFormatters: <TextInputFormatter>[
          if (number == null)
            const FqDigitsFormatter()
          else
            FqNumberFormatter(number),
        ],
        decoration: InputDecoration(
          label: FqFieldLabel(
            widget.fieldLabel,
            mandatory: widget.requiredMessage != null,
          ),
          errorText: error,
        ),
        onChanged: (_) => _error.value = null,
        onSubmitted: (_) => _confirm(navigator),
      ),
    );
    return FqDialogFrame(
      title: widget.title,
      tone: FqTone.info,
      icon: Icons.edit_note_rounded,
      content: note == null
          ? field
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FqBalancedText(
                  note,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: FqSpacing.s3),
                field,
              ],
            ),
      actions: <Widget>[
        FqButton(
          label: widget.confirmLabel,
          expand: true,
          onPressed: () => _confirm(navigator),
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
