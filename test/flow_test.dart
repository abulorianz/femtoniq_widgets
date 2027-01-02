import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Columns where there is room, and the same widgets in each.
void main() {
  const gap = SizedBox(height: FqSpacing.s4);
  Widget block(String name, double height) =>
      SizedBox(key: Key(name), height: height, child: Text(name));

  Future<void> pump(
    WidgetTester tester,
    Widget child,
    double width, {
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = Size(width, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Directionality(
          textDirection: direction,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  Rect at(WidgetTester tester, String name) =>
      tester.getRect(find.byKey(Key(name)));

  Widget page() => FqFlow(
    children: <Widget>[
      block('a', 300),
      gap,
      block('b', 100),
      const SizedBox(height: FqSpacing.s1),
      block('b2', 50),
      gap,
      block('c', 100),
      gap,
      FqButton(label: 'save', expand: true, onPressed: () {}),
    ],
  );

  testWidgets('one under the other on a phone', (tester) async {
    await pump(tester, page(), 390);
    expect(at(tester, 'a'), const Rect.fromLTWH(0, 0, 390, 300));
    expect(at(tester, 'b').top, 316);
    expect(at(tester, 'c').top, greaterThan(at(tester, 'b2').bottom));
    expect(tester.getSize(find.byType(FqButton)).width, 390);
  });

  for (final direction in TextDirection.values) {
    testWidgets('as tall as each other on a computer, in their order, '
        '${direction.name}', (tester) async {
      await pump(tester, page(), 1000, direction: direction);
      final (a, b, c) = (at(tester, 'a'), at(tester, 'b'), at(tester, 'c'));
      expect(a.top, 0);
      expect(b.top, 0);
      expect(
        direction == TextDirection.ltr ? a.right < b.left : a.left > b.right,
        isTrue,
      );
      // What is close stays together, and the button under what it saves.
      expect(at(tester, 'b2').left, b.left);
      expect(c.left, b.left);
      final save = tester.getRect(find.byType(FqButton));
      expect(save.left, b.left);
      expect(save.top, greaterThan(c.bottom));
      expect(a.width, 492);
    });
  }

  testWidgets('no column is empty while there are blocks for all', (
    tester,
  ) async {
    await pump(
      tester,
      FqFlow(
        children: <Widget>[
          block('a', 500),
          gap,
          block('b', 20),
          gap,
          block('c', 20),
        ],
      ),
      1900,
    );
    expect(at(tester, 'c').right, 1900);
    expect(<double>{
      for (final name in 'abc'.split('')) at(tester, name).left,
    }, hasLength(3));
  });

  testWidgets('a button alone opens no column: it stays under its card', (
    tester,
  ) async {
    await pump(
      tester,
      FqFlow(
        children: <Widget>[
          block('card', 100),
          gap,
          FqButton(label: 'save', expand: true, onPressed: () {}),
        ],
      ),
      1000,
    );
    expect(at(tester, 'card').width, 1000);
    expect(tester.getTopLeft(find.byType(FqButton)).dy, 116);
  });

  testWidgets('one field is not stretched, and neither is a button', (
    tester,
  ) async {
    await pump(
      tester,
      FqFlow(
        children: <Widget>[
          FqFlow.fields(children: <Widget>[block('field', 50)]),
          gap,
          FqButton(label: 'save', expand: true, onPressed: () {}),
        ],
      ),
      1900,
    );
    expect(at(tester, 'field').width, lessThan(600));
    expect(tester.getSize(find.byType(FqButton)).width, 400);
  });

  testWidgets('what is typed stays when the window is resized', (tester) async {
    Widget form() => FqFlow(
      children: <Widget>[
        block('a', 300),
        gap,
        const SizedBox(key: Key('field'), child: TextField()),
      ],
    );
    await pump(tester, form(), 390);
    await tester.enterText(find.byType(TextField), 'typed');
    await pump(tester, form(), 1900);
    expect(find.text('typed'), findsOneWidget);
    await pump(tester, form(), 390);
    expect(find.text('typed'), findsOneWidget);
  });
}
