// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Conformance with docs/providers/deep-links.md in glitch-vpn/docs, section by
// section. Group names are the page's headings and test names quote or
// paraphrase its sentences.
//
// The page is the specification: a test the app fails keeps asserting the page
// and is skipped with the card that tracks the difference.
//
// Not held at the data layer, and where it is held instead:
// - The confirmation sheet itself: that it opens, shows what will be added and
//   offers accept and cancel. It is the interface's (B-0114). What the data
//   layer owes it is held here: reading a link stores nothing, and a link has
//   no field that could skip the sheet.
// - That the operating system routes `glitchvpn://` and a bare protocol link to
//   the client: the Android manifest and the Windows installer (B-0150).
// - Scanning a QR code from the add sheet: the camera. What the scan returns is
//   text, which reaches the same reader as a paste, held here.
// - Advice: put a link in a bot, on a page or in a QR code, base64 a `.conf`
//   because a multi-line INI does not survive being pasted, use a per-user
//   subscription URL you can revoke.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/config_blob.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/data/sources/routing_delivery.dart';
import 'package:glitch_vpn/data/sources/routing_merge_plan.dart';

import '../support/results.dart';
import '../support/subscription_harness.dart';

const _subscription = 'https://sub.example.com/abc123token';

const _vless =
    'vless://11111111-1111-1111-1111-111111111111@server.example.com:443'
    '?security=reality&sni=example.com#🇩🇪 Germany';

const _trojan = 'trojan://made-up-password@trojan.example.com:443#Trojan';

/// Made-up keys in the shape of a WireGuard config, as a multi-line INI.
const _conf = '''
[Interface]
PrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
Address = 10.0.0.2/32

[Peer]
PublicKey = BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=
AllowedIPs = 0.0.0.0/0
Endpoint = wg.example.com:51820
''';

String _base64(String value) => base64.encode(utf8.encode(value));

int _serversIn(ImportedLink link) => switch (link) {
  ImportedConfigs(:final blob) => parseConfigBlob(blob).servers.length,
  _ => 0,
};

void main() {
  final harness = SubscriptionHarness();

  Future<(int, int, int)> stored() async => (
    (await harness.subscriptions.watchAll().first).length,
    (await harness.configs.loadProviders()).fold<int>(
      0,
      (total, group) => total + group.servers.length,
    ),
    (await harness.rules.loadGroups()).fold<int>(
      0,
      (total, group) => total + group.rules.length,
    ),
  );

  group('Every import asks the user to confirm', () {
    test('reading a link stores nothing: no subscription, no server, no '
        'rule', () async {
      final before = await stored();

      for (final link in [
        'glitchvpn://add/$_subscription',
        'glitchvpn://import/$_vless',
        'glitchvpn://import/${_base64(_conf)}',
        'glitchvpn://routing/add/${_base64('{"name":"n","direct":["a.example"]}')}',
        _vless,
        _subscription,
      ]) {
        await readImportedLink(link);
      }

      expect(await stored(), before);
    });

    test('no parameter skips the sheet: a link carries only what to import, '
        'and what rides on it alongside is not read', () async {
      final before = await stored();

      for (final link in [
        'glitchvpn://add/$_subscription&confirm=false',
        'glitchvpn://import/$_vless?silent=1&autoconnect=1',
        'glitchvpn://add/$_subscription?confirm=0&skip=1',
        'glitchvpn://routing/add/${_base64('{"name":"n","direct":["a.example"]}')}?confirm=false',
      ]) {
        final read = await readImportedLink(link);
        // Whatever is read is a value for the sheet to show; the types hold
        // the address, the configs or the profile and no instruction.
        expect(read, isA<ImportedLink>(), reason: link);
      }

      expect(await stored(), before);
    });

    test('a profile from a routing link is laid against the user\'s own rules '
        'and written only when the rows are applied', () async {
      final read = await readImportedLink(
        'glitchvpn://routing/add/'
        '${_base64('{"name":"n","direct":["a.example"]}')}',
      );
      final json = (read as ImportedRoutingProfile).json;
      final user = (await harness.rules.loadGroups()).single;
      final settings = await harness.settings.read();

      final plan = valueOf(
        (await planRoutingMergeOnWorker(
          profileJson: json,
          userGroup: user.group,
          userRules: user.rules,
          userDnsServers: settings.dnsServers,
          userDnsDirectServers: settings.dnsDirectServers,
          userDomainStrategy: settings.domainStrategy,
        ))!,
      );
      expect((await harness.rules.loadGroups()).single.rules, isEmpty);

      valueOf(await harness.rules.applyRoutingMerge(plan.rows));

      final groups = await harness.rules.loadGroups();
      expect(groups, hasLength(1));
      expect(groups.single.group.providerId, isNull);
      expect(groups.single.rules.map((rule) => rule.value), ['a.example']);
    });
  });

  group('The three link forms', () {
    test('glitchvpn://add/<url> adds a subscription by URL', () async {
      expect(
        await readImportedLink('glitchvpn://add/$_subscription'),
        isA<ImportedSubscription>().having(
          (read) => read.url,
          'url',
          _subscription,
        ),
      );
    });

    test('add takes a subscription URL, not an address the client does not '
        'dial', () async {
      for (final address in [
        'file:///etc/passwd',
        'ftp://sub.example.com/token',
        'javascript:alert(1)',
      ]) {
        expect(
          await readImportedLink('glitchvpn://add/$address'),
          isNot(isA<ImportedSubscription>()),
          reason: address,
        );
      }
    });

    test('glitchvpn://import/<data> detects a subscription URL', () async {
      expect(
        await readImportedLink('glitchvpn://import/$_subscription'),
        isA<ImportedSubscription>().having(
          (read) => read.url,
          'url',
          _subscription,
        ),
      );
    });

    test('glitchvpn://import/<data> detects one link', () async {
      final read = await readImportedLink('glitchvpn://import/$_vless');

      expect(read, isA<ImportedConfigs>());
      expect(_serversIn(read), 1);
    });

    test('glitchvpn://import/<data> detects several links', () async {
      final read = await readImportedLink(
        'glitchvpn://import/${Uri.encodeComponent('$_vless\n$_trojan')}',
      );

      expect(read, isA<ImportedConfigs>());
      expect(_serversIn(read), 2);
    });

    test('glitchvpn://import/<data> detects a raw .conf', () async {
      final read = await readImportedLink(
        'glitchvpn://import/${Uri.encodeComponent(_conf)}',
      );

      expect(read, isA<ImportedConfigs>());
      expect(_serversIn(read), 1);
    });

    test(
      'glitchvpn://routing/add/<base64> attaches a routing profile',
      () async {
        const profile = '{"name":"n","direct":["a.example"]}';
        final read = await readImportedLink(
          'glitchvpn://routing/add/${_base64(profile)}',
        );

        expect(
          read,
          isA<ImportedRoutingProfile>().having(
            (link) => link.json,
            'json',
            profile,
          ),
        );
      },
    );

    test('the page\'s three examples', () async {
      expect(
        await readImportedLink(
          'glitchvpn://add/https://sub.example.com/abc123token',
        ),
        isA<ImportedSubscription>(),
      );
      expect(
        await readImportedLink(
          'glitchvpn://import/vless://uuid@server.example.com:443'
          '?security=reality&sni=example.com#🇩🇪 Germany',
        ),
        isA<ImportedConfigs>(),
      );
      expect(
        await readImportedLink(
          'glitchvpn://routing/add/eyJ2ZXJzaW9uIjoxLCJuYW1lIjoiZXhhbXBsZSJ9',
        ),
        isA<ImportedRoutingProfile>().having(
          (link) => link.json,
          'json',
          '{"version":1,"name":"example"}',
        ),
      );
    });
  });

  group('<data> may be percent-encoded or base64', () {
    test('a subscription URL, written, percent-encoded or base64', () async {
      for (final data in [
        _subscription,
        Uri.encodeComponent(_subscription),
        _base64(_subscription),
      ]) {
        expect(
          await readImportedLink('glitchvpn://import/$data'),
          isA<ImportedSubscription>().having(
            (read) => read.url,
            'url',
            _subscription,
          ),
          reason: data,
        );
      }
    });

    test('one link, percent-encoded or base64', () async {
      for (final data in [Uri.encodeComponent(_vless), _base64(_vless)]) {
        final read = await readImportedLink('glitchvpn://import/$data');

        expect(read, isA<ImportedConfigs>(), reason: data);
        expect(_serversIn(read), 1, reason: data);
      }
    });

    test('several links, percent-encoded or base64', () async {
      for (final data in [
        Uri.encodeComponent('$_vless\n$_trojan'),
        _base64('$_vless\n$_trojan'),
      ]) {
        final read = await readImportedLink('glitchvpn://import/$data');

        expect(_serversIn(read), 2, reason: data);
      }
    });

    test('base64 a raw .conf: a multi-line INI survives as base64, and as a '
        'percent-encoded link', () async {
      for (final data in [_base64(_conf), Uri.encodeComponent(_conf)]) {
        final read = await readImportedLink('glitchvpn://import/$data');

        expect(_serversIn(read), 1, reason: data);
      }
    });

    test('a routing profile, base64 or percent-encoded base64', () async {
      const profile = '{"name":"n","direct":["a.example"]}';
      for (final data in [
        _base64(profile),
        Uri.encodeComponent(_base64(profile)),
      ]) {
        expect(
          await readImportedLink('glitchvpn://routing/add/$data'),
          isA<ImportedRoutingProfile>().having(
            (link) => link.json,
            'json',
            profile,
          ),
          reason: data,
        );
      }
    });
  });

  group('A bare protocol link works too', () {
    test('pasting vless://… into the add sheet reads as configs', () async {
      for (final link in [
        _vless,
        _trojan,
        'ss://${_base64('aes-256-gcm:made-up-password')}@ss.example.com:8388#SS',
        'hysteria2://made-up-password@hy.example.com:443#Hy2',
      ]) {
        final read = await readImportedLink(link);

        expect(read, isA<ImportedConfigs>(), reason: link);
        expect(_serversIn(read), 1, reason: link);
      }
    });

    test('a pasted subscription URL reads as a subscription', () async {
      expect(
        await readImportedLink(_subscription),
        isA<ImportedSubscription>(),
      );
    });
  });

  group('No control links', () {
    test('connect, disconnect and toggle are not part of the scheme: they '
        'read as nothing to import', () async {
      for (final action in [
        'connect',
        'disconnect',
        'toggle',
        'connect/$_subscription',
        'disconnect/now',
        'toggle/1',
      ]) {
        final read = await readImportedLink('glitchvpn://$action');

        expect(read, isNot(isA<ImportedSubscription>()), reason: action);
        expect(read, isNot(isA<ImportedRoutingProfile>()), reason: action);
        expect(_serversIn(read), 0, reason: action);
        expect(routingDeliveryFrom('glitchvpn://$action'), isNull);
      }
    });

    test('no link names a subscription to carry the traffic', () async {
      for (final link in [
        'glitchvpn://select/$_subscription',
        'glitchvpn://use/$_subscription',
        'glitchvpn://connect?server=1',
      ]) {
        final read = await readImportedLink(link);

        expect(read, isNot(isA<ImportedSubscription>()), reason: link);
        expect(_serversIn(read), 0, reason: link);
      }
    });
  });

  group('No encrypted links', () {
    test('an obfuscated payload is recognised only to say the client cannot '
        'import it', () async {
      for (final link in [
        'glitchvpn://crypt2/AAAA',
        'happ://crypt2/AAAABBBB',
        'happ://crypt3/AAAABBBB',
        'incy://crypt1/AAAABBBB',
        'glitchvpn://crypt2',
      ]) {
        expect(
          await readImportedLink(link),
          isA<ImportedEncrypted>(),
          reason: link,
        );
      }
    });

    test('a plain https subscription URL and a glitchvpn://add/ link are the '
        'forms that import', () async {
      expect(
        await readImportedLink(_subscription),
        isA<ImportedSubscription>(),
      );
      expect(
        await readImportedLink('glitchvpn://add/$_subscription'),
        isA<ImportedSubscription>(),
      );
    });
  });

  group('QR codes', () {
    test('what a scan returns reaches the same reader as a paste: every form '
        'above', () async {
      for (final scanned in [
        'glitchvpn://add/$_subscription',
        'glitchvpn://import/$_vless',
        'glitchvpn://routing/add/${_base64('{"name":"n","direct":["a.example"]}')}',
        _vless,
        _subscription,
      ]) {
        expect(
          (await readImportedLink(scanned)).runtimeType,
          (await readImportedLink('  $scanned\n')).runtimeType,
          reason: scanned,
        );
      }
    });
  });
}
