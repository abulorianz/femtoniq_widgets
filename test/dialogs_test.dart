import 'dart:async';

import 'package:femtoniq_widgets/femtoniq_widgets.dart';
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

Widget _page(Widget child) => MaterialApp(
  theme: lightTheme,
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  group('dialogs', () {
    Future<BuildContext> contextOf(
      WidgetTester tester, {
      bool reduceMotion = false,
    }) async {
      late BuildContext captured;
      await tester.pumpWidget(
        _host(
          reduceMotion: reduceMotion,
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return captured;
    }

    testWidgets('a confirmation is true only when confirmed', (tester) async {
      final context = await contextOf(tester);

      final confirmed = FqDialogs.confirm(
        context,
        title: 'إرسال الرسائل',
        message: 'إرسال 211 رسالة؟',
        confirmLabel: 'إرسال',
        cancelLabel: 'إلغاء',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('إرسال'));
      await tester.pumpAndSettle();
      expect(await confirmed, isTrue);

      final cancelled = FqDialogs.confirm(
        context,
        title: 'حذف',
        message: 'متأكد؟',
        confirmLabel: 'حذف',
        cancelLabel: 'إلغاء',
        tone: FqTone.danger,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(await cancelled, isFalse);
    });

    testWidgets('a text input returns the typed text, or null', (tester) async {
      final context = await contextOf(tester);

      final typed = FqDialogs.textInput(
        context,
        title: 'اسم الموقع',
        fieldLabel: 'الاسم',
        confirmLabel: 'حفظ',
        cancelLabel: 'إلغاء',
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'فرع السوق');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      expect(await typed, 'فرع السوق');

      final none = FqDialogs.textInput(
        context,
        title: 'اسم الموقع',
        fieldLabel: 'الاسم',
        confirmLabel: 'حفظ',
        cancelLabel: 'إلغاء',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(await none, isNull);
    });

    testWidgets('a notice closes with its one button', (tester) async {
      final context = await contextOf(tester);

      final closed = FqDialogs.notice(
        context,
        title: 'ليست لديك صلاحية',
        message: 'ليست لديك صلاحية «الحذف».',
        closeLabel: 'إغلاق',
      );
      await tester.pumpAndSettle();
      expect(find.text('ليست لديك صلاحية'), findsOneWidget);
      await tester.tap(find.text('إغلاق'));
      await tester.pumpAndSettle();
      await closed;
      expect(find.text('ليست لديك صلاحية'), findsNothing);
    });

    testWidgets('copy lines: one button copies every line and says so for two '
        'seconds', (tester) async {
      final copied = <String>[];
      final context = await contextOf(tester);

      final closed = FqDialogs.copyLines(
        context,
        title: 'أُضيف الحساب',
        message: 'أعطه اسم المستخدم والرمز المؤقت.',
        lines: const <FqCopyLine>[
          FqCopyLine(label: 'اسم المستخدم', value: 'user_1'),
          FqCopyLine(label: 'رمز مؤقت', value: '482915'),
        ],
        copyLabel: 'نسخ',
        copiedLabel: 'نُسخ',
        closeLabel: 'تم',
        onCopy: (text) async {
          copied.add(text);
          return true;
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('user_1'), findsOneWidget);
      expect(find.text('482915'), findsOneWidget);
      expect(find.text('نسخ'), findsOneWidget);

      await tester.tap(find.text('نسخ'));
      await tester.pump();
      expect(copied, <String>['اسم المستخدم: user_1\nرمز مؤقت: 482915']);
      expect(find.text('نُسخ'), findsOneWidget);
      expect(find.text('نسخ'), findsNothing);

      await tester.pump(const Duration(seconds: 2));
      expect(find.text('نُسخ'), findsNothing);
      expect(find.text('نسخ'), findsOneWidget);

      // A touch beside it loses nothing.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('482915'), findsOneWidget);

      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();
      await closed;
      expect(find.text('482915'), findsNothing);
    });

    testWidgets('copy lines: what was not copied is not said to be', (
      tester,
    ) async {
      final context = await contextOf(tester);
      unawaited(
        FqDialogs.copyLines(
          context,
          title: 'Code',
          message: 'Hand it on.',
          lines: const <FqCopyLine>[FqCopyLine(label: 'Code', value: '482915')],
          copyLabel: 'Copy',
          copiedLabel: 'Copied',
          closeLabel: 'Done',
          onCopy: (_) async => false,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('tapping outside a confirmation is a no', (tester) async {
      final context = await contextOf(tester);

      final answer = FqDialogs.confirm(
        context,
        title: 'العدد أكثر من المطلوب',
        message: 'الزيادة تُحفظ.',
        confirmLabel: 'موافق، احفظها كما هي',
        cancelLabel: 'تعديل العدد',
      );
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(await answer, isFalse);
    });

    testWidgets('with reduce motion the dialog is there at once', (
      tester,
    ) async {
      final context = await contextOf(tester, reduceMotion: true);

      unawaited(
        FqDialogs.notice(
          context,
          title: 'تنبيه',
          message: 'نص',
          closeLabel: 'إغلاق',
        ),
      );
      await tester.pump();
      expect(find.text('تنبيه'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('تنبيه'),
          matching: find.byType(ScaleTransition),
        ),
        findsNothing,
      );
    });

    testWidgets('long labels stack full width on a narrow phone, no '
        'overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final context = await contextOf(tester);

      unawaited(
        FqDialogs.confirm(
          context,
          title: 'العدد أكثر من المطلوب',
          message:
              'هذه رسالة طويلة تحتاج أكثر من سطر على هاتف ضيق، حتى يتبين أن '
              'الأزرار تبقى واحدًا تحت الآخر، وأن الكلمات لا ينقص منها شيء. '
              'هل توافق؟',
          confirmLabel: 'موافق، احفظها كما هي',
          cancelLabel: 'تعديل العدد',
          tone: FqTone.warning,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final confirm = tester.getRect(find.text('موافق، احفظها كما هي'));
      final cancel = tester.getRect(find.text('تعديل العدد'));
      expect(confirm.bottom, lessThan(cancel.top));
      final confirmButton = tester.getRect(
        find.ancestor(
          of: find.text('موافق، احفظها كما هي'),
          matching: find.byType(FqButton),
        ),
      );
      final cancelButton = tester.getRect(
        find.ancestor(
          of: find.text('تعديل العدد'),
          matching: find.byType(FqButton),
        ),
      );
      expect(confirmButton.width, cancelButton.width);
    });

    testWidgets('a secret is typed hidden, or the other way is picked', (
      tester,
    ) async {
      final context = await contextOf(tester);

      final typed = FqDialogs.secret(
        context,
        title: 'تأكيد عملية حساسة',
        message: 'اكتب رمزك للتأكيد.',
        fieldLabel: 'رمزك',
        confirmLabel: 'تأكيد',
        cancelLabel: 'تراجع',
        alternativeLabel: 'التأكيد بالبصمة',
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), '٤٨٢٩١٥');
      await tester.tap(find.text('تأكيد'));
      await tester.pumpAndSettle();
      expect((await typed)?.text, '482915');

      final other = FqDialogs.secret(
        context,
        title: 'تأكيد عملية حساسة',
        message: 'اكتب رمزك للتأكيد.',
        fieldLabel: 'رمزك',
        confirmLabel: 'تأكيد',
        cancelLabel: 'تراجع',
        alternativeLabel: 'التأكيد بالبصمة',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('التأكيد بالبصمة'));
      await tester.pumpAndSettle();
      expect((await other)?.alternative, isTrue);
    });

    testWidgets('a sheet shows its title over its content', (tester) async {
      final context = await contextOf(tester);

      final closed = FqDialogs.sheet<int>(
        context,
        title: 'العناوين',
        child: Builder(
          builder: (sheet) => TextButton(
            onPressed: () => Navigator.of(sheet).pop(3),
            child: const Text('العنوان الثالث'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('العناوين'), findsOneWidget);
      await tester.tap(find.text('العنوان الثالث'));
      await tester.pumpAndSettle();
      expect(await closed, 3);
    });

    testWidgets('a sheet ends above the phone\'s own buttons, and above the '
        'keyboard while it is open', (tester) async {
      const buttons = 48.0;
      const keyboard = 300.0;
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 800)
        ..viewPadding = const FakeViewPadding(bottom: buttons)
        ..padding = const FakeViewPadding(bottom: buttons);
      addTearDown(tester.view.reset);
      final context = await contextOf(tester);

      unawaited(
        FqDialogs.sheet<void>(
          context,
          title: 'العناوين',
          child: const SizedBox(height: 60, child: Text('آخر سطر')),
        ),
      );
      await tester.pumpAndSettle();
      final last = find
          .ancestor(of: find.text('آخر سطر'), matching: find.byType(SizedBox))
          .first;
      expect(
        tester.getRect(last).bottom,
        closeTo(800 - buttons - FqSpacing.s5, 0.5),
      );

      // The keyboard covers the buttons, so they are not counted twice.
      tester.view
        ..viewInsets = const FakeViewPadding(bottom: keyboard)
        ..padding = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(
        tester.getRect(last).bottom,
        closeTo(800 - keyboard - FqSpacing.s5, 0.5),
      );
    });

    group('a sheet', () {
      Future<({Future<void> closed})> open(
        WidgetTester tester, {
        required Size size,
        required int rows,
      }) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(tester.view.reset);
        final context = await contextOf(tester);
        final closed = FqDialogs.sheet<void>(
          context,
          title: 'العناوين',
          child: Column(
            children: <Widget>[
              for (var row = 0; row < rows; row++)
                SizedBox(height: 60, child: Text('سطر $row')),
            ],
          ),
        );
        await tester.pumpAndSettle();
        return (closed: closed);
      }

      double top(WidgetTester tester) =>
          tester.getRect(find.byType(BottomSheet)).top;

      testWidgets('is closed by its button', (tester) async {
        final sheet = await open(tester, size: const Size(360, 800), rows: 2);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        await sheet.closed;
        expect(find.text('العناوين'), findsNothing);
      });

      testWidgets('is as tall as short content', (tester) async {
        await open(tester, size: const Size(360, 800), rows: 2);
        expect(top(tester), greaterThan(450));
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      });

      testWidgets('grows on a phone as long content is dragged up, and closes '
          'when dragged down', (tester) async {
        final sheet = await open(tester, size: const Size(360, 800), rows: 30);
        final start = top(tester);
        expect(start, greaterThan(150));
        await tester.drag(find.text('سطر 1'), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(top(tester), lessThan(start - 100));
        // The title and the button stay while the content moves.
        expect(find.text('العناوين').hitTestable(), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded).hitTestable(), findsOneWidget);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, 3000));
        await tester.pumpAndSettle();
        if (find.text('العناوين').evaluate().isNotEmpty) {
          await tester.drag(find.text('العناوين'), const Offset(0, 700));
          await tester.pumpAndSettle();
        }
        await sheet.closed;
        expect(find.text('العناوين'), findsNothing);
      });

      testWidgets('keeps what was typed when its content becomes long', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 800);
        addTearDown(tester.view.reset);
        final rows = ValueNotifier<int>(1);
        addTearDown(rows.dispose);
        unawaited(
          FqDialogs.sheet<void>(
            await contextOf(tester),
            title: 'العناوين',
            child: Column(
              children: <Widget>[
                const TextField(),
                ValueListenableBuilder<int>(
                  valueListenable: rows,
                  builder: (_, count, _) => SizedBox(height: 60.0 * count),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'حي الجامعة');
        rows.value = 30;
        await tester.pumpAndSettle();
        expect(find.byType(DraggableScrollableSheet), findsOneWidget);
        expect(find.text('حي الجامعة'), findsOneWidget);
      });

      testWidgets('takes most of a wide screen at once', (tester) async {
        await open(tester, size: const Size(1280, 800), rows: 30);
        expect(top(tester), lessThan(130));
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      });
    });

    testWidgets('actions say what each one leads to, and a tap picks it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final context = await contextOf(tester);
      final picked = FqDialogs.actions<int>(
        context,
        title: 'ماذا وصل؟',
        message: 'أرسل علي 5 صناديق.',
        actions: const <FqAction<int>>[
          FqAction<int>(
            value: 1,
            label: 'وصل كله',
            note: 'يُغلق الطلب.',
            icon: Icons.payments_outlined,
          ),
          FqAction<int>(
            value: 2,
            label: 'لم يصل شيء',
            icon: Icons.block_rounded,
            tone: FqTone.danger,
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('أرسل علي 5 صناديق.'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('وصل كله')),
        isSemantics(
          label: 'وصل كله\nيُغلق الطلب.',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('لم يصل شيء'));
      await tester.pumpAndSettle();
      expect(await picked, 2);
      semantics.dispose();
    });
  });

  testWidgets('pick sheet checks the current choice and returns the tapped '
      'one', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _page(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await FqDialogs.pick<String>(
                context,
                title: 'الحالة',
                choices: const <FqChoice<String>>[
                  FqChoice<String>(label: 'الكل', value: 'all'),
                  FqChoice<String>(label: 'سليم', value: 'valid'),
                ],
                isSelected: (value) => value == 'all',
              );
            },
            child: const Text('افتح'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    expect(find.byType(FqChoiceTile), findsNWidgets(2));
    final all = tester.widget<FqChoiceTile>(
      find.widgetWithText(FqChoiceTile, 'الكل'),
    );
    expect(all.selected, isTrue);
    await tester.tap(find.text('سليم'));
    await tester.pumpAndSettle();
    expect(picked, 'valid');
    expect(find.byType(FqChoiceTile), findsNothing);
  });

  testWidgets('a mandatory text dialog marks its label and stays open '
      'while empty', (tester) async {
    String? typed = 'none';
    await tester.pumpWidget(
      _page(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              typed = await FqDialogs.textInput(
                context,
                title: 'سبب التغيير',
                fieldLabel: 'السبب',
                confirmLabel: 'تأكيد',
                cancelLabel: 'رجوع',
                requiredMessage: 'هذا الحقل مطلوب.',
              );
            },
            child: const Text('افتح'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('افتح'));
    await tester.pumpAndSettle();
    expect(find.text(fqMandatoryMark), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('تأكيد'));
    await tester.pumpAndSettle();
    expect(find.text('هذا الحقل مطلوب.'), findsOneWidget);
    expect(typed, 'none');
    await tester.enterText(find.byType(TextField), 'نقص بالعدّ');
    await tester.pump();
    expect(find.text('هذا الحقل مطلوب.'), findsNothing);
    await tester.tap(find.text('تأكيد'));
    await tester.pumpAndSettle();
    expect(typed, 'نقص بالعدّ');
  });

  testWidgets('a choice completes with its value, and closing with null', (
    tester,
  ) async {
    late BuildContext page;
    await tester.pumpWidget(
      _page(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    for (final (pressed, value) in <(String, int?)>[
      ('second', 2),
      ('close', null),
    ]) {
      final picked = FqDialogs.choose<int>(
        page,
        title: 'title',
        message: 'message',
        choices: const <FqChoice<int>>[
          FqChoice<int>(label: 'first', value: 1),
          FqChoice<int>(label: 'second', value: 2),
        ],
        closeLabel: 'close',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(pressed));
      await tester.pumpAndSettle();
      expect(await picked, value);
    }
  });

  testWidgets('a dialog is whole on a small screen at twice the text size', (
    tester,
  ) async {
    await pumpIn(
      tester,
      const SizedBox.shrink(),
      size: const Size(320, 480),
      scale: 2,
    );
    final page = tester.element(find.byType(Scaffold));
    unawaited(
      FqDialogs.secret(
        page,
        title: 'a title that is long enough to take two lines',
        message: List<String>.filled(20, 'word').join(' '),
        fieldLabel: 'field',
        confirmLabel: 'a long answer to the question',
        cancelLabel: 'go back',
        alternativeLabel: 'another way',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(cutTexts(tester), isEmpty);
    await tester.ensureVisible(find.text('go back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('go back'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a field in a dialog has the ground and the corners of a field '
      'on a page', (tester) async {
    await pumpIn(tester, FqTextField(label: 'x', onChanged: (_) {}));
    final onPage = tester.widget<TextField>(find.byType(TextField)).decoration!;
    final page = tester.element(find.byType(Scaffold));
    for (final open in <Future<Object?> Function()>[
      () => FqDialogs.secret(
        page,
        title: 'title',
        message: 'message',
        fieldLabel: 'field',
        confirmLabel: 'confirm',
        cancelLabel: 'cancel',
      ),
      () => FqDialogs.textInput(
        page,
        title: 'title',
        fieldLabel: 'field',
        confirmLabel: 'confirm',
        cancelLabel: 'cancel',
        requiredMessage: 'needed',
      ),
    ]) {
      unawaited(open());
      await tester.pumpAndSettle();
      final inDialog = tester
          .widget<TextField>(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.byType(TextField),
            ),
          )
          .decoration!;
      expect(inDialog.fillColor, onPage.fillColor);
      expect(inDialog.enabledBorder, onPage.enabledBorder);
      expect(inDialog.focusedBorder, onPage.focusedBorder);
      expect(inDialog.errorBorder, onPage.errorBorder);
      await tester.tap(find.text('cancel'));
      await tester.pumpAndSettle();
    }
  });
}
