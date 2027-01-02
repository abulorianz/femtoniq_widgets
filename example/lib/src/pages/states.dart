import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> stateDemos(BuildContext context) => <Demo>[
  const Demo(
    'FqShimmer, FqSkeletonBlock',
    child: FqShimmer(
      child: Spaced(
        children: <Widget>[
          FqSkeletonBlock(height: 24),
          FqSkeletonBlock(height: 72, radius: FqRadii.lgAll),
          FqSkeletonBlock(height: 72, radius: FqRadii.lgAll),
        ],
      ),
    ),
  ),
  Demo(
    'FqEmptyView',
    child: FqEmptyView(
      icon: Icons.inbox_outlined,
      title: tr(context, 'لا توجد طلبات', 'No orders yet'),
      message: tr(
        context,
        'أضف أول طلب حتى يظهر هنا.',
        'Add the first order to see it here.',
      ),
      actionLabel: tr(context, 'إضافة طلب', 'Add an order'),
      onAction: () {},
    ),
  ),
  Demo(
    'FqErrorView',
    child: FqErrorView(
      title: tr(context, 'تعذّر التحميل', 'It did not load'),
      message: tr(
        context,
        'تأكد من الاتصال ثم أعد المحاولة.',
        'Check the connection, then try again.',
      ),
      retryLabel: tr(context, 'إعادة المحاولة', 'Try again'),
      onRetry: () {},
    ),
  ),
];
