import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shakes [child] sideways once each time [trigger] grows, so that a wrong code is
/// felt before it is read. It stays still where the system asks for less motion; the
/// field's own message always says what is wrong.
class FqShake extends StatefulWidget {
  /// Shakes [child] with [trigger].
  const FqShake({required this.trigger, required this.child, super.key});

  /// Grows with each failure; 0 while nothing is wrong.
  final int trigger;

  /// What is shaken.
  final Widget child;

  @override
  State<FqShake> createState() => _FqShakeState();
}

class _FqShakeState extends State<FqShake> with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 420);
  static const double _reach = 10;
  static const int _swings = 3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  @override
  void didUpdateWidget(FqShake old) {
    super.didUpdateWidget(old);
    if (widget.trigger <= old.trigger) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final t = _controller.value;
      final swing = math.sin(t * math.pi * 2 * _swings);
      return Transform.translate(
        offset: Offset(
          _controller.isAnimating ? swing * (1 - t) * _reach : 0,
          0,
        ),
        child: child,
      );
    },
  );
}
