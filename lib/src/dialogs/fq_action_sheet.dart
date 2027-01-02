import 'package:material_ui/material_ui.dart';

import '../choices/fq_action_tile.dart';
import '../theme/fq_tokens.dart';

/// What `FqDialogs.actions` shows: each way with what it leads to.
class FqActionList<T> extends StatelessWidget {
  /// A list of [actions].
  const FqActionList({required this.actions, this.message, super.key});

  /// The ways on, one under the other.
  final List<FqAction<T>> actions;

  /// Shown above them.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: FqSpacing.s4),
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        for (final (index, action) in actions.indexed) ...<Widget>[
          if (index > 0) const SizedBox(height: FqSpacing.s2),
          FqActionTile(
            label: action.label,
            note: action.note,
            icon: action.icon,
            tone: action.tone,
            onTap: () => Navigator.of(context).pop(action.value),
          ),
        ],
      ],
    );
  }
}
