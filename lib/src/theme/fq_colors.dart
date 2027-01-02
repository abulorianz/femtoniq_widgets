import 'package:material_ui/material_ui.dart';

/// Every color the widgets read, given by the app for each of its themes.
///
/// The package ships no colors. Put one in `ThemeData.extensions`, or hand it to
/// `FqTheme.from`, which does so.
@immutable
final class FqColors extends ThemeExtension<FqColors> {
  /// The colors of one theme.
  const FqColors({
    required this.bg,
    required this.surface,
    required this.line,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.soft,
    required this.hero,
    required this.heroInk,
    required this.successInk,
    required this.successBg,
    required this.dangerInk,
    required this.dangerBg,
    required this.warningInk,
    required this.warningBg,
    required this.infoInk,
    required this.infoBg,
    required this.shadow,
    required this.barStart,
    required this.barEnd,
    required this.barInk,
    required this.barMuted,
    required this.barEdge,
    required this.buttonFill,
    required this.buttonInk,
  });

  /// The ground of a page.
  final Color bg;

  /// The ground of a card, a menu and a dialog.
  final Color surface;

  /// Borders and dividers.
  final Color line;

  /// The main text.
  final Color ink;

  /// Secondary text and quiet icons.
  final Color muted;

  /// The app's color, also read as text on [surface].
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  /// A second color, for what should be noticed beside [primary].
  final Color accent;

  /// A light ground of [primary], under what is picked.
  final Color soft;

  /// The ground of the largest card.
  final Color hero;

  /// Text on [hero].
  final Color heroInk;

  /// Text and icons of a success.
  final Color successInk;

  /// The ground of a success.
  final Color successBg;

  /// Text and icons of an error or a danger.
  final Color dangerInk;

  /// The ground of an error or a danger.
  final Color dangerBg;

  /// Text and icons of a warning.
  final Color warningInk;

  /// The ground of a warning.
  final Color warningBg;

  /// Text and icons of a note.
  final Color infoInk;

  /// The ground of a note.
  final Color infoBg;

  /// Cast shadows. Dark in both themes, so that a light [ink] never glows around a
  /// bar or a menu.
  final Color shadow;

  /// The app bar's ground where the line starts.
  final Color barStart;

  /// The app bar's ground where the line ends.
  final Color barEnd;

  /// The app bar's title and icons.
  final Color barInk;

  /// The app bar's second line.
  final Color barMuted;

  /// The line under the app bar. Transparent for none.
  final Color barEdge;

  /// The ground of a filled button, apart from [primary].
  final Color buttonFill;

  /// Text and icons on [buttonFill].
  final Color buttonInk;

  /// The colors of the theme in use.
  static FqColors of(BuildContext context) {
    final colors = Theme.of(context).extension<FqColors>();
    assert(colors != null, 'The theme has no FqColors in its extensions.');
    return colors!;
  }

  @override
  FqColors copyWith({
    Color? bg,
    Color? surface,
    Color? line,
    Color? ink,
    Color? muted,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? soft,
    Color? hero,
    Color? heroInk,
    Color? successInk,
    Color? successBg,
    Color? dangerInk,
    Color? dangerBg,
    Color? warningInk,
    Color? warningBg,
    Color? infoInk,
    Color? infoBg,
    Color? shadow,
    Color? barStart,
    Color? barEnd,
    Color? barInk,
    Color? barMuted,
    Color? barEdge,
    Color? buttonFill,
    Color? buttonInk,
  }) {
    return FqColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      line: line ?? this.line,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      soft: soft ?? this.soft,
      hero: hero ?? this.hero,
      heroInk: heroInk ?? this.heroInk,
      successInk: successInk ?? this.successInk,
      successBg: successBg ?? this.successBg,
      dangerInk: dangerInk ?? this.dangerInk,
      dangerBg: dangerBg ?? this.dangerBg,
      warningInk: warningInk ?? this.warningInk,
      warningBg: warningBg ?? this.warningBg,
      infoInk: infoInk ?? this.infoInk,
      infoBg: infoBg ?? this.infoBg,
      shadow: shadow ?? this.shadow,
      barStart: barStart ?? this.barStart,
      barEnd: barEnd ?? this.barEnd,
      barInk: barInk ?? this.barInk,
      barMuted: barMuted ?? this.barMuted,
      barEdge: barEdge ?? this.barEdge,
      buttonFill: buttonFill ?? this.buttonFill,
      buttonInk: buttonInk ?? this.buttonInk,
    );
  }

  @override
  FqColors lerp(FqColors? other, double t) {
    if (other == null) {
      return this;
    }
    return FqColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      line: Color.lerp(line, other.line, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroInk: Color.lerp(heroInk, other.heroInk, t)!,
      successInk: Color.lerp(successInk, other.successInk, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      dangerInk: Color.lerp(dangerInk, other.dangerInk, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      warningInk: Color.lerp(warningInk, other.warningInk, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      infoInk: Color.lerp(infoInk, other.infoInk, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      barStart: Color.lerp(barStart, other.barStart, t)!,
      barEnd: Color.lerp(barEnd, other.barEnd, t)!,
      barInk: Color.lerp(barInk, other.barInk, t)!,
      barMuted: Color.lerp(barMuted, other.barMuted, t)!,
      barEdge: Color.lerp(barEdge, other.barEdge, t)!,
      buttonFill: Color.lerp(buttonFill, other.buttonFill, t)!,
      buttonInk: Color.lerp(buttonInk, other.buttonInk, t)!,
    );
  }
}
