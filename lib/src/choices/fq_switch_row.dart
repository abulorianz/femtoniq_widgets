import 'package:material_ui/material_ui.dart';

import '../theme/fq_colors.dart';
import '../theme/fq_tokens.dart';

/// A setting that is on or off, on a row of its own.
class FqSwitchRow extends StatelessWidget {
  /// A setting that says [label].
  const FqSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.info,
    super.key,
  });

  /// The name of the setting.
  final String label;

  /// Whether it is on.
  final bool value;

  /// Told the new state.
  final ValueChanged<bool> onChanged;

  /// Explains the switch behind a mark beside the label ([FqInfoTip]).
  final String? info;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: FqSizes.touchMin),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  if (info case final info?) FqInfoTip(message: info),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// A mark that shows [message] when it is tapped, or pointed at with a mouse.
class FqInfoTip extends StatelessWidget {
  /// A mark for [message].
  const FqInfoTip({required this.message, super.key});

  /// What is explained.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 10),
      preferBelow: false,
      child: SizedBox.square(
        dimension: FqSizes.touchMin,
        child: Icon(
          Icons.info_outline_rounded,
          size: 20,
          color: FqColors.of(context).muted,
        ),
      ),
    );
  }
}
