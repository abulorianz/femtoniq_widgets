import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// One box for each digit, and one field underneath.
void main() {
  Future<List<String>> pump(
    WidgetTester tester, {
    String? errorText,
    bool enabled = true,
  }) async {
    final typed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: FqCodeField(
              label: 'code',
              length: 6,
              errorText: errorText,
              enabled: enabled,
              onChanged: typed.add,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return typed;
  }

  testWidgets('digits only, in Latin, and no more than its length', (
    tester,
  ) async {
    final typed = await pump(tester);
    await tester.enterText(find.byType(TextField), '٤٨-10 629');
    await tester.pump();
    expect(typed.last, '481062');
    for (final digit in '481062'.split('')) {
      expect(find.text(digit), findsOneWidget);
    }
  });

  testWidgets('runs left to right in a right-to-left screen', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();
    expect(
      tester.getCenter(find.text('1')).dx,
      lessThan(tester.getCenter(find.text('2')).dx),
    );
  });

  testWidgets('has a name for a screen reader, and says what is wrong', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, errorText: 'wrong');
    expect(find.bySemanticsLabel(RegExp('code')), findsOneWidget);
    expect(find.text('wrong'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('takes nothing while it is off', (tester) async {
    await pump(tester, enabled: false);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('takes the cursor by itself, unless told not to', (tester) async {
    for (final autofocus in <bool>[true, false]) {
      await pumpIn(
        tester,
        FqCodeField(
          key: ValueKey<bool>(autofocus),
          label: 'code',
          length: 6,
          autofocus: autofocus,
          onChanged: (_) {},
        ),
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        autofocus,
      );
    }
  });
}
