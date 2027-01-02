import 'dart:io';

import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:femtoniq_widgets_example/main.dart';
import 'package:femtoniq_widgets_example/src/home.dart';
import 'package:femtoniq_widgets_example/src/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<Size> _sizes = <Size>[
  Size(360, 740),
  Size(820, 1180),
  Size(1440, 900),
];

/// Parts of other widgets, which are shown with them.
const Set<String> _parts = <String>{
  'FqAdaptiveColumns',
  'FqAppBar',
  'FqErrorAnchor',
  'FqFieldLabel',
  'FqSelectorDot',
  'FqSizes',
  'FqTypography',
};

Future<void> _open(
  WidgetTester tester,
  Settings settings,
  Size size, [
  int place = 0,
]) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ExampleApp(key: UniqueKey(), initial: settings, initialPlace: place),
  );
  // The light over the loading page never rests.
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  // Phones let their text be set smaller too, and what Flutter sizes by the
  // text then shrinks around what does not.
  for (final scale in <double>[0.8, 1.3]) {
    testWidgets('every page with the text of the phone at $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final isArabic in <bool>[true, false]) {
        for (var place = 0; place < Home.places; place++) {
          await _open(
            tester,
            Settings(isArabic: isArabic),
            _sizes.first,
            place,
          );
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(ListView).last,
              const Offset(0, -500),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
          }
          expect(tester.takeException(), isNull, reason: 'page $place');
        }
      }
    });
  }

  for (final size in _sizes) {
    for (final isArabic in <bool>[true, false]) {
      testWidgets('every page at ${size.width}, '
          '${isArabic ? 'Arabic' : 'English'}', (tester) async {
        for (var place = 0; place < Home.places; place++) {
          for (final isDark in <bool>[false, true]) {
            for (final isLarge in <bool>[false, true]) {
              await _open(
                tester,
                Settings(isArabic: isArabic, isDark: isDark, isLarge: isLarge),
                size,
                place,
              );
              final list = find.byType(Scrollable).hitTestable();
              for (var i = 0; i < 12; i++) {
                await tester.drag(
                  find.byType(ListView).last,
                  const Offset(0, -500),
                  warnIfMissed: false,
                );
                await tester.pump(const Duration(milliseconds: 300));
              }
              expect(list, findsWidgets);
              expect(
                tester.takeException(),
                isNull,
                reason: 'place $place, dark $isDark, large $isLarge',
              );
            }
          }
        }
      });
    }
  }

  testWidgets('the menu changes the language, the theme and the text size', (
    tester,
  ) async {
    await _open(tester, const Settings(), _sizes.first);
    expect(find.text('الأزرار'), findsWidgets);
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Buttons'), findsWidgets);
    await tester.tap(find.byTooltip('Light or dark'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(FqPageHeader))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('a phone opens the other places from the last one of its bar', (
    tester,
  ) async {
    await _open(tester, const Settings(isArabic: false), _sizes.first);
    await tester.tap(find.byIcon(Icons.more_horiz).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cards').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(FqStatCard), findsWidgets);
  });

  testWidgets('every dialog opens, and says what it was answered', (
    tester,
  ) async {
    await _open(
      tester,
      const Settings(isArabic: false),
      const Size(900, 2400),
      2,
    );
    for (final (button, answer, said) in <(String, String, String)>[
      ('Delete an order', 'Delete', 'The answer: true'),
      ('A question with a few ways on', 'Pay in cash', 'The answer: cash'),
      ('Ask for a passcode', 'Fingerprint', 'The answer: alternative'),
      ('Pick from a list', 'Blue', 'The answer: 2'),
      ('Actions with what they lead to', 'Nothing', 'The answer: none'),
    ]) {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      await tester.tap(find.text(answer).last);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(said), findsOneWidget, reason: button);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }
  });

  test('every widget of the package is shown', () {
    final shown = <String>[
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File) file.readAsStringSync(),
    ].join();
    final exported = RegExp(r"export 'src/([^']+)'(?: show (\w+))?;");
    final missing = <String>[];
    for (final line in exported.allMatches(
      File('../lib/femtoniq_widgets.dart').readAsStringSync(),
    )) {
      // A file that shows one name keeps the others for the package.
      if (line[2] != null) continue;
      final source = File('../lib/src/${line[1]}').readAsStringSync();
      for (final name in RegExp(
        r'^(?:abstract final )?class (Fq\w+)[^{]*(?:Widget|\{\s*$)',
        multiLine: true,
      ).allMatches(source)) {
        if (!RegExp('\\b${name[1]}\\b').hasMatch(shown)) {
          missing.add(name[1]!);
        }
      }
    }
    expect(missing.toSet().difference(_parts), isEmpty);
  });
}
