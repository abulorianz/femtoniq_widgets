import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';
import 'fq_dialog_frame.dart';

/// One value in `FqDialogs.copyLines`: its label and the text that
/// is shown and copied.
final class FqCopyLine {
  /// A line that shows [value].
  const FqCopyLine({required this.label, required this.value});

  /// What the value is.
  final String label;

  /// Shown and copied as it is.
  final String value;
}

/// Values to hand on, with one copy button for all of them.
class FqCopyLinesDialog extends StatelessWidget {
  /// A dialog that shows [lines].
  const FqCopyLinesDialog({
    required this.title,
    required this.message,
    required this.lines,
    required this.copyLabel,
    required this.copiedLabel,
    required this.closeLabel,
    required this.onCopy,
    required this.tone,
    this.icon,
    super.key,
  });

  /// What it is about.
  final String title;

  /// What it says.
  final String message;

  /// The values, copied together.
  final List<FqCopyLine> lines;

  /// The words on the button that copies.
  final String copyLabel;

  /// Its words for a moment after it copied.
  final String copiedLabel;

  /// The words on the button that closes it.
  final String closeLabel;

  /// Whether it copied.
  final Future<bool> Function(String text) onCopy;

  /// The color of its mark.
  final FqTone tone;

  /// Shown in place of the [tone]'s own.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FqDialogFrame(
    title: title,
    tone: tone,
    icon: icon,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: FqColors.of(context).muted, height: 1.6),
        ),
        for (final line in lines) ...<Widget>[
          const SizedBox(height: FqSpacing.s3),
          _CopyLineTile(line: line),
        ],
      ],
    ),
    actions: <Widget>[
      _CopyAllButton(
        text: lines.map((line) => '${line.label}: ${line.value}').join('\n'),
        copyLabel: copyLabel,
        copiedLabel: copiedLabel,
        onCopy: onCopy,
      ),
      FqButton(
        label: closeLabel,
        variant: FqButtonVariant.outlined,
        expand: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

/// A label and its value, the value left to right (a username or digits
/// must not be reordered inside Arabic) on the label's side.
class _CopyLineTile extends StatelessWidget {
  const _CopyLineTile({required this.line});

  final FqCopyLine line;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FqSpacing.s4,
        vertical: FqSpacing.s2,
      ),
      decoration: BoxDecoration(
        borderRadius: FqRadii.mdAll,
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            line.label,
            style: text.labelMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: FqSpacing.s1),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
              // Copied with the button alone: a copy of a selection is kept by
              // the keyboard.
              child: Text(
                line.value,
                style: text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Copies [text] and says «copied» on itself for two seconds.
class _CopyAllButton extends StatefulWidget {
  const _CopyAllButton({
    required this.text,
    required this.copyLabel,
    required this.copiedLabel,
    required this.onCopy,
  });

  final String text;
  final String copyLabel;
  final String copiedLabel;
  final Future<bool> Function(String text) onCopy;

  @override
  State<_CopyAllButton> createState() => _CopyAllButtonState();
}

class _CopyAllButtonState extends State<_CopyAllButton> {
  /// Whether the button says «copied»: a moment of its look only.
  final ValueNotifier<bool> _copied = ValueNotifier<bool>(false);
  Timer? _reset;

  static const Duration _copiedFor = Duration(seconds: 2);

  @override
  void dispose() {
    _reset?.cancel();
    _copied.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    if (!await widget.onCopy(widget.text) || !mounted) return;
    _copied.value = true;
    _reset?.cancel();
    _reset = Timer(_copiedFor, () => _copied.value = false);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: _copied,
    builder: (context, copied, _) => Semantics(
      liveRegion: copied,
      child: FqButton(
        label: copied ? widget.copiedLabel : widget.copyLabel,
        icon: copied ? Icons.check_rounded : Icons.copy_rounded,
        expand: true,
        onPressed: _copy,
      ),
    ),
  );
}
