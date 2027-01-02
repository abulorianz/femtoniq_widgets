import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import 'fq_form_errors.dart';

/// A secret number with an eye that shows or hides it.
class FqPasscodeField extends StatefulWidget {
  /// A secret for [label].
  const FqPasscodeField({
    required this.label,
    required this.showLabel,
    required this.hideLabel,
    required this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.maxLength = 6,
    this.autofocus = false,
    super.key,
  });

  /// What is filled in, in a word or two.
  final String label;

  /// The eye's tooltip while the secret is hidden.
  final String showLabel;

  /// The eye's tooltip while the secret is shown.
  final String hideLabel;

  /// Told what is typed, each time it changes.
  final ValueChanged<String> onChanged;

  /// Told the secret when the keyboard's own button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// The most digits it takes.
  final int maxLength;

  /// Whether it takes the cursor when it comes on screen.
  final bool autofocus;

  @override
  State<FqPasscodeField> createState() => _FqPasscodeFieldState();
}

class _FqPasscodeFieldState extends State<FqPasscodeField> {
  final ValueNotifier<bool> _hidden = ValueNotifier<bool>(true);

  @override
  void dispose() {
    _hidden.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: _hidden,
      builder: (context, hidden, _) => FqErrorAnchor(
        hasError: widget.errorText != null,
        child: TextField(
          obscureText: hidden,
          // Shown or hidden, a keyboard keeps nothing of a secret.
          enableSuggestions: false,
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
          inputFormatters: const <TextInputFormatter>[
            FqNumberFormatter(FqNumberKind.whole),
          ],
          autofocus: widget.autofocus,
          maxLength: widget.maxLength,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(letterSpacing: 8),
          decoration: InputDecoration(
            labelText: widget.label,
            errorText: widget.errorText,
            counterText: '',
            filled: true,
            fillColor: colors.soft,
            suffixIcon: IconButton(
              tooltip: hidden ? widget.showLabel : widget.hideLabel,
              icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
              onPressed: () => _hidden.value = !hidden,
            ),
          ),
        ),
      ),
    );
  }
}
