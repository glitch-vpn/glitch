// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

void main() {
  test('a pinned engine offers its own names', () {
    expect(
      tlsFingerprintChoices(EngineMode.xray),
      fingerprintNames(VpnEngine.xray),
    );
    expect(
      tlsFingerprintChoices(EngineMode.mihomo),
      fingerprintNames(VpnEngine.mihomo),
    );
  });

  test('Auto offers only the names both engines list', () {
    final auto = tlsFingerprintChoices(EngineMode.auto);

    expect(auto, contains('chrome'));
    expect(auto, isNot(contains('chrome120')));
    expect(auto, isNot(contains('unsafe')));
    for (final name in auto) {
      expect(fingerprintNames(VpnEngine.xray), contains(name));
      expect(fingerprintNames(VpnEngine.mihomo), contains(name));
    }
  });

  test('a stored name the engine does not list reads as the server\'s own', () {
    expect(tlsFingerprintInForce(EngineMode.auto, 'unsafe'), isNull);
    expect(tlsFingerprintInForce(EngineMode.xray, 'unsafe'), 'unsafe');
    expect(tlsFingerprintInForce(EngineMode.xray, null), isNull);
  });
}
