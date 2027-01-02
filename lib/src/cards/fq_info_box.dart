import 'package:material_ui/material_ui.dart';

import '../text/fq_balanced_text.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// A short note beside a form or before an action: what it does, or what to
/// watch for.
class FqInfoBox extends StatelessWidget {
  /// A note that says [text].
  const FqInfoBox({
    required this.text,
    this.title,
    this.icon,
    this.tone = FqTone.info,
    this.footer,
    super.key,
  });

  /// What it says.
  final String text;

  /// Bold first words.
  final String? title;

  /// Shown before the words, in place of the [tone]'s own.
  final IconData? icon;

  /// Its colors.
  final FqTone tone;

  /// Under the words, on the same ground: what can be done about it.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final (:ink, :ground) = fqToneColors(context, tone);
    final body = Theme.of(context).textTheme.bodyMedium;
    final heading = title;
    return DecoratedBox(
      decoration: BoxDecoration(color: ground, borderRadius: FqRadii.lgAll),
      child: Padding(
        padding: const EdgeInsets.all(FqSpacing.s4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon ?? fqToneIcon(tone), size: 20, color: ink),
            const SizedBox(width: FqSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FqBalancedText.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        if (heading != null)
                          TextSpan(
                            text: '$heading ',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        TextSpan(text: text),
                      ],
                    ),
                    style: body?.copyWith(height: 1.6),
                  ),
                  if (footer case final footer?) ...<Widget>[
                    const SizedBox(height: FqSpacing.s3),
                    footer,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
