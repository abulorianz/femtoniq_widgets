import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child, {ThemeData? theme, bool reduceMotion = false}) =>
    MaterialApp(
      theme: theme ?? lightTheme,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

void main() {
  testWidgets('a button runs its action, but not while busy', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(FqButton(label: 'حفظ', onPressed: () => taps++)),
    );
    await tester.tap(find.text('حفظ'));
    expect(taps, 1);

    await tester.pumpWidget(
      _host(FqButton(label: 'حفظ', busy: true, onPressed: () => taps++)),
    );
    await tester.tap(find.text('حفظ'), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('a button without a ground stays without one while it is '
      'off', (tester) async {
    for (final theme in <ThemeData>[lightTheme, darkTheme]) {
      for (final (variant, isSeen) in const <(FqButtonVariant, bool)>[
        (FqButtonVariant.text, false),
        (FqButtonVariant.filled, true),
      ]) {
        await tester.pumpWidget(
          _host(
            FqButton(label: 'خروج', variant: variant, onPressed: null),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final ground = tester.widget<Material>(
          find.descendant(
            of: find.byType(FilledButton),
            matching: find.byType(Material),
          ),
        );
        expect(ground.color!.a > 0, isSeen, reason: variant.name);
      }
    }
  });

  testWidgets('a long label at twice the text size loses no word', (
    tester,
  ) async {
    const label = 'حفظ النسخة الاحتياطية في هذا الجهاز';
    for (final expand in <bool>[true, false]) {
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: SizedBox(
              width: 280,
              child: FqButton(
                label: label,
                icon: Icons.save_outlined,
                expand: expand,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(text.didExceedMaxLines, isFalse);
      // The last word is laid out inside the button, not cut.
      final last = text.getBoxesForSelection(
        const TextSelection(
          baseOffset: label.length - 6,
          extentOffset: label.length,
        ),
      );
      expect(last, isNotEmpty);
      expect(last.last.bottom, lessThanOrEqualTo(text.size.height));
      expect(last.last.top, greaterThan(0), reason: 'on a line of its own');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a short label keeps the button one line high', (tester) async {
    await tester.pumpWidget(_host(FqButton(label: 'حفظ', onPressed: () {})));
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      inInclusiveRange(FqSizes.touchMin, FqSizes.touchMin + 4),
    );
  });

  group('two answers to one question', () {
    FqButton answer(String label) =>
        FqButton(label: label, expand: true, onPressed: () {});

    for (final (width, scale, first, isBeside)
        in <(double, double, String, bool)>[
          (600, 1, 'نعم', true),
          (320, 2, 'نعم، احفظ التغيير', false),
        ]) {
      testWidgets('${isBeside ? 'beside each other' : 'one above the other'} '
          'at $width, text x$scale', (tester) async {
        await pumpIn(
          tester,
          FqButtonPair(first: answer(first), second: answer('لا')),
          size: Size(width, 800),
          scale: scale,
        );
        final a = tester.getRect(find.byType(FilledButton).first);
        final b = tester.getRect(find.byType(FilledButton).last);
        if (isBeside) {
          expect(a.top, b.top);
          expect(a.left, greaterThan(b.right));
          expect(a.width, b.width);
        } else {
          expect(a.bottom, lessThan(b.top));
          expect(a.width, width);
        }
      });
    }
  });
}
