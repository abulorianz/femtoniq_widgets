import 'dart:math' as math;

import '../theme/fq_tokens.dart';

/// How many cards fit across the room there is, with no fixed ceiling.
///
/// A card is never narrower than `minCardWidth` and, since the columns are counted
/// with a floor, never wider than about twice it: the width left over is shared by
/// the cards, so no dead strip is left at the side.
abstract final class FqAdaptiveColumns {
  /// The columns that fit in [width], at least one.
  static int count(
    double width, {
    required double minCardWidth,
    double gap = FqSpacing.s3,
  }) {
    if (!width.isFinite || width <= 0 || minCardWidth <= 0) return 1;
    return math.max(1, ((width + gap) / (minCardWidth + gap)).floor());
  }
}
