import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> listDemos(BuildContext context) => <Demo>[
  Demo(
    'FqListHeader',
    child: Live<bool>(
      true,
      (isOpenOnly, change) => FqListHeader(
        countLabel: tr(context, '3 طلبات', '3 orders'),
        filters: <Widget>[
          if (isOpenOnly)
            FqFilterChip(
              label: tr(context, 'مفتوحة', 'Open'),
              selected: true,
              onSelected: change,
              onDeleted: () => change(false),
              deleteTooltip: tr(context, 'إزالة', 'Remove'),
            ),
        ],
        clearLabel: tr(context, 'مسح', 'Clear'),
        onClearAll: () => change(false),
      ),
    ),
  ),
  Demo(
    'FqListItem, FqListContent, FqListTrailing',
    child: Spaced(
      children: <Widget>[
        FqListItem(
          leading: FqAvatar.text(tr(context, 'زينب علي', 'Zainab Ali')),
          content: FqListContent(
            title: tr(context, 'زينب علي', 'Zainab Ali'),
            subtitle: tr(context, 'اسحب الصف لليمين واليسار', 'Swipe this row'),
          ),
          trailing: FqListTrailing(
            headline: '125,000',
            subHeadline: tr(context, 'اليوم', 'Today'),
          ),
          swipe: FqSwipeActions(
            key: const ValueKey<String>('zainab'),
            start: FqSwipeAction(
              label: tr(context, 'تعديل', 'Edit'),
              icon: Icons.edit_outlined,
              onTriggered: () =>
                  FqSnack.show(context, message: tr(context, 'تعديل', 'Edit')),
            ),
            end: FqSwipeAction(
              label: tr(context, 'حذف', 'Delete'),
              icon: Icons.delete_outline,
              tone: FqTone.danger,
              onTriggered: () => FqSnack.error(
                context,
                tr(
                  context,
                  'الصف يبقى حتى يحذفه التطبيق.',
                  'The row stays until the app drops it.',
                ),
              ),
            ),
          ),
          onTap: () {},
        ),
        FqListItem(
          leading: const FqAvatar.icon(
            Icons.local_shipping_outlined,
            hue: FqHue.warning,
          ),
          content: FqListContent(
            title: tr(context, 'طلب في الطريق', 'An order on its way'),
            note: tr(context, 'متأخر يومًا', 'A day late'),
            noteColor: FqColors.of(context).dangerInk,
          ),
          trailing: const FqListTrailing(headline: '1,250,000,000 IQD'),
          onTap: () {},
        ),
        FqListItem(
          leading: const FqAvatar.icon(
            Icons.inventory_2_outlined,
            archived: true,
          ),
          content: FqListContent(
            title: tr(context, 'طلب قديم', 'An old order'),
            archivedLabel: tr(context, 'مؤرشف', 'Archived'),
          ),
          archived: true,
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'FqSettingsGroup, FqSettingsRow',
    child: FqSettingsGroup(
      title: tr(context, 'عام', 'General'),
      children: <Widget>[
        FqSettingsRow(
          icon: Icons.language,
          label: tr(context, 'اللغة', 'Language'),
          value: tr(context, 'العربية', 'English'),
          onTap: () {},
        ),
        FqSettingsRow(
          icon: Icons.lock_outline,
          label: tr(context, 'الرمز السري', 'Passcode'),
          onTap: () {},
        ),
      ],
    ),
  ),
  Demo(
    'FqAvatar',
    child: Wrap(
      spacing: FqSpacing.s3,
      runSpacing: FqSpacing.s3,
      children: <Widget>[
        for (final hue in FqHue.values)
          FqAvatar.text(tr(context, 'علي حسين', 'Ali Hussein'), hue: hue),
      ],
    ),
  ),
];
