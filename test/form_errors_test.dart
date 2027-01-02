import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('shows commas and reports the bare amount', (tester) async {
    final changed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: FqTextField(
            label: 'المبلغ',
            number: FqNumberKind.money,
            initialValue: '45000',
            onChanged: changed.add,
          ),
        ),
      ),
    );
    final field = find.byType(EditableText);
    expect(tester.widget<EditableText>(field).controller.text, '45,000');
    await tester.enterText(field, '١٢٥٠٠٠٠');
    await tester.pump();
    expect(tester.widget<EditableText>(field).controller.text, '1,250,000');
    expect(changed.last, '1250000');
  });

  testWidgets('a number field never takes letters from a keyboard', (
    tester,
  ) async {
    final changed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Column(
            children: <Widget>[
              FqTextField(
                label: 'a',
                number: FqNumberKind.decimal,
                onChanged: changed.add,
              ),
              FqField(
                label: 'b',
                kind: FqFieldKind.whole,
                onChanged: changed.add,
              ),
            ],
          ),
        ),
      ),
    );

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'خخخ');
    await tester.enterText(fields.at(1), '٦a');
    await tester.pump();

    expect(tester.widget<EditableText>(fields.at(0)).controller.text, '');
    expect(tester.widget<EditableText>(fields.at(1)).controller.text, '6');
    expect(changed.last, '6');
  });

  testWidgets('every text field shows typed digits as 0-9', (tester) async {
    final changed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Column(
            children: <Widget>[
              FqTextField(label: 'a', onChanged: changed.add),
              FqField(label: 'b', onChanged: changed.add),
              FqField(
                label: 'c',
                kind: FqFieldKind.phone,
                onChanged: changed.add,
              ),
            ],
          ),
        ),
      ),
    );

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'بيت ١٢');
    await tester.enterText(fields.at(1), '٣٤');
    await tester.enterText(fields.at(2), '+٩٦٤ ٧٥٠');
    await tester.pump();

    expect(changed, <String>['بيت 12', '34', '+964 750']);
    expect(find.text('+964 750'), findsOneWidget);
  });

  testWidgets('revealFirst scrolls to the first error and focuses it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              pageContext = context;
              return SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    for (var i = 0; i < 30; i++)
                      FqTextField(
                        label: 'field $i',
                        // Two errors: the first one in the form wins.
                        errorText: i == 20 || i == 25 ? 'wrong' : null,
                        onChanged: (_) {},
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    final first = find.byType(EditableText).at(20);
    expect(tester.getTopLeft(first).dy, greaterThan(800));

    FqFormErrors.revealFirst(pageContext);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(first).dy, inInclusiveRange(0, 800));
    expect(tester.widget<EditableText>(first).focusNode.hasFocus, isTrue);
  });

  testWidgets('revealFirst does nothing without an error', (tester) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              pageContext = context;
              return FqTextField(label: 'a', onChanged: (_) {});
            },
          ),
        ),
      ),
    );

    FqFormErrors.revealFirst(pageContext);
    await tester.pumpAndSettle();

    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isFalse,
    );
  });
}
