import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  group('the end of a row', () {
    const content = SizedBox(key: ValueKey<String>('content'), height: 40);
    Widget row(double end) => Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: FqEndRow(
            start: const SizedBox(
              key: ValueKey<String>('start'),
              width: 40,
              height: 40,
            ),
            content: content,
            end: SizedBox(
              key: const ValueKey<String>('end'),
              width: end,
              height: 20,
            ),
            gap: 10,
            runGap: 8,
          ),
        ),
      ),
    );
    Rect at(WidgetTester tester, String key) =>
        tester.getRect(find.byKey(ValueKey<String>(key)));

    testWidgets('stays beside it while it has room', (tester) async {
      await pumpIn(tester, row(100), direction: TextDirection.ltr);
      expect(at(tester, 'start'), const Rect.fromLTWH(0, 0, 40, 40));
      expect(at(tester, 'content'), const Rect.fromLTWH(50, 0, 140, 40));
      expect(at(tester, 'end'), const Rect.fromLTWH(200, 10, 100, 20));
    });

    testWidgets('goes under it when it has none', (tester) async {
      await pumpIn(tester, row(200), direction: TextDirection.ltr);
      expect(at(tester, 'content'), const Rect.fromLTWH(50, 0, 250, 40));
      expect(at(tester, 'end'), const Rect.fromLTWH(100, 48, 200, 20));
    });

    testWidgets('is at the left where one reads from the right', (
      tester,
    ) async {
      await pumpIn(tester, row(100));
      expect(at(tester, 'end').left, 0);
      expect(at(tester, 'start').right, 300);
    });
  });

  group('lines about as long as each other', () {
    for (final direction in TextDirection.values) {
      testWidgets('no word is alone at the end, ${direction.name}', (
        tester,
      ) async {
        // In the tests' letters, each as wide as it is high.
        const words = 'aaaa aaaa aaaa aaaa a';
        Future<List<double>> lines(Widget text) async {
          await pumpIn(
            tester,
            Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: 290, child: text),
              ),
            ),
            direction: direction,
          );
          final paragraph = tester.renderObject<RenderParagraph>(
            find.byType(RichText),
          );
          return <double>[
            for (final box in paragraph.getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: words.length),
            ))
              box.right - box.left,
          ];
        }

        const style = TextStyle(fontSize: 14);
        final plain = await lines(const Text(words, style: style));
        final balanced = await lines(const FqBalancedText(words, style: style));
        expect(plain.last, lessThan(plain.first / 3));
        expect(balanced, hasLength(plain.length));
        expect(balanced.last, greaterThan(balanced.first / 2));
        // It begins where the line does.
        final edge = tester.getRect(find.byType(RichText));
        expect(
          direction == TextDirection.ltr ? edge.left : 290 - edge.right,
          0,
        );
      });
    }
  });

  test('no text of the scale is under 12, nor its lines too close', () {
    final theme = FqTypography.textTheme(ink: Colors.black, muted: Colors.grey);
    for (final (style, least) in <(TextStyle?, double)>[
      (theme.displayLarge, 1.3),
      (theme.displayMedium, 1.3),
      (theme.headlineSmall, 1.3),
      (theme.titleLarge, 1.3),
      (theme.titleMedium, 1.3),
      (theme.titleSmall, 1.5),
      (theme.bodyMedium, 1.5),
      (theme.bodySmall, 1.5),
      (theme.labelLarge, 1.5),
      (theme.labelSmall, 1.5),
    ]) {
      expect(style!.fontSize, greaterThanOrEqualTo(12));
      expect(style.height, greaterThanOrEqualTo(least));
    }
  });
}
