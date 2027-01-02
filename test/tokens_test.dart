import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  test('size classes change at 600 and 1200', () {
    expect(FqSizeClass.fromWidth(599.9), FqSizeClass.compact);
    expect(FqSizeClass.fromWidth(600), FqSizeClass.medium);
    expect(FqSizeClass.fromWidth(1199.9), FqSizeClass.medium);
    expect(FqSizeClass.fromWidth(1200), FqSizeClass.large);
  });

  test('each test screen has its class and padding', () {
    expect(
      <(FqSizeClass, double)>[
        for (final size in viewports)
          (
            FqSizeClass.fromWidthOf(size),
            FqSizeClass.fromWidthOf(size).screenPadding,
          ),
      ],
      <(FqSizeClass, double)>[
        (FqSizeClass.compact, 16),
        (FqSizeClass.compact, 16),
        (FqSizeClass.compact, 16),
        (FqSizeClass.medium, 24),
        (FqSizeClass.large, 32),
        (FqSizeClass.large, 32),
      ],
    );
  });

  test('spaces and radii ascend', () {
    for (final scale in const <List<double>>[
      <double>[
        FqSpacing.s0_5,
        FqSpacing.s1,
        FqSpacing.s2,
        FqSpacing.s3,
        FqSpacing.s4,
        FqSpacing.s5,
        FqSpacing.s6,
        FqSpacing.s8,
        FqSpacing.s12,
      ],
      <double>[
        FqRadii.xs,
        FqRadii.sm,
        FqRadii.md,
        FqRadii.lg,
        FqRadii.xl,
        FqRadii.pill,
      ],
    ]) {
      for (var i = 1; i < scale.length; i += 1) {
        expect(scale[i], greaterThan(scale[i - 1]));
      }
    }
  });
}
