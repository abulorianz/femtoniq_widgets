import 'package:material_ui/material_ui.dart';

import 'fq_colors.dart';
import 'fq_tokens.dart';
import 'fq_typography.dart';

/// Builds the app's theme from its own colors and font.
abstract final class FqTheme {
  /// The theme of [colors] in [brightness].
  ///
  /// [fontFamily] and [fontFamilyFallback] are the app's, which also bundles the
  /// font's files. A font that another package bundles is named
  /// `packages/<package>/<family>`. [extensions] are the app's own, beside
  /// [colors].
  static ThemeData from({
    required Brightness brightness,
    required FqColors colors,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    Iterable<ThemeExtension<dynamic>> extensions =
        const <ThemeExtension<dynamic>>[],
  }) {
    final c = colors;

    // A bar, a button and the date picker take their style whole and inherit
    // nothing, so the font is written into it.
    // Without one from the app, it is the one that Flutter gives every other
    // text on this platform.
    final usual = ThemeData(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
    ).textTheme.bodyMedium;
    TextStyle withFont(TextStyle style) => style.copyWith(
      fontFamily: usual?.fontFamily,
      fontFamilyFallback: usual?.fontFamilyFallback,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.accent,
        onSecondary: c.surface,
        tertiary: c.infoInk,
        onTertiary: c.infoBg,
        error: c.dangerInk,
        onError: c.dangerBg,
        surface: c.surface,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        outline: c.line,
        outlineVariant: c.line,
      ),
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      dividerColor: c.line,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: FqTypography.textTheme(ink: c.ink, muted: c.muted),
      extensions: extensions.followedBy(<ThemeExtension<dynamic>>[c]),
      // What is wrong with a field, and what helps with it, is said whole;
      // Flutter cuts both after one line.
      inputDecorationTheme: const InputDecorationThemeData(
        errorMaxLines: 8,
        helperMaxLines: 8,
        floatingLabelStyle: TextStyle(fontSize: FqTypography.floatingLabelSize),
      ),
      // Flutter's own month is paler than what can be read, and its first line
      // closer than Arabic needs.
      datePickerTheme: DatePickerThemeData(
        subHeaderForegroundColor: c.ink,
        headerHeadlineStyle: withFont(FqTypography.title),
        headerHelpStyle: withFont(FqTypography.label),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: withFont(FqTypography.title).copyWith(color: c.ink),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FqRadii.lgAll,
          side: BorderSide(color: c.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.buttonFill,
          foregroundColor: c.buttonInk,
          minimumSize: const Size(FqSizes.buttonPrimary, FqSizes.buttonPrimary),
          shape: const RoundedRectangleBorder(borderRadius: FqRadii.pillAll),
          textStyle: withFont(FqTypography.label).copyWith(fontSize: 16),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: FqSpacing.s2,
        minTileHeight: FqSizes.touchMin,
        contentPadding: const EdgeInsets.symmetric(horizontal: FqSpacing.s4),
        selectedColor: c.primary,
        iconColor: c.muted,
        textColor: c.ink,
      ),
    );
  }
}
