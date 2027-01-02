import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import 'fq_digit_boxes.dart';
import 'fq_form_errors.dart';
import 'fq_text_field.dart';

/// How an [FqPasscodeField] looks. The app picks one for all its pages.
enum FqPasscodeLook {
  /// One field, with the same ground and corners as the others.
  field,

  /// A box for each digit. It shows how many digits there can be.
  boxes,
}

/// A secret number with an eye that shows or hides it, in one of two looks.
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
    this.look = FqPasscodeLook.field,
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

  /// One field, or a box for each digit.
  final FqPasscodeLook look;

  @override
  State<FqPasscodeField> createState() => _FqPasscodeFieldState();
}

class _FqPasscodeFieldState extends State<FqPasscodeField> {
  final ValueNotifier<bool> _hidden = ValueNotifier<bool>(true);
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _hidden.dispose();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FqErrorAnchor(
    hasError: widget.errorText != null,
    child: ValueListenableBuilder<bool>(
      valueListenable: _hidden,
      builder: (context, hidden, _) => switch (widget.look) {
        FqPasscodeLook.field => _input(
          hidden: hidden,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(letterSpacing: 8),
          decoration: fqInputDecoration(
            context,
            label: widget.label,
            errorText: widget.errorText,
            suffixIcon: _eye(hidden),
          ).copyWith(counterText: ''),
        ),
        FqPasscodeLook.boxes => _boxed(context, hidden),
      },
    ),
  );

  Widget _eye(bool hidden) => IconButton(
    tooltip: hidden ? widget.showLabel : widget.hideLabel,
    icon: Icon(
      hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
    ),
    onPressed: () => _hidden.value = !hidden,
  );

  Widget _input({
    required bool hidden,
    required InputDecoration decoration,
    TextStyle? style,
    bool showCursor = true,
  }) => TextField(
    controller: _controller,
    focusNode: _focus,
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
    showCursor: showCursor,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    style: style,
    decoration: decoration,
  );

  Widget _boxed(BuildContext context, bool hidden) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final error = widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Said by the field itself.
        ExcludeSemantics(child: Text(widget.label, style: text.labelLarge)),
        const SizedBox(height: FqSpacing.s1 + FqSpacing.s0_5),
        Row(
          children: <Widget>[
            Expanded(
              child: Stack(
                children: <Widget>[
                  ExcludeSemantics(
                    child: ListenableBuilder(
                      listenable: Listenable.merge(<Listenable>[
                        _controller,
                        _focus,
                      ]),
                      builder: (context, _) => FqDigitBoxes(
                        typed: _controller.text,
                        length: widget.maxLength,
                        hasFocus: _focus.hasFocus,
                        isWrong: error != null,
                        isHidden: hidden,
                      ),
                    ),
                  ),
                  // The field itself: takes every tap and key, and draws
                  // nothing.
                  Positioned.fill(
                    child: Semantics(
                      label: widget.label,
                      child: _input(
                        hidden: hidden,
                        showCursor: false,
                        style: const TextStyle(
                          color: Colors.transparent,
                          fontSize: 1,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                          filled: false,
                          // As tall as the boxes, so that a touch on any part
                          // of them reaches it.
                          contentPadding: EdgeInsets.symmetric(
                            vertical: FqSizes.touchMin / 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FqSpacing.s1),
            _eye(hidden),
          ],
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: FqSpacing.s2),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: text.bodySmall?.copyWith(color: colors.dangerInk),
            ),
          ),
        ],
      ],
    );
  }
}
