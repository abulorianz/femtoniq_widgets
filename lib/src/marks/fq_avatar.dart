import 'package:material_ui/material_ui.dart';

import '../theme/fq_tone.dart';

/// A mark with initials or an icon, on a soft ground of its [hue].
class FqAvatar extends StatelessWidget {
  /// A mark with the initials of [text].
  const FqAvatar.text(
    String this.text, {
    this.size = 40,
    this.archived = false,
    this.hue = FqHue.primary,
    super.key,
  }) : icon = null;

  /// A mark with [icon].
  const FqAvatar.icon(
    IconData this.icon, {
    this.size = 40,
    this.archived = false,
    this.hue = FqHue.primary,
    super.key,
  }) : text = null;

  /// A name. The first letters of its first two words are shown.
  final String? text;

  /// Shown in place of initials.
  final IconData? icon;

  /// Its height and width.
  final double size;

  /// Greys it, whatever its [hue].
  final bool archived;

  /// Its color, which says what kind of thing it is.
  final FqHue hue;

  /// The first letters of the first two words of [name].
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    // As a person counts letters: an emoji is one.
    final first = words.first.characters.take(1);
    final second = words.length > 1 ? words[1].characters.take(1) : '';
    return '$first$second';
  }

  @override
  Widget build(BuildContext context) {
    final (:ink, :ground) = (archived ? FqHue.neutral : hue).colorsOf(context);
    final word = text;
    final mark = icon;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: ink.withValues(alpha: 0.16)),
        ),
        alignment: Alignment.center,
        child: mark != null
            ? Icon(mark, size: size * 0.5, color: ink)
            : Text(
                initials(word ?? ''),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: ink, fontSize: size * 0.36),
              ),
      ),
    );
  }
}
