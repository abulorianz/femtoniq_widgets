import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one column on a phone, more as the window grows, no ceiling', () {
    int at(double w) => FqAdaptiveColumns.count(w, minCardWidth: 360);
    expect(at(360), 1);
    expect(at(390), 1);
    expect(at(732), 2);
    expect(at(1100), 2);
    expect(at(1120), 3);
    expect(at(1500), 4);
    expect(at(2600), 7);
  });

  test('a window with no room or no width still gives one column', () {
    expect(FqAdaptiveColumns.count(0, minCardWidth: 360), 1);
    expect(FqAdaptiveColumns.count(100, minCardWidth: 360), 1);
    expect(FqAdaptiveColumns.count(double.infinity, minCardWidth: 360), 1);
  });
}
