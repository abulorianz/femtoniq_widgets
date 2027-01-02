import 'package:femtoniq_widgets/femtoniq_widgets.dart';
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
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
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

  testWidgets('a calendar whose days are in Persian digits is so as a whole', (
    tester,
  ) async {
    await _open(tester, 'fa');
    expect(_written(tester).where(RegExp('[0-9]').hasMatch), isEmpty);
  });
}
