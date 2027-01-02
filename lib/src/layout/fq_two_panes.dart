import 'package:material_ui/material_ui.dart';

import '../theme/fq_tokens.dart';

/// Two parts of a page that share the whole width of a wide window, and stand
/// one above the other on a narrow one. What is typed in them stays when the
/// window is resized.
class FqTwoPanes extends StatefulWidget {
  /// [start] and [end], beside each other where there is room.
  const FqTwoPanes({
    required this.start,
    required this.end,
    this.startFlex = 1,
    this.endFlex = 1,
    this.gap = FqSpacing.s4,
    super.key,
  });

  /// First: above, on a narrow window.
  final Widget start;

  /// Second: below, on a narrow window.
  final Widget end;

  /// The share of the width that [start] takes.
  final int startFlex;

  /// The share of the width that [end] takes.
  final int endFlex;

  /// The room between the two when one is above the other.
  final double gap;

  /// The narrowest room that holds both side by side.
  static const double besideFrom = 760;

  @override
  State<FqTwoPanes> createState() => _FqTwoPanesState();
}

class _FqTwoPanesState extends State<FqTwoPanes> {
  /// Each pane moves whole between the row and the column.
  final GlobalKey _start = GlobalKey();
  final GlobalKey _end = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final start = KeyedSubtree(key: _start, child: widget.start);
    final end = KeyedSubtree(key: _end, child: widget.end);
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth < FqTwoPanes.besideFrom
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                start,
                SizedBox(height: widget.gap),
                end,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: widget.startFlex, child: start),
                const SizedBox(width: FqSpacing.s6),
                Expanded(flex: widget.endFlex, child: end),
              ],
            ),
    );
  }
}
