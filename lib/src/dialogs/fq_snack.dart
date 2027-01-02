import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';
import 'fq_dialogs.dart';

/// A floating message in the colors of its tone, with its mark in a small tile,
/// and an action where there is one.
abstract final class FqSnack {
  /// Shows [message]; an earlier one is cleared first. One with a [title], or a
  /// long one, is a dialog that waits until it is read, unless it has an
  /// action.
  static void show(
    BuildContext context, {
    required String message,
    String? title,
    FqTone tone = FqTone.info,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    assert(
      messenger != null,
      'No ScaffoldMessenger above this context: the message would be lost.',
    );
    if (messenger == null) return;
    messenger.clearSnackBars();
    if ((title != null || message.length > _longestHere) && onAction == null) {
      _ask(
        Navigator.of(context, rootNavigator: true),
        message: message,
        title: title,
        tone: tone,
        icon: icon,
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: readingTime(message, title: title, tone: tone),
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(
          FqSpacing.s4,
          0,
          FqSpacing.s4,
          FqSpacing.s4,
        ),
        content: _SnackBody(
          title: title,
          message: message,
          tone: tone,
          icon: icon ?? fqToneIcon(tone),
          actionLabel: onAction == null ? null : actionLabel,
          onAction: actionLabel == null ? null : onAction,
        ),
      ),
    );
  }

  /// The letters of a message that is read at a glance.
  static const int _longestHere = 120;

  /// The long messages on the screen, each of its app: the same one is not
  /// said over itself.
  static final Set<(NavigatorState, String)> _asked =
      <(NavigatorState, String)>{};

  /// After this frame's work: whoever says something and closes a page
  /// closes the page, and not the dialog.
  static void _ask(
    NavigatorState navigator, {
    required String message,
    required String? title,
    required FqTone tone,
    required IconData? icon,
  }) {
    final asked = (navigator, message);
    if (!_asked.add(asked)) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) async {
        try {
          if (!navigator.mounted) return;
          await FqDialogs.notice(
            navigator.context,
            title: title,
            message: message,
            closeLabel: MaterialLocalizations.of(navigator.context)
                .okButtonLabel,
            tone: tone,
            icon: icon,
          );
        } finally {
          _asked.remove(asked);
        }
      })
      ..ensureVisualUpdate();
  }

  /// How long a message stays: long enough to be read. A base time, then more
  /// for each word. An error or a warning starts longer, for there is something
  /// to do about it.
  static Duration readingTime(
    String message, {
    String? title,
    FqTone tone = FqTone.info,
  }) {
    final base = switch (tone) {
      FqTone.danger || FqTone.warning => _alertBase,
      _ => _calmBase,
    };
    final words =
        _space.allMatches('${title ?? ''} $message'.trim()).length + 1;
    final time = base + _perWord * words;
    return time > _longest ? _longest : time;
  }

  static const Duration _calmBase = Duration(milliseconds: 2500);
  static const Duration _alertBase = Duration(seconds: 4);

  /// About 200 words a minute.
  static const Duration _perWord = Duration(milliseconds: 300);
  static const Duration _longest = Duration(seconds: 12);
  static final RegExp _space = RegExp(r'\s+');

  /// Says that something went well.
  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, tone: FqTone.success);

  /// Says what went wrong.
  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, tone: FqTone.danger);
}

class _SnackBody extends StatelessWidget {
  const _SnackBody({
    required this.title,
    required this.message,
    required this.tone,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
  });

  final String? title;
  final String message;
  final FqTone tone;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = FqColors.of(context);
    final (:ink, :ground) = fqToneColors(context, tone);
    final text = Theme.of(context).textTheme;
    final border = ink.withValues(alpha: 0.22);
    final heading = title;
    final action = actionLabel;
    final onPressed = onAction;
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(ground, colors.surface),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Icon(icon, color: ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (heading != null && heading.trim().isNotEmpty) ...<Widget>[
                  Text(
                    heading,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: heading == null ? colors.ink : colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (action != null && onPressed != null) ...<Widget>[
            const SizedBox(width: 10),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                onPressed();
              },
              style: TextButton.styleFrom(
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: border),
                ),
              ),
              child: Text(action),
            ),
          ],
        ],
      ),
    );
  }
}
