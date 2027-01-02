import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import 'fq_digit_boxes.dart';
import 'fq_form_errors.dart';

/// A short code of digits, one box for each. It is one field underneath, so
/// a pasted code, the keyboard's own suggestion and a screen reader all work
/// as in any other. Always left to right, as the code is written.
class FqCodeField extends StatefulWidget {
  /// A code of [length] digits.
  const FqCodeField({
    required this.label,
    required this.length,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    this.autofocus = true,
    super.key,
  });

  /// Read by screen readers; the screen says it above in its own words.
  final String label;

  /// How many digits it has.
  final int length;

  /// What is wrong with it, said whole. Null while nothing is.
  final String? errorText;

  /// Whether it can be typed in.
  final bool enabled;

  /// Whether it takes the cursor when it comes on screen, as the one thing to
  /// fill in on most pages that have it.
  final bool autofocus;

  /// Told what is typed, each time it changes.
  final ValueChanged<String> onChanged;

  @override
  State<FqCodeField> createState() => _FqCodeFieldState();
}

class _FqCodeFieldState extends State<FqCodeField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final error = widget.errorText;
    return FqErrorAnchor(
      hasError: error != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Stack(
            children: <Widget>[
              ExcludeSemantics(
                child: ListenableBuilder(
                  listenable: Listenable.merge(<Listenable>[
                    _controller,
                    _focus,
                  ]),
                  builder: (context, _) => FqDigitBoxes(
                    typed: _controller.text,
                    length: widget.length,
                    hasFocus: _focus.hasFocus,
                    isWrong: error != null,
                  ),
                ),
              ),
              // The field itself: takes every tap and key, and draws nothing.
              Positioned.fill(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.oneTimeCode],
                  inputFormatters: <TextInputFormatter>[
                    const FqNumberFormatter(FqNumberKind.whole),
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  showCursor: false,
                  enableInteractiveSelection: true,
                  expands: true,
                  maxLines: null,
                  style: const TextStyle(
                    color: Colors.transparent,
                    fontSize: 1,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    hintText: widget.label,
                    hintStyle: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 1,
                    ),
                  ),
                  onChanged: widget.onChanged,
                ),
              ),
            ],
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: FqSpacing.s2),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.dangerInk),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
