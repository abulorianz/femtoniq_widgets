import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../demo.dart';
import '../settings.dart';

List<Demo> dialogDemos(BuildContext context) {
  /// A button that opens something and says what came back.
  Demo opens(String name, String label, Future<Object?> Function() open) =>
      Demo(
        name,
        child: FqButton(
          label: label,
          variant: FqButtonVariant.outlined,
          expand: true,
          onPressed: () async {
            final answer = await open();
            if (!context.mounted) return;
            FqSnack.show(
              context,
              message: tr(context, 'الجواب: $answer', 'The answer: $answer'),
            );
          },
        ),
      );
  final cancel = tr(context, 'إلغاء', 'Cancel');
  final close = tr(context, 'إغلاق', 'Close');
  return <Demo>[
    opens(
      'FqDialogs.confirm',
      tr(context, 'حذف طلب', 'Delete an order'),
      () => FqDialogs.confirm(
        context,
        title: tr(context, 'حذف الطلب؟', 'Delete the order?'),
        message: tr(
          context,
          'لا يمكن إرجاعه بعد الحذف.',
          'It cannot be brought back.',
        ),
        confirmLabel: tr(context, 'حذف', 'Delete'),
        cancelLabel: cancel,
        tone: FqTone.danger,
      ),
    ),
    opens(
      'FqDialogs.choose',
      tr(context, 'سؤال بأكثر من طريق', 'A question with a few ways on'),
      () => FqDialogs.choose<String>(
        context,
        title: tr(context, 'لم يصل الدفع', 'The payment did not arrive'),
        message: tr(context, 'ماذا نفعل؟', 'What shall we do?'),
        choices: <FqChoice<String>>[
          FqChoice<String>(
            label: tr(context, 'إعادة المحاولة', 'Try again'),
            value: 'retry',
            icon: Icons.refresh_rounded,
          ),
          FqChoice<String>(
            label: tr(context, 'الدفع نقدًا', 'Pay in cash'),
            value: 'cash',
          ),
        ],
        closeLabel: close,
      ),
    ),
    opens(
      'FqDialogs.textInput',
      tr(context, 'طلب نص', 'Ask for a text'),
      () => FqDialogs.textInput(
        context,
        title: tr(context, 'سبب التغيير', 'Why the change?'),
        fieldLabel: tr(context, 'السبب', 'Reason'),
        confirmLabel: tr(context, 'حفظ', 'Save'),
        cancelLabel: cancel,
        requiredMessage: tr(context, 'اكتب السبب.', 'Write the reason.'),
        maxLength: 80,
        maxLines: 3,
      ),
    ),
    opens(
      'FqDialogs.secret',
      tr(context, 'طلب رمز سري', 'Ask for a passcode'),
      () async {
        final answer = await FqDialogs.secret(
          context,
          title: tr(context, 'تأكيد', 'Confirm'),
          message: tr(context, 'اكتب رمزك.', 'Type your passcode.'),
          fieldLabel: tr(context, 'الرمز', 'Passcode'),
          confirmLabel: tr(context, 'تأكيد', 'Confirm'),
          cancelLabel: cancel,
          alternativeLabel: tr(context, 'البصمة', 'Fingerprint'),
          alternativeIcon: Icons.fingerprint,
        );
        if (answer == null) return null;
        return answer.alternative ? 'alternative' : 'typed';
      },
    ),
    opens(
      'FqDialogs.pick',
      tr(context, 'اختيار من قائمة', 'Pick from a list'),
      () => FqDialogs.pick<int>(
        context,
        title: tr(context, 'اللون', 'Color'),
        choices: <FqChoice<int>>[
          FqChoice<int>(label: tr(context, 'أخضر', 'Green'), value: 1),
          FqChoice<int>(label: tr(context, 'أزرق', 'Blue'), value: 2),
        ],
        isSelected: (value) => value == 1,
      ),
    ),
    opens(
      'FqDialogs.actions',
      tr(context, 'أفعال بنتائجها', 'Actions with what they lead to'),
      () => FqDialogs.actions<String>(
        context,
        title: tr(context, 'ماذا وصل؟', 'What arrived?'),
        actions: <FqAction<String>>[
          FqAction<String>(
            label: tr(context, 'وصل كله', 'All of it'),
            note: tr(context, 'يُغلق الطلب.', 'The order is closed.'),
            value: 'all',
            icon: Icons.check_rounded,
          ),
          FqAction<String>(
            label: tr(context, 'لم يصل شيء', 'Nothing'),
            value: 'none',
            icon: Icons.block,
            tone: FqTone.danger,
          ),
        ],
      ),
    ),
    opens(
      'FqDialogs.copyLines',
      tr(context, 'قيم للنسخ', 'Values to copy'),
      () => FqDialogs.copyLines(
        context,
        title: tr(context, 'أضيف الحساب', 'The account is ready'),
        message: tr(context, 'تظهر مرة واحدة.', 'They are shown once.'),
        lines: <FqCopyLine>[
          FqCopyLine(
            label: tr(context, 'اسم المستخدم', 'User name'),
            value: 'user_1',
          ),
          FqCopyLine(label: tr(context, 'الرمز', 'Code'), value: '482915'),
        ],
        copyLabel: tr(context, 'نسخ', 'Copy'),
        copiedLabel: tr(context, 'نُسخ', 'Copied'),
        closeLabel: close,
        onCopy: (text) async {
          await Clipboard.setData(ClipboardData(text: text));
          return true;
        },
      ),
    ),
    opens(
      'FqDialogs.notice',
      tr(context, 'إبلاغ', 'Tell something'),
      () => FqDialogs.notice(
        context,
        title: tr(context, 'لا توجد صلاحية', 'Not allowed'),
        message: tr(
          context,
          'اطلبها من مدير الحساب.',
          'Ask the manager of the account.',
        ),
        closeLabel: close,
      ),
    ),
    Demo(
      'FqSnack',
      child: Wrap(
        spacing: FqSpacing.s2,
        runSpacing: FqSpacing.s2,
        children: <Widget>[
          for (final tone in FqTone.values)
            FqButton(
              label: tone.name,
              variant: FqButtonVariant.tonal,
              onPressed: () => FqSnack.show(
                context,
                message: tr(context, 'تم حفظ الطلب', 'The order was saved'),
                tone: tone,
                actionLabel: tr(context, 'تراجع', 'Undo'),
                onAction: () {},
              ),
            ),
        ],
      ),
    ),
  ];
}
