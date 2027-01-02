import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> cardDemos(BuildContext context) => <Demo>[
  Demo(
    'FqStatCard',
    child: Live<int>(
      0,
      (selected, change) => Row(
        spacing: FqSpacing.s3,
        children: <Widget>[
          for (final (index, label, value) in <(int, String, String)>[
            (0, tr(context, 'المستلم', 'Received'), '12,350,000'),
            (1, tr(context, 'الباقي', 'Left'), '750,000'),
          ])
            Expanded(
              child: FqStatCard(
                label: label,
                value: value,
                unit: 'IQD',
                caption: tr(context, 'هذا الشهر', 'This month'),
                icon: Icons.payments_outlined,
                selected: index == selected,
                onTap: () => change(index),
              ),
            ),
        ],
      ),
    ),
  ),
  Demo(
    'FqSectionCard',
    child: FqSectionCard(
      title: tr(context, 'التوصيل', 'Delivery'),
      caption: tr(
        context,
        'من يستلم الطلب، وكيف نصل إليه.',
        'Who takes the order, and how we reach them.',
      ),
      action: FqButton(
        label: tr(context, 'تغيير', 'Change'),
        variant: FqButtonVariant.text,
        onPressed: () {},
      ),
      child: Text(tr(context, 'زينب علي، بغداد', 'Zainab Ali, Baghdad')),
    ),
  ),
  Demo(
    'FqInfoBox',
    child: Spaced(
      children: <Widget>[
        for (final tone in FqTone.values)
          FqInfoBox(
            title: tone.name,
            text: tr(
              context,
              'ملاحظة قصيرة بجانب نموذج، أو قبل خطوة مهمة.',
              'A short note beside a form, or before a step that matters.',
            ),
            tone: tone,
          ),
      ],
    ),
  ),
  Demo(
    'FqPill',
    child: Wrap(
      spacing: FqSpacing.s2,
      runSpacing: FqSpacing.s2,
      children: <Widget>[
        for (final tone in FqTone.values) FqPill(label: tone.name, tone: tone),
      ],
    ),
  ),
  Demo(
    'FqSplitBar',
    child: Live<int>(
      -1,
      (selected, change) => FqSplitBar(
        parts: <FqSplitPart>[
          for (final (index, label, value, share, hue)
              in <(int, String, String, double, FqHue)>[
                (
                  0,
                  tr(context, 'النقل', 'Transport'),
                  '60%',
                  60,
                  FqHue.primary,
                ),
                (1, tr(context, 'الرواتب', 'Salaries'), '30%', 30, FqHue.info),
                (2, tr(context, 'أخرى', 'Other'), '10%', 10, FqHue.warning),
              ])
            FqSplitPart(
              label: label,
              value: value,
              share: share,
              hue: hue,
              selected: index == selected,
              onTap: () => change(index == selected ? -1 : index),
            ),
        ],
      ),
    ),
  ),
  Demo(
    'FqMeterRow',
    child: FqMeterRow(
      label: tr(context, 'هدف الشهر', "The month's goal"),
      value: '80%',
      share: 0.8,
      caption: tr(context, 'باقي أسبوع', 'One week left'),
      tone: FqTone.success,
    ),
  ),
  const Demo(
    'FqBadgedIcon',
    child: Row(
      spacing: FqSpacing.s6,
      children: <Widget>[
        FqBadgedIcon(icon: Icons.inbox_outlined, count: 3),
        FqBadgedIcon(icon: Icons.notifications_outlined, count: 250),
      ],
    ),
  ),
];
