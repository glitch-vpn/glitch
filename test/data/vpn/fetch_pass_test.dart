// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fake_windows_service_presence.dart';

void main() {
  late FakeStartableServicePresence presence;
  late List<Object?> requests;

  setUp(() {
    requests = [];
    presence = FakeStartableServicePresence();
    GlitchVpnCore.debugCapabilitiesJsonProvider =
        () async => '{"engines":["xray"],"features":["fetchPass"]}';
    GlitchVpnCore.debugResetCapabilitiesCache();
    // The service is there from the second time it is asked.
    GlitchVpnCore.debugOpenFetchPassJsonProvider = (json) async {
      requests.add(jsonDecode(json));
      return requests.length == 1
          ? '{"error":"pathUnavailable"}'
          : '{"port":50123,"user":"pass-user","pass":"pass-secret"}';
    };
  });

  tearDown(() {
    GlitchVpnCore.debugCapabilitiesJsonProvider = null;
    GlitchVpnCore.debugResetCapabilitiesCache();
    GlitchVpnCore.debugOpenFetchPassJsonProvider = null;
  });

  Future<FetchPass> open() => VpnService(
    installedServicePresence: presence,
    serviceStartTimeout: const Duration(milliseconds: 50),
  ).openFetchPass('panel.example.com', 443, servers: const ['9.9.9.9']);

  test('a stopped service is started, and the pass opened', () async {
    expect((await open()).port, 50123);
    expect(presence.starts, 1);
    expect(requests.last, {
      'host': 'panel.example.com',
      'port': 443,
      'servers': ['9.9.9.9'],
    });
  });

  test('a service that does not start is told by its code', () async {
    presence = FakeStartableServicePresence(startAnswer: Completer<bool>());

    await expectLater(
      open(),
      throwsA(
        isA<PlatformException>().having(
          (error) => error.code,
          'code',
          'FETCH_PASS_NO_SERVICE',
        ),
      ),
    );
    expect(requests, hasLength(1));
  });
}
