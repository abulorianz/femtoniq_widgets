import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> layoutDemos(BuildContext context) {
  Widget box(String text) => FqInfoBox(text: text);
  final short = tr(context, 'قسم قصير.', 'A short part.');
  final long = tr(
    context,
    'قسم أطول، يأخذ أكثر من سطر حتى يتبين كيف تتوزع الأقسام.',
    'A longer part, which takes more than one line to show how parts are shared.',
  );
  return <Demo>[
    Demo(
      'FqAppShell, FqStandardPage, FqPageHeader',
      child: Text(
        tr(
          context,
          'هي إطار هذا المثال. غيّر عرض النافذة: شريط سفلي، ثم شريط جانبي، '
              'ثم قائمة كاملة.',
          'They are the frame of this example. Change the width of the window: '
              'a bar below, then a rail, then a full menu.',
        ),
      ),
    ),
    Demo(
      'FqTwoPanes',
      child: FqTwoPanes(start: box(long), end: box(short)),
    ),
    Demo(
      'FqFlow',
      child: FqFlow(
        children: <Widget>[
          box(long),
          const SizedBox(height: FqFlow.blockGap),
          box(short),
          const SizedBox(height: FqFlow.blockGap),
          box(short),
        ],
      ),
    ),
    Demo(
      'FqFormColumns',
      child: FqFormColumns(
        groups: <List<Widget>>[
          for (final label in <String>[
            tr(context, 'الاسم', 'Name'),
            tr(context, 'المدينة', 'City'),
            tr(context, 'الشارع', 'Street'),
          ])
            <Widget>[
              FqField(label: label, onChanged: (_) {}),
              const SizedBox(height: FqSpacing.s3),
            ],
        ],
      ),
    ),
    Demo(
      'FqEndRow',
      child: FqEndRow(
        gap: FqSpacing.s3,
        runGap: FqSpacing.s2,
        content: Text(tr(context, 'المجموع', 'Total')),
        end: const Text('1,250,000,000 IQD'),
      ),
    ),
    Demo(
      'FqTileGrid, FqPlaceTile',
      child: Live<int>(
        0,
        (selected, change) => FqTileGrid(
          children: <Widget>[
            for (final (index, icon) in <IconData>[
              Icons.receipt_long_outlined,
              Icons.people_outline,
              Icons.insert_chart_outlined,
              Icons.settings_outlined,
            ].indexed)
              FqPlaceTile(
                label: tr(context, 'مكان ${index + 1}', 'Place ${index + 1}'),
                icon: icon,
                badge: index * 2,
                selected: index == selected,
                onTap: () => change(index),
              ),
          ],
        ),
      ),
    ),
    Demo(
      'FqBalancedText',
      child: FqBalancedText(
        tr(
          context,
          'أسطر هذا النص متقاربة في الطول، فلا تبقى كلمة وحيدة في آخره.',
          'The lines of this text are about as long as each other, so no word '
              'is left alone at its end.',
        ),
        textAlign: TextAlign.center,
      ),
    ),
  ];
}
