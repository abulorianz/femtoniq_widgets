import 'package:material_ui/material_ui.dart';

import 'fq_colors.dart';

/// What a message, a pill or a dialog says about its subject. Each tone has an ink
/// and a ground from the theme.
enum FqTone {
  /// Plain: it says nothing of its own.
  neutral,

  /// A note, in the app's color.
  info,

  /// Something went well.
  success,

  /// Something to look at before it goes wrong.
  warning,

  /// Something went wrong, or removes what is there.
  danger,
}

/// The ink and ground of [tone] in the current theme.
({Color ink, Color ground}) fqToneColors(BuildContext context, FqTone tone) {
  final colors = FqColors.of(context);
  return switch (tone) {
    FqTone.neutral => (ink: colors.muted, ground: colors.bg),
    FqTone.info => (ink: colors.primary, ground: colors.soft),
    FqTone.success => (ink: colors.successInk, ground: colors.successBg),
    FqTone.warning => (ink: colors.warningInk, ground: colors.warningBg),
    FqTone.danger => (ink: colors.dangerInk, ground: colors.dangerBg),
  };
}

/// The icon a [tone] shows when the caller gives none.
IconData fqToneIcon(FqTone tone) => switch (tone) {
  FqTone.neutral || FqTone.info => Icons.info_outline_rounded,
  FqTone.success => Icons.check_circle_outline_rounded,
  FqTone.warning => Icons.warning_amber_rounded,
  FqTone.danger => Icons.error_outline_rounded,
};

/// A color of a mark that stands for a kind of thing, such as an avatar. It is
/// taken from the theme, so it is read in both themes.
enum FqHue {
  /// The app's color.
  primary,

  /// The color of a success.
  success,

  /// The color of a note.
  info,

  /// The color of a warning.
  warning,

  /// The color of a danger.
  danger,

  /// Grey, for what is put away.
  neutral;

  /// The ink and ground of this hue in the current theme.
  ({Color ink, Color ground}) colorsOf(BuildContext context) {
    final colors = FqColors.of(context);
    return switch (this) {
      FqHue.primary => (ink: colors.primary, ground: colors.soft),
      FqHue.success => (ink: colors.successInk, ground: colors.successBg),
      FqHue.info => (ink: colors.infoInk, ground: colors.infoBg),
      FqHue.warning => (ink: colors.warningInk, ground: colors.warningBg),
      FqHue.danger => (ink: colors.dangerInk, ground: colors.dangerBg),
      FqHue.neutral => (ink: colors.muted, ground: colors.bg),
    };
  }
}
