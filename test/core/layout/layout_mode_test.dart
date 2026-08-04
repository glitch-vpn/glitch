import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/layout_mode.dart';

void main() {
  test('picks the mode from width alone', () {
    expect(LayoutMode.forWidth(320), LayoutMode.compact);
    expect(LayoutMode.forWidth(599.9), LayoutMode.compact);
    expect(LayoutMode.forWidth(600), LayoutMode.medium);
    expect(LayoutMode.forWidth(899.9), LayoutMode.medium);
    expect(LayoutMode.forWidth(900), LayoutMode.expanded);
    expect(LayoutMode.forWidth(1440), LayoutMode.expanded);
  });

  test('only compact hides the rail, only expanded splits into columns', () {
    expect(LayoutMode.compact.hasRail, isFalse);
    expect(LayoutMode.medium.hasRail, isTrue);
    expect(LayoutMode.expanded.hasRail, isTrue);

    expect(LayoutMode.compact.hasTwoColumns, isFalse);
    expect(LayoutMode.medium.hasTwoColumns, isFalse);
    expect(LayoutMode.expanded.hasTwoColumns, isTrue);
  });
}
