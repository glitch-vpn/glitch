// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_traffic_block_channel.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_vpn_service.dart' show testNotificationTexts;
import '../../support/fake_windows_service_presence.dart';
import '../../support/link_verdicts.dart';

class _CoreSpy extends Mock implements GlitchVpnCore {}

class _Build extends VpnService {
  _Build(
    WindowsServicePresenceSource? presence, {
    required super.core,
    super.isWindows,
    this.elevated = false,
  }) : super(
         installedServicePresence: presence,
         serviceStartTimeout: const Duration(milliseconds: 50),
         initializeCore: () async {},
       );

  @override
  Future<Set<VpnEngine>> availableEngines() async => const {VpnEngine.xray};

  final bool elevated;

  @override
  Future<bool> isAdministrator() async => elevated;
}

void main() {
  late _CoreSpy core;
  late List<bool> elevationAllowed;

  setUpAll(() {
    registerFallbackValue(VpnEngine.mihomo);
    registerFallbackValue(testNotificationTexts);
  });

  setUp(() {
    core = _CoreSpy();
    elevationAllowed = [];
    when(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        balancerStrategy: any(named: 'balancerStrategy'),
        fingerprint: any(named: 'fingerprint'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    ).thenAnswer((call) async {
      elevationAllowed.add(call.namedArguments[#allowElevation]! as bool);
    });
    GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
      (link, _) => defaultStubVerdict(link),
    );
  });

  tearDown(() {
    GlitchVpnCore.debugCheckLinksJsonProvider = null;
  });

  final oneServer = ParsedServer(
    rawLink: 'vless://uuid@vless.example.com:443?security=tls',
    protocol: ServerProtocol.vless,
    name: 'vless',
    host: 'vless.example.com',
    port: 443,
  );

  Future<Result<void, ConnectFailure>> connect(
    VpnService service, {
    bool allowElevation = true,
    bool enablesService = false,
  }) => service.connect(
    notification: testNotificationTexts,
    servers: [oneServer],
    allowElevation: allowElevation,
    enablesService: enablesService,
  );

  group('an installed copy with its service stopped', () {
    test('starts it and connects with no administrator prompt', () async {
      final presence = FakeStartableServicePresence();
      final result = await connect(_Build(presence, core: core));

      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(presence.starts, 1);
      expect(elevationAllowed, [false]);
    });

    test('says the service is not running when the start is refused', () async {
      final presence = FakeStartableServicePresence(
        startAnswer: Completer<bool>()..complete(false),
      );
      final result = await connect(_Build(presence, core: core));

      expect(result, isA<Err<void, ConnectFailure>>());
      expect(
        (result as Err<void, ConnectFailure>).failure,
        isA<ServiceNotRunning>(),
      );
      expect(elevationAllowed, isEmpty);
    });

    test('says so when the service does not come up in time', () async {
      final presence = FakeStartableServicePresence(startAnswer: Completer());
      final result = await connect(_Build(presence, core: core));

      expect(
        (result as Err<void, ConnectFailure>).failure,
        isA<ServiceNotRunning>(),
      );
      expect(elevationAllowed, isEmpty);
    });

    for (final started in [true, false]) {
      test('leaves nothing running when cancelled while it starts, '
          'started: $started', () async {
        final answer = Completer<bool>();
        final presence = FakeStartableServicePresence(startAnswer: answer);
        final service = _Build(presence, core: core);
        when(() => core.disconnect()).thenAnswer((_) async {});

        final connecting = connect(service);
        await pumpEventQueue();
        expect(presence.starts, 1);
        await service.disconnect();
        answer.complete(started);

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        expect(elevationAllowed, isEmpty);
      });
    }

    test('starts nothing when the connect may not raise a prompt', () async {
      final presence = FakeStartableServicePresence();
      final result = await connect(
        _Build(presence, core: core),
        allowElevation: false,
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(presence.starts, 0);
      expect(elevationAllowed, [false]);
    });
  });

  group('an installed copy with its service disabled', () {
    test('a press enables it, starts it and connects', () async {
      final presence = FakeStartableServicePresence(
        enableAnswer: Completer()..complete(true),
      );
      final result = await connect(
        _Build(presence, core: core),
        enablesService: true,
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(presence.enableRequests, 1);
      expect(presence.starts, 2);
      expect(elevationAllowed, [false]);
    });

    for (final (reason, pressed, requests) in [
      ('a press that is declined', true, 1),
      ('a start nobody pressed for', false, 0),
    ]) {
      test('$reason says the service is not running', () async {
        final presence = FakeStartableServicePresence(
          enableAnswer: Completer()..complete(false),
        );
        final result = await connect(
          _Build(presence, core: core),
          enablesService: pressed,
        );

        expect(
          (result as Err<void, ConnectFailure>).failure,
          isA<ServiceNotRunning>(),
        );
        expect(presence.enableRequests, requests);
        expect(presence.starts, 1);
        expect(elevationAllowed, isEmpty);
      });
    }

    test('a press after a cancelled one waits for the question that '
        'stands', () async {
      final answer = Completer<bool>();
      final presence = FakeStartableServicePresence(enableAnswer: answer);
      final service = _Build(presence, core: core);
      when(() => core.disconnect()).thenAnswer((_) async {});

      final cancelled = connect(service, enablesService: true);
      await pumpEventQueue();
      await service.disconnect();
      final pressedAgain = connect(service, enablesService: true);
      await pumpEventQueue();
      expect(presence.enableRequests, 1);
      expect(elevationAllowed, isEmpty);
      answer.complete(true);

      expect(await cancelled, isA<Ok<void, ConnectFailure>>());
      expect(await pressedAgain, isA<Ok<void, ConnectFailure>>());
      expect(elevationAllowed, [false]);
    });

    test('a press after a declined one asks again', () async {
      final presence = FakeStartableServicePresence(
        enableAnswer: Completer()..complete(false),
      );
      final service = _Build(presence, core: core);
      await connect(service, enablesService: true);
      await connect(service, enablesService: true);

      expect(presence.enableRequests, 2);
    });

    test('a Disconnect while Windows asks starts nothing', () async {
      final answer = Completer<bool>();
      final presence = FakeStartableServicePresence(enableAnswer: answer);
      final service = _Build(presence, core: core);
      when(() => core.disconnect()).thenAnswer((_) async {});

      final connecting = connect(service, enablesService: true);
      await pumpEventQueue();
      expect(presence.enableRequests, 1);
      await service.disconnect();
      answer.complete(true);

      expect(await connecting, isA<Ok<void, ConnectFailure>>());
      expect(presence.starts, 1);
      expect(elevationAllowed, isEmpty);
    });
  });

  test('only a copy with no service needs the administrator', () async {
    Future<bool> needs(WindowsServicePresenceSource? presence) =>
        _Build(
          presence,
          core: core,
          isWindows: true,
        ).connectNeedsAdministrator();

    expect(await needs(null), isTrue);
    expect(await needs(FakeStartableServicePresence()), isFalse);
    expect(
      await _Build(
        null,
        core: core,
        isWindows: true,
        elevated: true,
      ).connectNeedsAdministrator(),
      isFalse,
    );
  });

  group('a stopped service whose block holds', () {
    late StreamController<TrafficBlockEvent> reports;
    setUp(() {
      reports = StreamController.broadcast(sync: true);
      addTearDown(reports.close);
      when(() => core.onTrafficBlockChanged).thenAnswer((_) => reports.stream);
    });

    test('is started, and its word on the block waited for', () async {
      final presence = FakeStartableServicePresence();
      var done = false;
      final starting =
          _Build(presence, core: core).startServiceBehindBlock()
            ..whenComplete(() => done = true).ignore();
      await pumpEventQueue();
      expect(presence.starts, 1);
      expect(done, isFalse);

      reports.add(TrafficBlockEvent.tryParse('{"on":true,"linkRelay":true}')!);
      await starting;
    });

    test('is not waited for when it does not start', () async {
      final presence = FakeStartableServicePresence(
        startAnswer: Completer()..complete(false),
      );
      await _Build(presence, core: core).startServiceBehindBlock();
      expect(reports.hasListener, isFalse);
    });
  });

  test('a running service is used with no prompt', () async {
    await connect(
      _Build(
        const FakeWindowsServicePresence(WindowsServicePresence.running),
        core: core,
      ),
    );

    expect(elevationAllowed, [false]);
  });

  test('an absent service keeps the prompt of the plugin', () async {
    await connect(
      _Build(
        const FakeWindowsServicePresence(WindowsServicePresence.absent),
        core: core,
      ),
    );

    expect(elevationAllowed, [true]);
  });

  test('a debug build, which has no presence source, keeps it too', () async {
    await connect(_Build(null, core: core));

    expect(elevationAllowed, [true]);
  });
}
