import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> fieldDemos(BuildContext context) => <Demo>[
  Demo(
    'FqField',
    child: Spaced(
      children: <Widget>[
        FqField(
          label: tr(context, 'الاسم', 'Name'),
          prefixIcon: Icons.person_outline,
          onChanged: (_) {},
        ),
        FqField(
          label: tr(context, 'الهاتف', 'Phone'),
          optionalLabel: tr(context, '(اختياري)', '(optional)'),
          kind: FqFieldKind.phone,
          helperText: tr(
            context,
            'تكتب الأرقام 0–9 بأي لوحة مفاتيح.',
            'Digits are written 0–9 from any keyboard.',
          ),
          onChanged: (_) {},
        ),
        FqField(
          label: tr(context, 'عنوان الطابعة', "The printer's address"),
          kind: FqFieldKind.ipv4,
          onChanged: (_) {},
        ),
        FqField(
          label: tr(context, 'ملاحظة', 'Note'),
          kind: FqFieldKind.multiline,
          onChanged: (_) {},
        ),
      ],
    ),
  ),
  Demo(
    'FqTextField',
    child: Spaced(
      children: <Widget>[
        FqTextField(
          label: tr(context, 'البريد', 'Email'),
          mandatory: true,
          keyboardType: TextInputType.emailAddress,
          helperText: tr(context, 'لإرسال الوصل.', 'To send the receipt to.'),
          onChanged: (_) {},
        ),
        Live<bool>(
          true,
          (isHidden, change) => FqTextField(
            label: tr(context, 'كلمة المرور', 'Password'),
            obscure: isHidden,
            onToggleObscure: () => change(!isHidden),
            showLabel: tr(context, 'إظهار', 'Show'),
            hideLabel: tr(context, 'إخفاء', 'Hide'),
            onChanged: (_) {},
          ),
        ),
      ],
    ),
  ),
  Demo(
    'FqMoneyField',
    child: FqMoneyField(
      label: tr(context, 'المبلغ', 'Amount'),
      unit: 'IQD',
      initialValue: '1250000',
      onChanged: (_) {},
    ),
  ),
  for (final look in FqPasscodeLook.values)
    Demo(
      'FqPasscodeField(look: ${look.name})',
      child: Live<String>(
        '',
        (typed, change) => FqPasscodeField(
          label: tr(context, 'الرمز السري', 'Passcode'),
          showLabel: tr(context, 'إظهار', 'Show'),
          hideLabel: tr(context, 'إخفاء', 'Hide'),
          look: look,
          errorText: typed.length == 6 && typed != '123456'
              ? tr(context, 'جرّب 123456.', 'Try 123456.')
              : null,
          onChanged: change,
        ),
      ),
    ),
  Demo(
    'FqDateField',
    child: Live<DateTime?>(
      null,
      (day, change) => FqDateField(
        label: tr(context, 'يوم التوصيل', 'Delivery day'),
        value: day,
        format: (day) => tr(
          context,
          '${day.day}/${day.month}/${day.year}',
          '${day.month}/${day.day}/${day.year}',
        ),
        firstDate: DateTime(2000),
        lastDate: DateTime(2050, 12, 31),
        clearLabel: tr(context, 'مسح', 'Clear'),
        onChanged: change,
      ),
    ),
  ),
  Demo(
    'FqComboBox',
    child: Live<int?>(
      null,
      (city, change) => FqComboBox<int>(
        label: tr(context, 'المدينة', 'City'),
        options: _cities(context),
        value: city,
        hint: tr(context, 'اختر مدينة', 'Pick a city'),
        searchLabel: tr(context, 'بحث', 'Search'),
        emptyLabel: tr(context, 'لا نتائج', 'Nothing found'),
        clearLabel: tr(context, 'بدون', 'None'),
        onChanged: change,
      ),
    ),
  ),
  Demo(
    'FqComboBox.multi',
    child: Live<Set<int>>(
      const <int>{1, 2},
      (cities, change) => FqComboBox<int>.multi(
        label: tr(context, 'مدن التوصيل', 'Delivery cities'),
        options: _cities(context),
        values: cities,
        hint: tr(context, 'ولا مدينة', 'None'),
        searchLabel: tr(context, 'بحث', 'Search'),
        emptyLabel: tr(context, 'لا نتائج', 'Nothing found'),
        allLabel: tr(context, 'الكل', 'All'),
        doneLabel: tr(context, 'تم', 'Done'),
        onChangedSet: change,
      ),
    ),
  ),
  Demo(
    'FqCodeField, FqShake',
    child: Live<(String, int)>(('', 0), (state, change) {
      final (typed, failures) = state;
      final isWrong = typed.length == 4 && typed != '1234';
      return Spaced(
        children: <Widget>[
          Text(
            tr(
              context,
              'اكتب الرمز 1234، أو غيره حتى ترى الخطأ.',
              'Type the code 1234, or another to see it refused.',
            ),
          ),
          FqShake(
            trigger: failures,
            child: FqCodeField(
              label: tr(context, 'رمز التفعيل', 'Code'),
              length: 4,
              autofocus: false,
              errorText: isWrong
                  ? tr(context, 'الرمز غير صحيح.', 'The code is wrong.')
                  : null,
              onChanged: (typed) => change((
                typed,
                typed.length == 4 && typed != '1234' ? failures + 1 : failures,
              )),
            ),
          ),
        ],
      );
    }),
  ),
  Demo(
    'FqAppearanceField',
    child: Live<(Color, IconData)>(
      (_hues.first, Icons.star_outline),
      (look, change) => FqAppearanceField(
        label: tr(context, 'الشكل', 'Look'),
        previewTitle: tr(context, 'التصنيف الجديد', 'The new category'),
        colors: <(Color, String)>[
          (_hues[0], tr(context, 'أخضر', 'Green')),
          (_hues[1], tr(context, 'أزرق', 'Blue')),
          (_hues[2], tr(context, 'برتقالي', 'Orange')),
        ],
        icons: <(IconData, String)>[
          (Icons.star_outline, tr(context, 'نجمة', 'Star')),
          (Icons.local_shipping_outlined, tr(context, 'شاحنة', 'Truck')),
          (Icons.coffee_outlined, tr(context, 'قهوة', 'Coffee')),
        ],
        selectedColor: look.$1,
        selectedIcon: look.$2,
        onColor: (color) => change((color, look.$2)),
        onIcon: (icon) => change((look.$1, icon)),
      ),
    ),
  ),
  const Demo('FqFormErrors', child: _Form()),
];

const List<Color> _hues = <Color>[
  Color(0xFF1C6B4F),
  Color(0xFF1E5A8C),
  Color(0xFFB4541E),
];

List<(int, String)> _cities(BuildContext context) => <(int, String)>[
  (1, tr(context, 'بغداد', 'Baghdad')),
  (2, tr(context, 'البصرة', 'Basra')),
  (3, tr(context, 'أربيل', 'Erbil')),
  (4, tr(context, 'الموصل', 'Mosul')),
  (5, tr(context, 'السليمانية', 'Sulaymaniyah')),
  (6, tr(context, 'النجف', 'Najaf')),
  (7, tr(context, 'كركوك', 'Kirkuk')),
];

/// A save that is refused, and takes the reader to the first wrong field.
class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) =>
      Live<(String, bool)>(('', false), (state, change) {
        final (name, wasSent) = state;
        return Spaced(
          children: <Widget>[
            FqTextField(
              label: tr(context, 'اسم الزبون', "The customer's name"),
              mandatory: true,
              errorText: wasSent && name.trim().isEmpty
                  ? tr(context, 'اكتب الاسم.', 'Write the name.')
                  : null,
              onChanged: (name) => change((name, wasSent)),
            ),
            FqButton(
              label: tr(context, 'حفظ بلا اسم', 'Save without a name'),
              expand: true,
              onPressed: () {
                change((name, true));
                FqFormErrors.revealFirst(context);
              },
            ),
          ],
        );
      });
}
