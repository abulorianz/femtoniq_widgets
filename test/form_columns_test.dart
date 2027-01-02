import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// A form over the whole width: its groups are
/// columns where there is room, and in their order on a phone.
void main() {
  Widget box(String name) => SizedBox(
    key: ValueKey<String>(name),
    height: 40,
    child: TextField(key: ValueKey<String>('$name field')),
  );

  Future<void> pump(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Scaffold(
          body: FqFormColumns(
            groups: <List<Widget>>[
              <Widget>[box('a1'), box('a2')],
              <Widget>[box('b')],
              <Widget>[box('c')],
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Rect at(WidgetTester tester, String name) =>
      tester.getRect(find.byKey(ValueKey<String>(name)));

  testWidgets('a phone has one column, in order', (tester) async {
    await pump(tester, 390);
    final rects = <Rect>[
      for (final name in <String>['a1', 'a2', 'b', 'c']) at(tester, name),
    ];
    for (final (i, rect) in rects.indexed) {
      expect(rect, Rect.fromLTWH(0, i * 40, 390, 40));
    }
  });

  testWidgets('two columns: the first two groups share one', (tester) async {
    await pump(tester, 1000);
    expect(at(tester, 'b').left, at(tester, 'a1').left);
    expect(at(tester, 'b').top, at(tester, 'a2').bottom);
    expect(at(tester, 'c').top, 0);
    expect(at(tester, 'c').right, 1000);
    expect(at(tester, 'c').width, at(tester, 'a1').width);
  });

  testWidgets('three columns fill any wider window', (tester) async {
    for (final width in <double>[1200, 1920, 3840]) {
      await pump(tester, width);
      expect(at(tester, 'a1').left, 0);
      expect(at(tester, 'b').top, 0);
      expect(at(tester, 'c').top, 0);
      expect(at(tester, 'c').right, moreOrLessEquals(width));
    }
  });

  testWidgets('the tab key ends a column before the next', (tester) async {
    await pump(tester, 1920);
    await tester.tap(find.byKey(const ValueKey<String>('a1 field')));
    for (final next in <String>['a2', 'b', 'c']) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final field = find.byKey(ValueKey<String>('$next field'));
      expect(
        tester
            .widget<EditableText>(
              find.descendant(of: field, matching: find.byType(EditableText)),
            )
            .focusNode
            .hasFocus,
        isTrue,
        reason: next,
      );
    }
  });

  testWidgets('what is typed stays when a group changes its column', (
    tester,
  ) async {
    await pump(tester, 1920);
    await tester.enterText(
      find.byKey(const ValueKey<String>('b field')),
      'kept',
    );
    for (final width in <double>[1000, 390, 1920]) {
      await pump(tester, width);
      expect(find.text('kept'), findsOneWidget);
    }
  });
}
