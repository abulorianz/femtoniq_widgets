import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<(Rect, Rect)> pump(
    WidgetTester tester,
    Size size, [
    TextDirection direction = TextDirection.ltr,
  ]) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: const SingleChildScrollView(
          child: FqTwoPanes(
            start: SizedBox(key: ValueKey<int>(1), height: 50),
            end: SizedBox(key: ValueKey<int>(2), height: 80),
          ),
        ),
      ),
    );
    return (
      tester.getRect(find.byKey(const ValueKey<int>(1))),
      tester.getRect(find.byKey(const ValueKey<int>(2))),
    );
  }

  testWidgets('a wide window is used from side to side', (tester) async {
    final (start, end) = await pump(tester, const Size(1920, 1080));
    expect(start.left, 0);
    expect(end.right, 1920);
    expect(start.width, end.width);
    expect(start.top, end.top);
  });

  testWidgets('and from the right in Arabic', (tester) async {
    final (start, end) = await pump(
      tester,
      const Size(1920, 1080),
      TextDirection.rtl,
    );
    expect(start.right, 1920);
    expect(end.left, 0);
  });

  testWidgets('a phone has one above the other', (tester) async {
    final (start, end) = await pump(tester, const Size(390, 844));
    expect(start.width, 390);
    expect(end.width, 390);
    expect(end.top, greaterThan(start.bottom));
  });

  testWidgets('what is typed stays when the window is made narrow', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1280, 800);
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(
          child: SingleChildScrollView(
            child: FqTwoPanes(start: TextField(), end: SizedBox()),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'typed');
    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpAndSettle();
    expect(find.text('typed'), findsOneWidget);
  });
}
