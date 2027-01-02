import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<(int, String)> _sizes(BuildContext context) => <(int, String)>[
  (1, tr(context, 'صغير', 'Small')),
  (2, tr(context, 'وسط', 'Medium')),
  (3, tr(context, 'كبير', 'Large')),
];

List<Demo> choiceDemos(BuildContext context) => <Demo>[
  Demo(
    'FqSegmented',
    child: Live<int>(
      2,
      (size, change) => FqSegmented<int>(
        label: tr(context, 'الحجم', 'Size'),
        options: _sizes(context),
        selected: size,
        helperText: tr(
          context,
          'تقف الخيارات تحت بعضها إذا ضاق المكان.',
          'The options stand one under the other where there is no room.',
        ),
        onChanged: change,
      ),
    ),
  ),
  Demo(
    'FqChoiceBar',
    child: Live<int>(
      1,
      (size, change) => FqChoiceBar<int>(
        options: _sizes(context),
        selected: size,
        onSelected: change,
      ),
    ),
  ),
  Demo(
    'FqChoiceTile',
    child: Live<int>(
      1,
      (size, change) => Column(
        children: <Widget>[
          for (final (value, label) in _sizes(context))
            FqChoiceTile(
              label: label,
              detail: tr(
                context,
                'يكفي ${value * 2} أشخاص',
                'Enough for ${value * 2}',
              ),
              selected: value == size,
              onTap: () => change(value),
            ),
        ],
      ),
    ),
  ),
  Demo(
    'FqFilterChip',
    child: Live<Set<int>>(
      const <int>{1},
      (sizes, change) => Wrap(
        spacing: FqSpacing.s2,
        children: <Widget>[
          for (final (value, label) in _sizes(context))
            FqFilterChip(
              label: label,
              selected: sizes.contains(value),
              onSelected: (on) => change(
                on ? <int>{...sizes, value} : sizes.difference(<int>{value}),
              ),
              onDeleted: sizes.contains(value)
                  ? () => change(sizes.difference(<int>{value}))
                  : null,
              deleteTooltip: tr(context, 'إزالة', 'Remove'),
            ),
        ],
      ),
    ),
  ),
  Demo(
    'FqFilterRow',
    child: Live<int?>(null, (size, change) {
      final sizes = _sizes(context);
      return FqFilterRow(
        title: tr(context, 'الحجم', 'Size'),
        value: size == null
            ? tr(context, 'الكل', 'All')
            : sizes.firstWhere((option) => option.$1 == size).$2,
        icon: Icons.straighten,
        active: size != null,
        onTap: () async {
          final picked = await FqDialogs.pick<int>(
            context,
            title: tr(context, 'الحجم', 'Size'),
            choices: <FqChoice<int>>[
              FqChoice<int>(label: tr(context, 'الكل', 'All'), value: 0),
              for (final (value, label) in sizes)
                FqChoice<int>(label: label, value: value),
            ],
            isSelected: (value) => value == (size ?? 0),
          );
          if (picked != null) change(picked == 0 ? null : picked);
        },
      );
    }),
  ),
  Demo(
    'FqSwitchCard',
    child: Live<bool>(
      true,
      (on, change) => FqSwitchCard(
        title: tr(context, 'نسخة كل ليلة', 'A copy every night'),
        subtitle: tr(context, 'في الثانية بعد منتصف الليل', 'At two at night'),
        icon: Icons.cloud_outlined,
        value: on,
        onChanged: change,
      ),
    ),
  ),
  Demo(
    'FqSwitchRow, FqInfoTip',
    child: Live<bool>(
      false,
      (on, change) => FqSwitchRow(
        label: tr(context, 'أرسل تذكيرًا', 'Send a reminder'),
        info: tr(
          context,
          'يصل التذكير قبل الموعد بيوم.',
          'The reminder arrives a day before.',
        ),
        value: on,
        onChanged: change,
      ),
    ),
  ),
];
