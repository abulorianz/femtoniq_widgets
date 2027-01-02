import 'package:material_ui/material_ui.dart';

import '../theme/fq_tokens.dart';
import 'fq_adaptive_columns.dart';

/// A form over the whole width there is: its [groups] side by side, as many as fit at
/// [minColumnWidth], and one under the other on a phone. With fewer columns than
/// groups, the first groups share the first column. The tab key goes down a column
/// before the next one, and what is typed stays when the window is resized.
class FqFormColumns extends StatefulWidget {
  /// Lays [groups] out.
  const FqFormColumns({
    required this.groups,
    this.minColumnWidth = 360,
    super.key,
  });

  /// What belongs together, in the order it is filled in.
  final List<List<Widget>> groups;

  /// The narrowest a column gets before one is dropped.
  final double minColumnWidth;

  @override
  State<FqFormColumns> createState() => _FqFormColumnsState();
}

class _FqFormColumnsState extends State<FqFormColumns> {
  /// One for each group, so its fields move with it to another column.
  final List<GlobalKey> _keys = <GlobalKey>[];

  Widget _group(int at) => KeyedSubtree(
    key: _keys[at],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widget.groups[at],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final groups = widget.groups.length;
    if (groups == 0) return const SizedBox.shrink();
    while (_keys.length < groups) {
      _keys.add(GlobalKey());
    }
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit = FqAdaptiveColumns.count(
            constraints.maxWidth,
            minCardWidth: widget.minColumnWidth,
            gap: FqSpacing.s4,
          );
          final columns = fit < groups ? fit : groups;
          final shared = groups - columns + 1;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (var at = 0; at < shared; at++) _group(at),
                  ],
                ),
              ),
              for (var at = shared; at < groups; at++) ...<Widget>[
                const SizedBox(width: FqSpacing.s4),
                Expanded(child: _group(at)),
              ],
            ],
          );
        },
      ),
    );
  }
}
