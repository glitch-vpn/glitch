// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fake_windows_service_presence.dart';
import '../../support/results.dart';

void main() {
  void coreWith(String features) {
    GlitchVpnCore.debugCapabilitiesJsonProvider =
        () async => '{"engines":["xray"],"features":[$features]}';
    GlitchVpnCore.debugResetCapabilitiesCache();
  }

  setUp(() => coreWith('"fetchPass"'));

  tearDown(() {
    GlitchVpnCore.debugCapabilitiesJsonProvider = null;
    GlitchVpnCore.debugResetCapabilitiesCache();
    GlitchVpnCore.debugOpenFetchPassJsonProvider = null;
  });

  Future<Result<FetchPass, FetchPassFailure>> open(
    VpnService service, {
    bool Function() cancelled = _never,
  }) => service.openFetchPass('panel.example.com', 443, cancelled: cancelled);

  test('a pass is opened for the host and the port', () async {
    Object? request;
    GlitchVpnCore.debugOpenFetchPassJsonProvider = (json) async {
      request = jsonDecode(json);
      return '{"port":50123,"user":"pass-user","pass":"pass-secret"}';
    };

    final pass = valueOf(await open(VpnService()));

    expect(request, {'host': 'panel.example.com', 'port': 443});
    expect(pass.address, 'socks5://pass-user:pass-secret@127.0.0.1:50123');
  });

  test('a refusal says whether the address or the service was at '
      'fault', () async {
    for (final (error, failure) in [
      ('pathUnavailable', isA<FetchPassServiceNotRunning>()),
      ('listen: no port', isA<FetchPassUnavailable>()),
      ('the request needs a host and a port', isA<FetchPassAddressUnusable>()),
    ]) {
      GlitchVpnCore.debugOpenFetchPassJsonProvider =
          (_) async => jsonEncode({'error': error});

      expect(failureOf(await open(VpnService())), failure, reason: error);
    }
  });

  group('a stopped service', () {
    late FakeStartableServicePresence presence;
    late int asked;

    setUp(() {
      asked = 0;
      GlitchVpnCore.debugOpenFetchPassJsonProvider = (_) async {
        asked++;
        return presence.starts == 0
            ? '{"error":"pathUnavailable"}'
            : '{"port":50123,"user":"pass-user","pass":"pass-secret"}';
      };
    });

    VpnService service() => VpnService(
      installedServicePresence: presence,
      serviceStartTimeout: const Duration(milliseconds: 50),
    );

    test('is started, and the pass opened', () async {
      presence = FakeStartableServicePresence();

      expect(valueOf(await open(service())).port, 50123);
      expect(presence.starts, 1);
    });

    test('that does not start is not running', () async {
      presence = FakeStartableServicePresence(startAnswer: Completer<bool>());

      expect(
        failureOf(await open(service())),
        isA<FetchPassServiceNotRunning>(),
      );
      expect(asked, 1);
    });

    test('opens nothing once nobody waits for it', () async {
      final start = Completer<bool>();
      presence = FakeStartableServicePresence(startAnswer: start);
      var cancelled = false;
      final opening = open(service(), cancelled: () => cancelled);
      await pumpEventQueue();
      cancelled = true;
      start.complete(true);

      expect(failureOf(await opening), isA<FetchPassServiceNotRunning>());
      expect(asked, 1);

      await open(service(), cancelled: () => true);
      expect(presence.starts, 1);
    });
  });

  test('a core without passes says so and is not asked for one', () async {
    coreWith('');
    var asked = false;
    GlitchVpnCore.debugOpenFetchPassJsonProvider = (_) async {
      asked = true;
      return '{}';
    };

    expect(await VpnService().fetchPassSupported(), isFalse);
    expect(failureOf(await open(VpnService())), isA<FetchPassUnavailable>());
    expect(asked, isFalse);
  });
}

bool _never() => false;
