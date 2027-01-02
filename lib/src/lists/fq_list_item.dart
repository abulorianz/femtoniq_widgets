import 'package:material_ui/material_ui.dart';

import '../layout/fq_end_row.dart';
import '../marks/fq_pill.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';

/// One row of a list: a calm card with an optional start and end, which can be
/// pressed.
///
/// Swiping is optional. A swipe never removes the row by itself: it calls the
/// action and springs back, and the row leaves when the app drops it. So a
/// refused delete never leaves a hole.
class FqListItem extends StatelessWidget {
  /// A row that shows [content].
  const FqListItem({
    required this.content,
    this.leading,
    this.trailing,
    this.footer,
    this.onTap,
    this.onLongPress,
    this.archived = false,
    this.swipe,
    super.key,
  });

  /// What the row says, such as an [FqListContent].
  final Widget content;

  /// Before the content, such as an avatar.
  final Widget? leading;

  /// After the content, such as an [FqListTrailing].
  final Widget? trailing;

  /// Under the row and as wide as the card, such as its buttons: beside
  /// [trailing] a phone has no room for them.
  final Widget? footer;

  /// Opens the row.
  final VoidCallback? onTap;

  /// Called when the row is held.
  final VoidCallback? onLongPress;

  /// Whether it is greyed, as something put away.
  final bool archived;

  /// What swiping it does, or null for nothing.
  final FqSwipeActions? swipe;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final start = leading;
    final end = trailing;
    final under = footer;
    final row = end == null
        ? Row(
            children: <Widget>[
              if (start != null) ...<Widget>[
                start,
                const SizedBox(width: FqSpacing.s3),
              ],
              Expanded(child: content),
            ],
          )
        : FqEndRow(
            start: start,
            content: content,
            end: end,
            gap: FqSpacing.s3,
            runGap: FqSpacing.s2,
          );
    final card = Semantics(
      button: onTap != null ? true : null,
      child: Material(
        color: archived ? colors.bg : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: FqRadii.lgAll,
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FqSpacing.s4,
                vertical: FqSpacing.s3,
              ),
              child: under == null
                  ? row
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        row,
                        const SizedBox(height: FqSpacing.s3),
                        under,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    final actions = swipe;
    if (actions == null) return card;
    final first = actions.start;
    final second = actions.end;
    return Dismissible(
      key: actions.key,
      direction: first != null && second != null
          ? DismissDirection.horizontal
          : (second != null
                ? DismissDirection.endToStart
                : DismissDirection.startToEnd),
      background: first == null
          ? const SizedBox.shrink()
          : _SwipeGround(
              action: first,
              alignment: AlignmentDirectional.centerStart,
            ),
      secondaryBackground: second == null
          ? null
          : _SwipeGround(
              action: second,
              alignment: AlignmentDirectional.centerEnd,
            ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          second?.onTriggered();
        } else {
          first?.onTriggered();
        }
        return false;
      },
      child: card,
    );
  }
}

/// One side of a row's swipe: what it is called, its icon and its tone.
final class FqSwipeAction {
  /// An action that says [label].
  const FqSwipeAction({
    required this.label,
    required this.icon,
    required this.onTriggered,
    this.tone = FqTone.info,
  });

  /// What it does.
  final String label;

  /// Shown beside the label.
  final IconData icon;

  /// The colors under the row while it is swiped.
  final FqTone tone;

  /// What cannot be taken back asks first, in the app; the row never leaves by
  /// itself.
  final VoidCallback onTriggered;
}

/// What swiping an [FqListItem] does: [start] is shown at the start edge, by
/// dragging the row in the reading direction; [end] at the end edge.
final class FqSwipeActions {
  /// At least one of [start] and [end].
  const FqSwipeActions({required this.key, this.start, this.end})
    : assert(start != null || end != null, 'one swipe at least');

  /// The same for the same row, such as its id, and never a new one on each
  /// build.
  final Key key;

  /// Shown at the start edge.
  final FqSwipeAction? start;

  /// Shown at the end edge.
  final FqSwipeAction? end;
}

class _SwipeGround extends StatelessWidget {
  const _SwipeGround({required this.action, required this.alignment});

  final FqSwipeAction action;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final (:ink, :ground) = fqToneColors(context, action.tone);
    return DecoratedBox(
      decoration: BoxDecoration(color: ground, borderRadius: FqRadii.lgAll),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: FqSpacing.s6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(action.icon, color: ink),
              const SizedBox(width: FqSpacing.s2),
              Text(
                action.label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The middle of an [FqListItem]: a title, a detail line, and a pill when it is
/// put away.
class FqListContent extends StatelessWidget {
  /// Says [title].
  const FqListContent({
    required this.title,
    this.subtitle,
    this.archivedLabel,
    this.titleSuffix,
    this.titleMaxLines = 1,
    this.subtitleMaxLines = 1,
    this.note,
    this.noteColor,
    super.key,
  });

  /// What the row is.
  final String title;

  /// `null` where the title is what one decides on, and is never cut.
  final int? titleMaxLines;

  /// A last line in its own color, such as what is owed.
  final String? note;

  /// The color of [note].
  final Color? noteColor;

  /// The details; with [subtitleMaxLines] above 1, one on each line.
  final String? subtitle;

  /// `null` for all of them, such as where one is an amount.
  final int? subtitleMaxLines;

  /// Shown as a pill, and greys the texts, when set.
  final String? archivedLabel;

  /// Beside the title, such as a mark.
  final Widget? titleSuffix;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final archived = archivedLabel;
    final suffix = titleSuffix;
    final detail = subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                title,
                maxLines: titleMaxLines,
                overflow: titleMaxLines == null ? null : TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(
                  color: archived == null ? colors.ink : colors.muted,
                ),
              ),
            ),
            // The pill and the suffix give way too on a narrow row.
            if (archived != null) ...<Widget>[
              const SizedBox(width: FqSpacing.s2),
              Flexible(child: FqPill(label: archived)),
            ],
            if (suffix != null) ...<Widget>[
              const SizedBox(width: FqSpacing.s2),
              Flexible(child: suffix),
            ],
          ],
        ),
        if (detail != null && detail.isNotEmpty) ...<Widget>[
          const SizedBox(height: FqSpacing.s1),
          Text(
            detail,
            maxLines: subtitleMaxLines,
            overflow: subtitleMaxLines == null ? null : TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
        if (note case final line? when line.isNotEmpty)
          Text(
            line,
            style: text.bodySmall?.copyWith(color: noteColor ?? colors.muted),
          ),
      ],
    );
  }
}

/// The end of an [FqListItem]: a figure, a note under it, and small actions. No
/// figure is cut: one that has no room beside the row goes under it
/// ([FqEndRow]).
class FqListTrailing extends StatelessWidget {
  /// Says [headline], if any.
  const FqListTrailing({
    this.headline,
    this.subHeadline,
    this.headlineColor,
    this.actions = const <Widget>[],
    super.key,
  });

  /// The figure, already formatted.
  final String? headline;

  /// From the theme, such as the color of a success for money that came in.
  final Color? headlineColor;

  /// A note under the figure.
  final String? subHeadline;

  /// Small buttons under both.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final text = Theme.of(context).textTheme;
    final top = headline;
    final note = subHeadline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (top != null)
          Text(
            top,
            textAlign: TextAlign.end,
            style: text.titleSmall?.copyWith(
              color: headlineColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        if (note != null) ...<Widget>[
          const SizedBox(height: FqSpacing.s0_5),
          Text(
            note,
            textAlign: TextAlign.end,
            style: text.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
        if (actions.isNotEmpty) ...<Widget>[
          const SizedBox(height: FqSpacing.s1),
          Wrap(spacing: FqSpacing.s2, children: actions),
        ],
      ],
    );
  }
}
