import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> buttonDemos(BuildContext context) => <Demo>[
  Demo(
    'FqButton',
    child: Wrap(
      spacing: FqSpacing.s2,
      runSpacing: FqSpacing.s2,
      children: <Widget>[
        for (final (variant, label) in <(FqButtonVariant, String)>[
          (FqButtonVariant.filled, tr(context, 'حفظ', 'Save')),
          (FqButtonVariant.tonal, tr(context, 'مشاركة', 'Share')),
          (FqButtonVariant.outlined, tr(context, 'إلغاء', 'Cancel')),
          (FqButtonVariant.danger, tr(context, 'حذف', 'Delete')),
          (FqButtonVariant.text, tr(context, 'تخطٍّ', 'Skip')),
        ])
          FqButton(label: label, variant: variant, onPressed: () {}),
      ],
    ),
  ),
  Demo(
    'FqButton(icon, expand, busy)',
    child: Live<bool>(
      false,
      (busy, change) => Spaced(
        children: <Widget>[
          FqButton(
            label: busy
                ? tr(context, 'جارٍ الإرسال…', 'Sending…')
                : tr(context, 'إرسال', 'Send'),
            icon: Icons.send_rounded,
            expand: true,
            busy: busy,
            onPressed: () => change(true),
          ),
          FqSwitchRow(
            label: tr(context, 'مشغول', 'Busy'),
            value: busy,
            onChanged: change,
          ),
        ],
      ),
    ),
  ),
  Demo(
    'FqButtonPair',
    child: FqButtonPair(
      first: FqButton(
        label: tr(context, 'نعم، أكمل', 'Yes, go on'),
        expand: true,
        onPressed: () {},
      ),
      second: FqButton(
        label: tr(context, 'رجوع', 'Back'),
        variant: FqButtonVariant.outlined,
        expand: true,
        onPressed: () {},
      ),
    ),
  ),
  Demo(
    'FqActionTile',
    child: Spaced(
      children: <Widget>[
        FqActionTile(
          label: tr(context, 'طباعة الطلب', 'Print the order'),
          note: tr(context, 'على طابعة المكتب.', 'On the office printer.'),
          icon: Icons.print_outlined,
          onTap: () {},
        ),
        FqActionTile(
          label: tr(context, 'حذف الطلب', 'Delete the order'),
          icon: Icons.delete_outline,
          tone: FqTone.danger,
          onTap: () {},
        ),
      ],
    ),
  ),
];
