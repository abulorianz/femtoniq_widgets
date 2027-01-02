import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const String _font = 'App Font';
const List<String> _fallback = <String>['App Font Latin'];

ThemeData _theme(Brightness brightness, {bool hasFont = true}) => FqTheme.from(
  brightness: brightness,
  colors: brightness == Brightness.light ? lightColors : darkColors,
  fontFamily: hasFont ? _font : null,
  fontFamilyFallback: hasFont ? _fallback : null,
);

final class _AppOwn extends ThemeExtension<_AppOwn> {
  const _AppOwn();

  @override
  _AppOwn copyWith() => this;

  @override
  _AppOwn lerp(_AppOwn? other, double t) => this;
}

void main() {
  for (final brightness in Brightness.values) {
    final c = brightness == Brightness.light ? lightColors : darkColors;
    final theme = _theme(brightness);

    group(brightness.name, () {
      test('carries the brightness and the colors', () {
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.brightness, brightness);
        expect(theme.useMaterial3, isTrue);
        expect(theme.extension<FqColors>(), same(c));
        expect(theme.scaffoldBackgroundColor, c.bg);
        expect(theme.colorScheme.primary, c.primary);
        expect(theme.colorScheme.error, c.dangerInk);
        expect(theme.colorScheme.tertiary, c.infoInk);
        expect(theme.colorScheme.outline, c.line);
      });

      testWidgets("the app's font reaches every text", (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              appBar: AppBar(title: const Text('bar')),
              body: Column(
                children: <Widget>[
                  const Text('plain'),
                  const Text('styled', style: FqTypography.caption),
                  FilledButton(onPressed: () {}, child: const Text('button')),
                  const ListTile(title: Text('row')),
                  const TextField(decoration: InputDecoration(labelText: 'f')),
                  SizedBox(
                    height: 300,
                    child: DatePickerDialog(
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2028),
                      initialDate: DateTime(2027),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        // The dialog is drawn too small on purpose; only its texts are read.
        tester.takeException();
        final texts = tester
            .renderObjectList<RenderParagraph>(find.byType(RichText))
            .map((paragraph) => paragraph.text)
            .where((span) => span.style?.fontFamily != 'MaterialIcons')
            .toList();
        expect(texts.length, greaterThan(8));
        for (final span in texts) {
          final reason = span.toPlainText();
          expect(span.style!.fontFamily, _font, reason: reason);
          expect(span.style!.fontFamilyFallback, _fallback, reason: reason);
        }
      });

      test('a theme without a font has the one that Flutter gives', () {
        final plain = _theme(brightness, hasFont: false);
        final usual = ThemeData(brightness: brightness)
            .textTheme
            .bodyMedium!
            .fontFamily;
        expect(plain.appBarTheme.titleTextStyle!.fontFamily, usual);
        expect(plain.textTheme.bodyMedium!.fontFamily, usual);
      });

      testWidgets('a floating label is drawn at the caption size', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: TextFormField(
                initialValue: 'x',
                decoration: const InputDecoration(labelText: 'label'),
              ),
            ),
          ),
        );
        final text = tester.renderObject<RenderParagraph>(find.text('label'));
        expect(
          text.text.style!.fontSize! * text.getTransformTo(null).entry(1, 1),
          closeTo(FqTypography.caption.fontSize!, 0.01),
        );
      });

      test('the main button keeps its size', () {
        final size = theme.filledButtonTheme.style!.minimumSize!.resolve(
          <WidgetState>{},
        );
        expect(size!.height, FqSizes.buttonPrimary);
        expect(size.height, greaterThanOrEqualTo(FqSizes.touchMin));
      });
    });
  }

  test("the app's own extensions are kept beside the colors", () {
    final theme = FqTheme.from(
      brightness: Brightness.light,
      colors: lightColors,
      extensions: const <ThemeExtension<dynamic>>[_AppOwn()],
    );
    expect(theme.extension<_AppOwn>(), isNotNull);
    expect(theme.extension<FqColors>(), same(lightColors));
  });

  group('FqColors', () {
    List<Color> all(FqColors c) => <Color>[
      c.bg,
      c.surface,
      c.line,
      c.ink,
      c.muted,
      c.primary,
      c.onPrimary,
      c.accent,
      c.soft,
      c.hero,
      c.heroInk,
      c.successInk,
      c.successBg,
      c.dangerInk,
      c.dangerBg,
      c.warningInk,
      c.warningBg,
      c.infoInk,
      c.infoBg,
      c.shadow,
      c.barStart,
      c.barEnd,
      c.barInk,
      c.barMuted,
      c.barEdge,
      c.buttonFill,
      c.buttonInk,
    ];

    test('lerp ends on each side, token by token', () {
      expect(all(lightColors.lerp(darkColors, 0)), all(lightColors));
      expect(all(lightColors.lerp(darkColors, 1)), all(darkColors));
      expect(lightColors.lerp(null, 0.5), same(lightColors));
    });

    test('copyWith changes what it is given and nothing else', () {
      expect(all(lightColors.copyWith()), all(lightColors));
      final copy = darkColors.copyWith(
        bg: lightColors.bg,
        surface: lightColors.surface,
        line: lightColors.line,
        ink: lightColors.ink,
        muted: lightColors.muted,
        primary: lightColors.primary,
        onPrimary: lightColors.onPrimary,
        accent: lightColors.accent,
        soft: lightColors.soft,
        hero: lightColors.hero,
        heroInk: lightColors.heroInk,
        successInk: lightColors.successInk,
        successBg: lightColors.successBg,
        dangerInk: lightColors.dangerInk,
        dangerBg: lightColors.dangerBg,
        warningInk: lightColors.warningInk,
        warningBg: lightColors.warningBg,
        infoInk: lightColors.infoInk,
        infoBg: lightColors.infoBg,
        shadow: lightColors.shadow,
        barStart: lightColors.barStart,
        barEnd: lightColors.barEnd,
        barInk: lightColors.barInk,
        barMuted: lightColors.barMuted,
        barEdge: lightColors.barEdge,
        buttonFill: lightColors.buttonFill,
        buttonInk: lightColors.buttonInk,
      );
      expect(all(copy), all(lightColors));
    });

    testWidgets('of() says what is missing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ColoredBox(color: FqColors.of(context).bg),
          ),
        ),
      );
      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('FqColors'),
        ),
      );
    });
  });
}
