import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:femtoniq_widgets/src/text/fq_calendar.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

final RegExp _otherDigits = RegExp('[\u0660-\u0669\u06F0-\u06F9]');

/// Opens the calendar on 15 January 2027 in [language].
Future<void> _open(
  WidgetTester tester,
  String language, {
  ValueChanged<DateTime?>? onChanged,
  double scale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme,
      locale: Locale(language),
      supportedLocales: <Locale>[Locale(language)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: FqDateField(
          label: 'day',
          value: DateTime(2027, 1, 15),
          format: (day) => '${day.year}',
          firstDate: DateTime(2026),
          lastDate: DateTime(2030),
          onChanged: onChanged ?? (_) {},
        ),
      ),
    ),
  );
  await tester.tap(find.byType(FqDateField));
  await tester.pumpAndSettle();
}

Finder _inDialog(Finder finder) =>
    find.descendant(of: find.byType(Dialog), matching: finder);

Iterable<String> _written(WidgetTester tester) => tester
    .renderObjectList<RenderParagraph>(_inDialog(find.byType(RichText)))
    .map((text) => text.text.toPlainText());

Future<String> _toTyping(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  return tester
      .widget<EditableText>(_inDialog(find.byType(EditableText)))
      .controller
      .text;
}

void main() {
  testWidgets('the Arabic calendar writes 0–9 in its head, its days, its years '
      'and its field', (tester) async {
    await _open(tester, 'ar');
    expect(_written(tester), contains('الجمعة، 15 يناير'));
    expect(_written(tester), contains('يناير 2027'));
    expect(_written(tester).where(_otherDigits.hasMatch), isEmpty);
    await tester.tap(find.text('يناير 2027'));
    await tester.pumpAndSettle();
    expect(_written(tester), contains('2028'));
    expect(_written(tester).where(_otherDigits.hasMatch), isEmpty);
    expect(await _toTyping(tester), '15/1/2027');
  });

  testWidgets('a screen reader hears the day in the same digits', (
    tester,
  ) async {
    await _open(tester, 'ar');
    expect(find.semantics.byLabel(RegExp('20.*يناير.*2027')), findsOne);
  });

  for (final (language, typed, day) in <(String, String, DateTime?)>[
    ('ar', '20/1/2027', DateTime(2027, 1, 20)),
    ('ar', '٢٠/١/٢٠٢٧', DateTime(2027, 1, 20)),
    ('ar', '20-1-2027', DateTime(2027, 1, 20)),
    // No such day, a month past the twelfth, and a year left out.
    ('ar', '30/2/2027', null),
    ('ar', '1/20/2027', null),
    ('ar', '20/1', null),
    ('ar', '20/1/2031', null),
    ('en', '1/20/2027', DateTime(2027, 1, 20)),
    ('tr', '20.01.2027', DateTime(2027, 1, 20)),
    ('fa', '۲۰۲۷/۱/۲۰', DateTime(2027, 1, 20)),
    ('fa', '2027/1/20', DateTime(2027, 1, 20)),
  ]) {
    testWidgets('$typed typed in $language is ${day ?? 'refused'}', (
      tester,
    ) async {
      DateTime? picked;
      await _open(tester, language, onChanged: (day) => picked = day);
      await _toTyping(tester);
      await tester.enterText(_inDialog(find.byType(EditableText)), typed);
      await tester.pump();
      await tester.tap(_inDialog(find.byType(TextButton)).last);
      await tester.pumpAndSettle();
      expect(picked, day);
      expect(find.byType(Dialog), day == null ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('every language reads the dates that it writes', (tester) async {
    const calendar = FqCalendar();
    final day = DateTime(2027, 1, 20);
    final refused = <String>[];
    for (final language in kMaterialSupportedLanguages) {
      final localizations = await GlobalMaterialLocalizations.delegate.load(
        Locale(language),
      );
      final text = calendar.formatCompactDate(day, localizations);
      if (calendar.parseCompactDate(text, localizations) != day) {
        refused.add(language);
      }
    }
    expect(refused, isEmpty);
  });

  for (final (language, hint) in <(String, String)>[
    ('ar', 'dd/mm/yyyy'),
    ('ca', 'dd/mm/aaaa'),
    ('en', 'mm/dd/yyyy'),
    ('fr', 'jj/mm/aaaa'),
    ('ja', 'yyyy/mm/dd'),
  ]) {
    testWidgets('an empty field in $language asks for $hint', (tester) async {
      await _open(tester, language);
      await _toTyping(tester);
      await tester.enterText(_inDialog(find.byType(EditableText)), '');
      await tester.pumpAndSettle();
      expect(_inDialog(find.text(hint)), findsOneWidget);
    });
  }

  // The number keys of many phones have no slash, dot or dash.
  for (final (language, keys, shown) in <(String, String, String)>[
    ('ar', '20012027', '20/01/2027'),
    ('ar', '٢٠٠١٢٠٢٧', '20/01/2027'),
    // No day starts with 4 and no month with 2, so the next key starts anew.
    ('ar', '422027', '4/2/2027'),
    ('ar', '20/1/2027', '20/1/2027'),
    ('ar', '200120279', '20/01/2027'),
    ('en', '01202027', '01/20/2027'),
    ('tr', '20012027', '20.01.2027'),
    ('ko', '20270120', '2027. 01. 20'),
    ('fa', '۲۰۲۷۰۱۲۰', '۲۰۲۷/۰۱/۲۰'),
  ]) {
    testWidgets('the keys $keys write $shown in $language', (tester) async {
      DateTime? picked;
      await _open(tester, language, onChanged: (day) => picked = day);
      await _toTyping(tester);
      final field = _inDialog(find.byType(EditableText));
      String text() => tester.widget<EditableText>(field).controller.text;
      await tester.enterText(field, '');
      for (final key in keys.split('')) {
        await tester.enterText(field, text() + key);
      }
      expect(text(), shown);
      // Each press of the delete key takes one character, and none returns.
      await tester.enterText(field, text().substring(0, shown.length - 1));
      expect(text(), shown.substring(0, shown.length - 1));
      await tester.enterText(field, shown);
      await tester.tap(_inDialog(find.byType(TextButton)).last);
      await tester.pumpAndSettle();
      expect(picked, isNotNull);
    });
  }

  for (final scale in <double>[0.8, 1, 2]) {
    testWidgets('at a text size of $scale a refused date stays whole in its '
        'field', (tester) async {
      await _open(tester, 'ar', scale: scale);
      await _toTyping(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      final field = _inDialog(find.byType(EditableText));
      await tester.enterText(field, '30/2/2027');
      await tester.tap(_inDialog(find.byType(TextButton)).last);
      await tester.pumpAndSettle();
      final label = tester.getRect(_inDialog(find.text('إدخال التاريخ')));
      expect(tester.getRect(field).top, greaterThanOrEqualTo(label.bottom));
    });
  }

  for (final scale in <double>[0.8, 1, 2]) {
    testWidgets('on a phone on its side the day of the head is whole, at a '
        'text size of $scale', (tester) async {
      await _open(tester, 'ar', scale: scale, size: const Size(806, 411));
      await _toTyping(tester);
      final head = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: _inDialog(find.text('الجمعة، 15 يناير')),
          matching: find.byType(RichText),
        ),
      );
      expect(
        head.size.height,
        greaterThanOrEqualTo(head.getMinIntrinsicHeight(head.size.width)),
      );
    });
  }

  for (final (typed, message) in <(String, String)>[
    // A year short of a digit is not a year of long ago.
    ('28/2/025', 'التنسيق غير صالح.\ndd/mm/yyyy'),
    ('30/2/2027', 'التنسيق غير صالح.\ndd/mm/yyyy'),
    ('28/2/2025', 'التاريخ خارج النطاق.\n1/1/2026 – 1/1/2030'),
  ]) {
    for (final size in const <Size>[Size(390, 844), Size(806, 411)]) {
      for (final scale in <double>[0.8, 1, 1.3]) {
        testWidgets('$typed is told what is taken, at ${size.width} and a text '
            'size of $scale', (tester) async {
          await _open(tester, 'ar', scale: scale, size: size);
          await _toTyping(tester);
          final field = _inDialog(find.byType(EditableText));
          await tester.enterText(field, typed);
          await tester.tap(_inDialog(find.byType(TextButton)).last);
          await tester.pumpAndSettle();
          final told = _inDialog(find.text(message));
          expect(told, findsOneWidget);
          final label = _inDialog(find.text('إدخال التاريخ'));
          expect(
            tester.getRect(field).top,
            greaterThanOrEqualTo(tester.getRect(label).bottom),
          );
          if (size.height > size.width) {
            expect(
              tester.getRect(label).top,
              greaterThanOrEqualTo(
                tester.getRect(_inDialog(find.byType(Divider))).bottom,
              ),
            );
          }
          expect(
            tester.getRect(told).top,
            greaterThanOrEqualTo(tester.getRect(field).bottom),
          );
          expect(
            tester.getRect(told).bottom,
            lessThanOrEqualTo(
              tester.getRect(_inDialog(find.byType(TextButton)).last).top,
            ),
          );
        });
      }
    }
  }

  testWidgets('a small text leaves the days large enough to press', (
    tester,
  ) async {
    await _open(tester, 'ar', scale: 0.8);
    final gap =
        tester.getCenter(find.text('20')).dy -
        tester.getCenter(find.text('13')).dy;
    expect(gap, 48);
  });

  testWidgets('a calendar whose days are in Persian digits is so as a whole', (
    tester,
  ) async {
    await _open(tester, 'fa');
    expect(_written(tester).where(RegExp('[0-9]').hasMatch), isEmpty);
  });
}
