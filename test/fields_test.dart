import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Widget _host(Widget child) => MaterialApp(
  theme: lightTheme,
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  ),
);

String _day(DateTime day) => '${day.year}/${day.month}/${day.day}';

void main() {
  testWidgets('a field shows its error instead of its hint', (tester) async {
    await tester.pumpWidget(
      _host(
        FqField(
          label: 'الهاتف',
          helperText: 'يمكن تركه فارغًا.',
          errorText: 'رقم الهاتف من 6 إلى 20 رقمًا.',
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.text('رقم الهاتف من 6 إلى 20 رقمًا.'), findsOneWidget);
    expect(find.text('يمكن تركه فارغًا.'), findsNothing);
  });

  testWidgets('a phone field keeps digits only, as 0-9', (tester) async {
    String? typed;
    await tester.pumpWidget(
      _host(
        FqField(
          label: 'الهاتف',
          kind: FqFieldKind.phone,
          onChanged: (value) => typed = value,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '07ab7٠1');
    expect(typed, '07701');
  });

  testWidgets('a switch row explains itself behind its info mark', (
    tester,
  ) async {
    const tip = 'شغّله لمن يبدأ خلال هذا الشهر.';
    var on = false;
    await tester.pumpWidget(
      _host(
        FqSwitchRow(
          label: 'جديد هذا الشهر',
          info: tip,
          value: on,
          onChanged: (value) => on = value,
        ),
      ),
    );
    expect(find.text(tip), findsNothing);

    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(tip), findsOneWidget);
    expect(on, isFalse, reason: 'the mark does not flip the switch');
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
  });

  testWidgets('a combo box searches, picks and clears', (tester) async {
    final picks = <int?>[];
    await tester.pumpWidget(
      _host(
        FqComboBox<int>(
          label: 'الفرع',
          hint: 'الكل',
          options: const <(int, String)>[
            (1, 'فرع الشارع التجاري'),
            (2, 'فرع السوق'),
          ],
          searchLabel: 'بحث',
          emptyLabel: 'لا نتائج',
          clearLabel: 'الكل',
          onChanged: picks.add,
        ),
      ),
    );
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'السوق');
    await tester.pumpAndSettle();
    expect(find.text('فرع الشارع التجاري'), findsNothing);
    await tester.tap(find.text('فرع السوق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكل').last);
    await tester.pumpAndSettle();
    expect(picks, <int?>[2, null]);
  });

  testWidgets('a multi combo box returns the ticked options when done', (
    tester,
  ) async {
    Set<int>? picked;
    await tester.pumpWidget(
      _host(
        FqComboBox<int>.multi(
          label: 'المواقع',
          hint: 'اختر',
          options: const <(int, String)>[(1, 'الأول'), (2, 'الثاني')],
          searchLabel: 'بحث',
          emptyLabel: 'لا نتائج',
          doneLabel: 'تم',
          values: const <int>{1},
          onChangedSet: (value) => picked = value,
        ),
      ),
    );
    await tester.tap(find.text('الأول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الثاني'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    expect(picked, <int>{1, 2});
  });

  testWidgets('money field groups as typed, shows its unit and reports the '
      'amount without commas', (tester) async {
    String? amount;
    await tester.pumpWidget(
      _host(
        FqMoneyField(
          label: 'المبلغ',
          unit: 'IQD',
          mandatory: true,
          initialValue: '250000',
          errorText: 'تحقق من المبلغ.',
          onChanged: (value) => amount = value,
        ),
      ),
    );
    expect(find.text('250,000'), findsOneWidget);
    expect(find.text('IQD'), findsOneWidget);
    expect(find.text('تحقق من المبلغ.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '١٢٥٠٠');
    expect(find.text('12,500'), findsOneWidget);
    expect(amount, '12500');
    await tester.enterText(find.byType(TextField), '');
    expect(amount, '');
  });

  testWidgets('date field picks a day and clears it', (tester) async {
    DateTime? picked;
    var cleared = false;
    Widget field(DateTime? value) => FqDateField(
      label: 'تاريخ الانضمام',
      value: value,
      format: _day,
      firstDate: DateTime(2026),
      lastDate: DateTime(2026, 12, 31),
      clearLabel: 'مسح',
      onChanged: (day) {
        if (day == null) {
          cleared = true;
        } else {
          picked = day;
        }
      },
    );
    await tester.pumpWidget(_host(field(DateTime(2026, 11, 3))));
    expect(find.text('2026/11/3'), findsOneWidget);
    await tester.tap(find.byType(FqDateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 11, 15));
    await tester.tap(find.byTooltip('مسح'));
    expect(cleared, isTrue);
  });

  testWidgets('appearance picks a colour and an icon', (tester) async {
    Color? color;
    IconData? icon;
    await tester.pumpWidget(
      _host(
        FqAppearanceField(
          label: 'المظهر',
          previewTitle: 'ذهبي',
          colors: const <(Color, String)>[
            (Color(0xFF1F6FEB), 'أزرق'),
            (Color(0xFFB7791F), 'ذهبي'),
          ],
          icons: const <(IconData, String)>[
            (Icons.bolt, 'كهرباء'),
            (Icons.star_outline, 'نجمة'),
          ],
          selectedColor: const Color(0xFF1F6FEB),
          selectedIcon: Icons.bolt,
          onColor: (value) => color = value,
          onIcon: (value) => icon = value,
        ),
      ),
    );
    await tester.tap(find.byTooltip('ذهبي'));
    expect(color, const Color(0xFFB7791F));
    await tester.tap(find.byTooltip('نجمة'));
    expect(icon, Icons.star_outline);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a passcode is hidden until its eye is pressed, and takes '
      'digits only', (tester) async {
    String? typed;
    String? sent;
    await tester.pumpWidget(
      _host(
        FqPasscodeField(
          label: 'code',
          showLabel: 'show',
          hideLabel: 'hide',
          onChanged: (value) => typed = value,
          onSubmitted: (value) => sent = value,
        ),
      ),
    );
    TextField field() => tester.widget<TextField>(find.byType(TextField));
    expect(field().obscureText, isTrue);
    await tester.enterText(find.byType(TextField), '١٢a٣٤5678');
    expect(typed, '123456');
    await tester.tap(find.byTooltip('show'));
    await tester.pump();
    expect(field().obscureText, isFalse);
    await tester.tap(find.byTooltip('hide'));
    await tester.pump();
    expect(field().obscureText, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(sent, '123456');
  });

  testWidgets('a choice bar reports the option pressed', (tester) async {
    int? picked;
    await tester.pumpWidget(
      _host(
        FqChoiceBar<int>(
          options: const <(int, String)>[(0, 'none'), (1, 'amount')],
          selected: 0,
          onSelected: (value) => picked = value,
        ),
      ),
    );
    await tester.tap(find.text('amount'));
    expect(picked, 1);
  });

  testWidgets('a filter row opens, and one that clears shows no value', (
    tester,
  ) async {
    var taps = 0;
    Widget row({required bool isDestructive}) => _host(
      FqFilterRow(
        title: 'title',
        value: 'value',
        icon: Icons.tune,
        destructive: isDestructive,
        onTap: () => taps++,
      ),
    );
    await tester.pumpWidget(row(isDestructive: false));
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('value'));
    await tester.pumpWidget(row(isDestructive: true));
    expect(find.text('value'), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    await tester.tap(find.text('title'));
    expect(taps, 2);
  });
}
