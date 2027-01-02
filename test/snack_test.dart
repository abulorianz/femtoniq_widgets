import 'dart:async';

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
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
    double scale = 1,
    TextDirection direction = TextDirection.rtl,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        home: Directionality(textDirection: direction, child: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('a message', () {
    Future<void> say(
      WidgetTester tester,
      String message, {
      String? title,
      bool closesPage = false,
    }) async {
      await pump(tester, const Scaffold(body: Text('first')));
      final first = tester.element(find.text('first'));
      Navigator.of(first).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('second')),
        ),
      );
      await tester.pumpAndSettle();
      final page = tester.element(find.text('second'));
      FqSnack.error(page, message, title: title);
      if (closesPage) Navigator.of(page).pop();
      await tester.pumpAndSettle();
    }

    final long = List<String>.filled(30, 'كلمة').join(' ');

    testWidgets('a short one floats, whole at large text', (tester) async {
      final message = List<String>.filled(20, 'كلمات').join(' ');
      await say(tester, message);
      expect(find.byType(SnackBar), findsOneWidget);
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(message),
          matching: find.byType(RichText),
        ),
      );
      expect(text.didExceedMaxLines, isFalse);
    });

    testWidgets('a long one waits until it is read', (tester) async {
      await say(tester, long);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      expect(find.text(long), findsOneWidget);
      await tester.tap(find.byType(FqButton));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('so does one with a title', (tester) async {
      await say(tester, 'كلمة', title: 'عنوان');
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('عنوان'), findsOneWidget);
    });

    testWidgets('the page that closes after it is the page, not it', (
      tester,
    ) async {
      await say(tester, long, closesPage: true);
      expect(find.text('second'), findsNothing);
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('said twice, it is there once', (tester) async {
      await say(tester, long);
      FqSnack.error(tester.element(find.text('second')), long);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
    });
  });

  testWidgets('a wrong amount is said in the field, and the dialog stays', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: Text('page')));
    String? answer = 'none';
    final asked = FqDialogs.textInput(
      tester.element(find.text('page')),
      title: 'How much',
      fieldLabel: 'Amount',
      confirmLabel: 'Go on',
      cancelLabel: 'Back',
      number: FqNumberKind.money,
      requiredMessage: 'Needed',
      validate: (text) => text == '0' ? 'More than zero' : null,
    );
    unawaited(asked.then((text) => answer = text));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Go on'));
    await tester.pumpAndSettle();
    expect(find.text('More than zero'), findsOneWidget);
    expect(answer, 'none');
    await tester.enterText(find.byType(TextField), '5000');
    await tester.tap(find.text('Go on'));
    await tester.pumpAndSettle();
    expect(answer, '5000');
  });

  group('a message stays as long as it takes to read', () {
    test('a short one goes soon, and an error stays longer', () {
      expect(
        FqSnack.readingTime('تم الحفظ', tone: FqTone.success),
        const Duration(milliseconds: 3100),
      );
      expect(
        FqSnack.readingTime('تم الحفظ', tone: FqTone.danger),
        const Duration(milliseconds: 4600),
      );
    });

    test('the title counts, and no message stays past 12 seconds', () {
      expect(
        FqSnack.readingTime('كلمة', title: 'عنوان'),
        FqSnack.readingTime('عنوان كلمة'),
      );
      expect(
        FqSnack.readingTime(List.filled(80, 'كلمة').join(' ')),
        const Duration(seconds: 12),
      );
    });

    testWidgets('a long error is still there after 3 seconds', (tester) async {
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => FqSnack.error(
                context,
                'العدد أكبر من المتوفر. عدّل العدد ثم أعد المحاولة.',
              ),
              child: const Text('حفظ'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      expect(find.textContaining('العدد أكبر'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.textContaining('العدد أكبر'), findsNothing);
    });
  });

  testWidgets('its action runs once, and the message goes', (tester) async {
    var undone = 0;
    await pump(tester, const Scaffold(body: Text('page')));
    FqSnack.show(
      tester.element(find.text('page')),
      message: 'deleted',
      title: 'done',
      actionLabel: 'undo',
      onAction: () => undone++,
    );
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.tap(find.text('undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(SnackBar), findsNothing);
  });
}
