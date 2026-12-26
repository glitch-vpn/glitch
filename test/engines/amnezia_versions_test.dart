// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/awg_forms.dart';
import '../support/awg_server.dart';
import '../support/engines_host.dart';

void _onAwg(String name, Future<void> Function(Glitch glitch) body) =>
    onEachEngine(name, body, engines: [VpnEngine.mihomo], server: 'AWG_SERVER');

/// Pastes [config], pings [server] with it, connects and opens its page.
Future<void> _opens(Glitch glitch, AwgServer server, String config) async {
  final outcome = await glitch.paste(config, ping: AwgServer.address);
  expect(outcome.added, 1);
  expect(await glitch.pings(), [isNotNull]);
  await Future<void>.delayed(_handshakesApart);
  await glitch.connect();
  expect(await glitch.open(AwgServer.address, port: 80), server.page);
}

void main() {
  // The bytes AmneziaWG 1.5 and later send first, as each server's config has them.
  const signatures = {
    '1.0': <String>[],
    '1.5': ['c0ff01', 'c0ff02', 'c0ff03', 'c0ff04', 'c0ff05'],
    '2.0': ['c0ff01', 'c0ff02'],
    '3.0': ['c0ff01', 'c0ff02'],
    '3.1': ['c0ff01', 'c0ff02'],
  };
  for (final MapEntry(key: version, value: signature) in signatures.entries) {
    _onAwg('opens a page through AmneziaWG $version', (glitch) async {
      final server = await AwgServer.start(version);
      await _opens(glitch, server, server.conf);
      final beforeHandshake = server.datagrams.takeWhile(
        (datagram) => datagram.length < 2 * _handshakeSize,
      );
      expect(beforeHandshake, [
        for (final start in signature) startsWith(start),
        for (var junk = 0; junk < 4; junk++)
          hasLength(inInclusiveRange(2 * 40, 2 * 70)),
      ]);
    });
  }

  for (final MapEntry(key: form, value: written) in awgForms.entries.skip(1)) {
    _onAwg('opens a page through AmneziaWG 3.1 given as $form', (glitch) async {
      final server = await AwgServer.start('3.1');
      await _opens(glitch, server, written(server.conf));
    });
  }

  _onAwg('gets no ping where the server is of another version', (glitch) async {
    final links = <String>[];
    for (final (client, server) in [
      ('1.0', '3.1'),
      ('1.5', '2.0'),
      ('2.0', '1.0'),
      ('2.0', '3.0'),
      ('3.0', '2.0'),
      ('3.0', '3.1'),
      ('3.1', '3.0'),
      ('3.1', '1.0'),
    ]) {
      final own = await AwgServer.start(client);
      final other = await AwgServer.start(server);
      links.add(awgForms['an awg:// link']!(pointedAt(other.conf, own.conf)));
    }
    // A server that does answer, so the others' silence is not the ping's own.
    links.add(awgForms['an awg:// link']!((await AwgServer.start('3.1')).conf));
    final outcome = await glitch.paste(
      links.join('\n'),
      ping: AwgServer.address,
    );
    expect(outcome.added, links.length);
    expect(await glitch.pings(), [
      for (final _ in links.skip(1)) isNull,
      isNotNull,
    ]);
  });

  _onAwg('does not start a config that mixes AmneziaWG 1.5 and 3', (
    glitch,
  ) async {
    final server = await AwgServer.start('3.1');
    final mixed = withAwgLine(server.conf, 'J1', '<b 0xc0fe01>');
    await glitch.paste(mixed, ping: AwgServer.address);
    expect(await glitch.pings(), [isNull]);
    expect(await glitch.refusal(), 'Server not supported');
    expect(server.datagrams, isEmpty);
  });

  _onAwg('does not start a config whose padding is too short for its header '
      'protection', (glitch) async {
    final server = await AwgServer.start('3.1');
    final short = withAwgLine(server.conf, 'S1', '8');
    await glitch.paste(short, ping: AwgServer.address);
    expect(await glitch.pings(), [isNull]);
    expect(await glitch.refusal(), 'Server not supported');
    expect(server.datagrams, isEmpty);
  });
}

/// The size of WireGuard's first message, the least any version sends.
const _handshakeSize = 148;

/// A WireGuard server drops a client's second handshake within 20 ms of the
/// first as a flood, and the client sends the next one 5 s later. The ping and
/// the session have one key, and on one machine they come that close.
const _handshakesApart = Duration(milliseconds: 50);
