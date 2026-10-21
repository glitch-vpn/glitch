// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Conformance with docs/providers/devices.md in glitch-vpn/docs, section by
// section. Group names are the page's headings and test names quote or
// paraphrase its sentences. subscription_conformance_test.dart and
// subscription_page_conformance_test.dart already hold x-hwid on and off, its
// UUID shape, a subscription failing to switch it on and the headers beyond
// the documented ones; this file holds what the page says in full, for every
// kind of request the client makes.
//
// The page is the specification: a test the app fails keeps asserting the page
// and is skipped with the card that tracks the difference.
//
// Not held at the data layer, and where it is held instead:
// - That the switch is in settings and that the settings screen cannot turn
//   server-side limits off: the interface (B-0123). The stored switch and what
//   it does to the request are held here.
// - «Device limits» is advice to providers about their own counting: allow
//   headroom after a reinstall, expire the oldest identifier, count an absent
//   identifier as one anonymous device, never refuse to serve one. What the
//   client does to make that advice necessary, a new identifier on reinstall
//   and nothing sent on opt-out, is held here.
// - That no client computes the same value and that nothing links the
//   identifier to a person: a property of a random value, held here as
//   distinct mints, and of the absence of any hardware read, which no test
//   can show; the code reads none (`mintHwid`).

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

import '../support/results.dart';
import '../support/scripted_server.dart';
import '../support/subscription_harness.dart';

const _vless =
    'vless://11111111-1111-1111-1111-111111111111@one.example.com:443#One';

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  final harness = SubscriptionHarness();

  Future<void> serve(
    int id,
    String body, {
    Map<String, String> headers = const {},
  }) async {
    harness.server.script(ScriptedResponse.text(200, body, headers: headers));
    valueOf(await harness.refresher().refresh(id));
  }

  List<String?> hwidsSent(ScriptedServer server) => [
    for (final request in server.requests) request.header('x-hwid'),
  ];

  /// A 200 naming a fallback address, a 304, and a failed fetch answered by
  /// the fallback.
  Future<ScriptedServer> everyKindOfRequest(int id) async {
    final fallback = await harness.extraServer();

    await serve(
      id,
      _vless,
      headers: {'etag': '"v1"', 'fallback-url': fallback.url().toString()},
    );
    harness.server.script(ScriptedResponse.empty(304));
    valueOf(await harness.refresher().refresh(id));
    harness.server.script(ScriptedResponse.empty(503));
    fallback.script(ScriptedResponse.text(200, _vless));
    valueOf(await harness.refresher().refresh(id));
    return fallback;
  }

  group('Identifying devices', () {
    test('the client sends one identifier with every subscription request, '
        'in x-hwid', () async {
      final id = await harness.create();

      final fallback = await everyKindOfRequest(id);

      final hwid = await harness.settings.hwid();
      expect(harness.server.requests, hasLength(3));
      expect(fallback.requests, hasLength(1));
      expect(hwidsSent(harness.server), everyElement(hwid));
      expect(hwidsSent(fallback), [hwid]);
    });

    test('a redirect to another host carries it too', () async {
      final id = await harness.create();
      final moved = await harness.extraServer();
      harness.server.script(
        ScriptedResponse.redirect(302, moved.url('/moved').toString()),
      );
      moved.script(ScriptedResponse.text(200, _vless));

      valueOf(await harness.refresher().refresh(id));

      final hwid = await harness.settings.hwid();
      expect(hwidsSent(harness.server), [hwid]);
      expect(hwidsSent(moved), [hwid]);
    });

    test('it is one identifier for every subscription', () async {
      final first = await harness.create();
      final second = await harness.create(harness.server.url('/second'));

      await serve(first, _vless);
      await serve(second, _vless);

      expect(hwidsSent(harness.server).toSet(), hasLength(1));
      expect(hwidsSent(harness.server).first, isNotNull);
    });
  });

  group('What the value is', () {
    test('a random UUID', () async {
      final id = await harness.create();
      await serve(id, _vless);

      expect(harness.server.requests.single.header('x-hwid'), matches(_uuidV4));
    });

    test('generated once when the app is installed: it is stored, and the '
        'same on every later read', () async {
      final first = await harness.settings.hwid();
      final again = await SettingsRepository(harness.db).hwid();

      expect(again, first);
      expect(await harness.settings.hwid(), first);
      expect(first, matches(_uuidV4));
    });

    test(
      'it does not change while the user switches sending off and on',
      () async {
        final first = await harness.settings.hwid();

        await harness.settings.setShareHwid(false);
        await harness.settings.setShareHwid(true);

        expect(await harness.settings.hwid(), first);
      },
    );

    test('it is not derived from the hardware: every mint is its own random '
        'value', () {
      final minted = {for (var i = 0; i < 64; i++) mintHwid()};

      expect(minted, hasLength(64));
      expect(minted, everyElement(matches(_uuidV4)));
    });

    test('reinstalling produces a new identifier, and so does clearing the '
        'app\'s data: a fresh store mints its own', () async {
      final installed = await harness.settings.hwid();

      final reinstalled = AppDatabase.inMemory();
      addTearDown(reinstalled.close);

      expect(await SettingsRepository(reinstalled).hwid(), isNot(installed));
    });

    test('two installs on one machine are two devices: no value is shared '
        'between stores', () async {
      final installs = [for (var i = 0; i < 3; i++) AppDatabase.inMemory()];
      addTearDown(() async {
        for (final install in installs) {
          await install.close();
        }
      });

      final identifiers = {
        await harness.settings.hwid(),
        for (final install in installs)
          await SettingsRepository(install).hwid(),
      };

      expect(identifiers, hasLength(4));
    });
  });

  group('What the user controls', () {
    test('sending the identifier is on by default', () async {
      expect((await harness.settings.read()).shareHwid, isTrue);

      final id = await harness.create();
      await serve(id, _vless);
      expect(harness.server.requests.single.header('x-hwid'), isNotNull);
    });

    test('the user can switch it off, and then no identifier is sent at '
        'all', () async {
      await harness.settings.setShareHwid(false);
      final id = await harness.create();

      final fallback = await everyKindOfRequest(id);

      for (final request in [
        ...harness.server.requests,
        ...fallback.requests,
      ]) {
        expect(
          request.headers.keys.where((name) => name.contains('hwid')),
          isEmpty,
        );
      }
    });

    for (final header in const [
      'subscription-always-hwid-enable',
      'subscription-alternative-hwid-enabled',
    ]) {
      test('$header is read and ignored: the user\'s choice stands', () async {
        await harness.settings.setShareHwid(false);
        final id = await harness.create();

        for (final value in const ['1', 'true', 'on', 'always']) {
          await serve(id, _vless, headers: {header: value});
        }

        expect(hwidsSent(harness.server), everyElement(isNull));
        expect((await harness.settings.read()).shareHwid, isFalse);
      });

      test('$header as a line of the body is ignored too', () async {
        await harness.settings.setShareHwid(false);
        final id = await harness.create();

        await serve(id, '# $header: 1\n$_vless');
        await serve(id, _vless);

        expect(hwidsSent(harness.server), everyElement(isNull));
        expect((await harness.settings.read()).shareHwid, isFalse);
      });
    }

    test('no combination of headers overrides the user\'s choice', () async {
      await harness.settings.setShareHwid(false);
      final id = await harness.create();

      await serve(
        id,
        _vless,
        headers: const {
          'subscription-always-hwid-enable': '1',
          'subscription-alternative-hwid-enabled': '1',
          'x-hwid': 'on',
          'hwid': 'required',
          'hwid-limit': '1',
          'routing': 'off',
        },
      );
      await serve(id, _vless);

      expect(hwidsSent(harness.server), everyElement(isNull));
      expect((await harness.settings.read()).shareHwid, isFalse);
    });

    test('nothing else about the device is sent: no model, no OS version, no '
        'OS build, no locale', () async {
      final id = await harness.create();
      await serve(id, _vless);

      final sent = harness.server.requests.single.headers;
      expect(sent['user-agent'], SubscriptionHarness.userAgent);
      expect(
        sent.keys.toSet().difference({
          'user-agent',
          'accept',
          'x-hwid',
          'host',
          'accept-encoding',
          'content-length',
        }),
        isEmpty,
      );
      expect(sent['accept-language'], isNull);
    });
  });

  group('Device limits', () {
    test('reinstalls consume slots: a store made again presents a new '
        'identifier to the provider', () async {
      final id = await harness.create();
      await serve(id, _vless);

      final reinstalled = AppDatabase.inMemory();
      addTearDown(reinstalled.close);
      final second = await SettingsRepository(reinstalled).hwid();

      expect(second, isNot(harness.server.requests.single.header('x-hwid')));
    });

    test('a user who opts out sends nothing, and the subscription is still '
        'served', () async {
      await harness.settings.setShareHwid(false);
      final id = await harness.create();

      await serve(id, _vless);

      expect(hwidsSent(harness.server), [null]);
      expect(await harness.serversOf(id), hasLength(1));
    });
  });
}
