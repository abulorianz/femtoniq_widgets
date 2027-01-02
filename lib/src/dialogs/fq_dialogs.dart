import 'package:material_ui/material_ui.dart';

import '../buttons/fq_button.dart';
import '../choices/fq_action_tile.dart';
import '../text/fq_digits.dart';
import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';
import '../theme/fq_tone.dart';
import 'fq_action_sheet.dart';
import 'fq_choice_sheet.dart';
import 'fq_copy_lines_dialog.dart';
import 'fq_dialog_frame.dart';
import 'fq_message_dialog.dart';
import 'fq_secret_dialog.dart';
import 'fq_sheet.dart';
import 'fq_text_input_dialog.dart';

/// Dialogs and sheets with one look and plain results: a confirmation is `true`
/// or `false`, and never a cast. The texts come from the app, translated.
///
/// A dialog opens with a calm scale and fade: a mark in the color of its tone,
/// a bold title in the middle, and buttons one under the other at full width,
/// so that long words are never squeezed.
abstract final class FqDialogs {
  /// Asks before an action. `true` only when the user confirms; closing
  /// the dialog any other way is `false`.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    FqTone tone = FqTone.info,
    IconData? icon,
  }) async {
    final confirmed = await fqOpenDialog<bool>(
      context,
      builder: (dialogContext) => FqMessageDialog(
        title: title,
        tone: tone,
        icon: icon,
        message: message,
        actions: <Widget>[
          FqButton(
            label: confirmLabel,
            variant: tone == FqTone.danger
                ? FqButtonVariant.danger
                : FqButtonVariant.filled,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
          FqButton(
            label: cancelLabel,
            variant: FqButtonVariant.outlined,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  /// Tells something that needs no choice, such as an action that is not
  /// allowed: one button closes it. Without a [title] the [message] says all.
  static Future<void> notice(
    BuildContext context, {
    required String? title,
    required String message,
    required String closeLabel,
    FqTone tone = FqTone.warning,
    IconData? icon,
  }) => fqOpenDialog<void>(
    context,
    builder: (dialogContext) => FqMessageDialog(
      title: title,
      tone: tone,
      icon: icon,
      message: message,
      actions: <Widget>[
        FqButton(
          label: closeLabel,
          variant: FqButtonVariant.outlined,
          expand: true,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );

  /// Shows values to hand on, with one button that copies all of them as
  /// «label: value» lines. The button says so for two seconds.
  ///
  /// They are shown once, so a touch beside the dialog does not close it.
  /// [onCopy] does the copying and says whether it did, and [shield] may stand
  /// around what is shown, such as to keep it out of a screenshot.
  static Future<void> copyLines(
    BuildContext context, {
    required String title,
    required String message,
    required List<FqCopyLine> lines,
    required String copyLabel,
    required String copiedLabel,
    required String closeLabel,
    required Future<bool> Function(String text) onCopy,
    Widget Function(Widget child)? shield,
    FqTone tone = FqTone.success,
    IconData? icon,
  }) => fqOpenDialog<void>(
    context,
    closesOutside: false,
    builder: (dialogContext) => (shield ?? _bare)(
      FqCopyLinesDialog(
        title: title,
        message: message,
        lines: lines,
        copyLabel: copyLabel,
        copiedLabel: copiedLabel,
        closeLabel: closeLabel,
        onCopy: onCopy,
        tone: tone,
        icon: icon,
      ),
    ),
  );

  static Widget _bare(Widget child) => child;

  /// Tells something and offers a few ways on, each a button at full width, the
  /// first the main one, then [closeLabel]. Completes with the picked choice's
  /// value, or `null` when it is closed.
  static Future<T?> choose<T>(
    BuildContext context, {
    required String title,
    required String message,
    required List<FqChoice<T>> choices,
    required String closeLabel,
    FqTone tone = FqTone.warning,
    IconData? icon,
  }) => fqOpenDialog<T>(
    context,
    builder: (dialogContext) => FqMessageDialog(
      title: title,
      tone: tone,
      icon: icon,
      message: message,
      actions: <Widget>[
        for (final (index, choice) in choices.indexed)
          FqButton(
            label: choice.label,
            icon: choice.icon,
            variant: index == 0
                ? FqButtonVariant.filled
                : FqButtonVariant.tonal,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(choice.value),
          ),
        FqButton(
          label: closeLabel,
          variant: FqButtonVariant.outlined,
          expand: true,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );

  /// Asks for a secret, such as a PIN: digits, hidden, with [message] above.
  /// With [alternativeLabel] a second way is offered, such as a fingerprint.
  /// `null` when it is cancelled.
  static Future<FqSecretAnswer?> secret(
    BuildContext context, {
    required String title,
    required String message,
    required String fieldLabel,
    required String confirmLabel,
    required String cancelLabel,
    String? alternativeLabel,
    IconData? alternativeIcon,
  }) => fqOpenDialog<FqSecretAnswer>(
    context,
    builder: (_) => FqSecretDialog(
      title: title,
      message: message,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      alternativeLabel: alternativeLabel,
      alternativeIcon: alternativeIcon,
    ),
  );

  /// Asks for a text: one line, or up to [maxLines] for a longer one, with a
  /// counter when [maxLength] is given. Completes with what was typed, or
  /// `null` when it is cancelled. What [validate] says is wrong is said in the
  /// field, and the dialog stays with what was typed.
  static Future<String?> textInput(
    BuildContext context, {
    required String title,
    required String fieldLabel,
    required String confirmLabel,
    required String cancelLabel,
    String initialValue = '',
    String? message,
    FqNumberKind? number,
    String? requiredMessage,
    String? Function(String text)? validate,
    int? maxLength,
    int maxLines = 1,
  }) => fqOpenDialog<String>(
    context,
    builder: (_) => FqTextInputDialog(
      title: title,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      initialValue: initialValue,
      message: message,
      number: number,
      requiredMessage: requiredMessage,
      validate: validate,
      maxLength: maxLength,
      maxLines: maxLines,
    ),
  );

  /// One of [choices] in a sheet from the bottom: the current one is checked
  /// ([isSelected]), and a tap picks it and closes. Opened over another sheet,
  /// that one stays open under it. `null` when it is dismissed.
  static Future<T?> pick<T>(
    BuildContext context, {
    required String title,
    required List<FqChoice<T>> choices,
    bool Function(T value)? isSelected,
  }) => sheet<T>(
    context,
    title: title,
    child: FqChoiceList<T>(choices: choices, isSelected: isSelected),
  );

  /// One of [actions] in a sheet from the bottom, each with what it leads to:
  /// for choices that have consequences. A short question stays a dialog
  /// ([confirm], [choose]). `null` when it is closed.
  static Future<T?> actions<T>(
    BuildContext context, {
    required String title,
    required List<FqAction<T>> actions,
    String? message,
  }) => sheet<T>(
    context,
    title: title,
    child: FqActionList<T>(actions: actions, message: message),
  );

  /// A sheet from the bottom with a title and a close button over [child]; on a
  /// wide screen it stays narrow. A long one grows as it is dragged up.
  /// Completes with what the sheet pops.
  ///
  /// It ends above the phone's own buttons, or above the keyboard while that
  /// covers them.
  static Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required Widget child,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: FqColors.of(context).surface,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(FqRadii.xl)),
    ),
    builder: (_) => FqSheetFrame(title: title, child: child),
  );
}
