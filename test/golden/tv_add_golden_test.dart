// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/core/ui/badges/protocol_line.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';

import '../support/base64_text.dart';
import '../support/fake_listening_link.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/results.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

// Adding a config on the television as K34 draws it, at 960x540 in the four
// themes: the ways to add (TV18), the typing overlay over them with a long link
// (TV20), a file that did not read (TV49), Receive from phone or computer
// waiting with its code (TV19), closed (TV22), with no network (TV69) and
// serving a proven peer (TV71), K7's step 2.2 with Add
// holding the ring (TV21), step 3.1 with the address masked (TV189, TV190), step
// 4 with Done in the band holding it (TV84), and an
// outside link's confirmation (TV85, TV86) and confirmations for device
// transfers (TV152–TV156), with Add in the band. The system keyboard over the overlay is Android TV's own and
// not drawn, so TV20's image shows the panel above the empty half the keyboard
// covers.

/// A made-up vless link long enough to wrap, as K34's sample.
const _longLink =
    'vless://3f1c9a2e-7b4d-4e8a-9c61-5d2f0b7a8e13@fra1.example.net:443'
    '?type=xhttp&security=reality&sni=www.example.com&fp=chrome'
    '&pbk=Zq7Kx2mW9rT4vB8nY3cL6pF1hD5sJ0gA2eU7iO4kM9w&sid=6ba85179e30d4fc2'
    '&path=%2Fapi%2Fv2&mode=auto&alpn=h2%2Chttp%2F1.1&host=cdn.example.com'
    '&serviceName=example-grpc-service&extra=%7B%22xPaddingBytes%22%3A%22100-1000%22%7D'
    '&flow=xtls-rprx-vision&spx=%2Fexample%2Fpath%2Fthat%2Fgoes%2Fon%2Fand%2Fon'
    '&ech=AEn%2BDQBFSwAgACBeJAN3kSMu9Kz5xH7fK4gqQ1cT2wPzVnYbRlXoUhJmE0sAEAAEAAEAC3B1YmxpYy5leGFtcGxl'
    '#Example%20Frankfurt%201';

/// A link that turns the certificate check off.
const _unverifiedServer =
    'hysteria2://fake@203.0.113.60:8443?sni=www.example.com&insecure=1'
    '#Helsinki%202';

/// A Server block with name and protocol, address, SNI and path.
const _serverWithPath =
    'vless://11111111-2222-3333-4444-555555555555@a.example.net:443'
    '?type=ws&security=tls&sni=cdn.example.net&path=%2Fapi%2Fv2#Alpha';

const _securedServers = '''
vless://id@de1.example.net:443?type=xhttp&security=reality#Frankfurt%20Premium%20Reality%201
trojan://id@de2.example.net:443?type=httpupgrade#Frankfurt%202
vless://id@203.0.113.40:8080?type=tcp#Office
vless://id@nl.example.net:443?type=ws&security=tls#Amsterdam
socks://192.168.1.20:1080#Home%20proxy
hysteria2://id@fi.example.net:8443#Helsinki
vmess://id@pl.example.net:443?type=grpc&security=tls#Warsaw
ss://aes-128-gcm:id@198.51.100.7:8388#Tokyo
''';

/// Step 3.1 over a typed link, its reason and the provider's words as the
/// frames have them.
void _noServersFrames(String name, String label, NoServers noServers) =>
    _frames(
      name,
      label,
      (tester, receiver) async {
        await openTypeLink(tester);
        await enterLink(tester, 'https://spellbox.io/sub/example-token');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settleTv(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        RecordingAddController.firstFetch.complete(
          Ok(FirstFetchFailed(7, noServers)),
        );
        await settleTv(tester);
      },
      store:
          () => NoServersStore(
            subscriptionWithProvider(
              providerId: 7,
              providerName: 'spellbox.io',
              subscriptionHost: 'spellbox.io',
              supportUrl: 'https://t.me/spellbox_support',
              noServers: noServers,
            ),
          ),
    );

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, FakeConfigReceiver receiver)
  steps, {
  PickedTextFile picked = const NothingPicked(),
  IncomingImport? incoming,
  NoServersStore? Function()? store,
}) => goldenFrames(
  file: 'tv_add',
  name: name,
  label: label,
  settleDPad: true,
  pump: (tester, variant) async {
    // The listener has 1:42 left, as the pages draw it.
    final receiver = FakeConfigReceiver(
      remaining: const Duration(seconds: 102),
      now: () => DateTime(2026, 8, 26, 13, 4),
    );
    await pumpTvAdd(
      tester,
      variant: variant,
      picked: picked,
      receiver: receiver,
      incoming: incoming,
      store: store?.call(),
    );
    await steps(tester, receiver);
  },
);

void main() {
  setUpAll(loadAppFonts);

  // TV18: the D-pad on the first way.
  // Design golden: TV18 goldens/tv_add_tv18
  _frames('tv18', 'the ways to add', (tester, receiver) async {});

  // TV20: the overlay over TV18 with a long link typed in it.
  // Design golden: TV20 goldens/tv_add_tv20
  _frames('tv20', 'type a link', (tester, receiver) async {
    await openTypeLink(tester);
    await enterLink(tester, _longLink);
  });

  // TV49: a picked file did not read; TV18 again, the D-pad on Import from file
  // and the message as that row's second line.
  // Design golden: TV49 goldens/tv_add_tv49
  _frames('tv49', 'a file that did not read', (tester, receiver) async {
    await openImportFromFile(tester);
  }, picked: const PickedUnreadable());

  // TV19: the TV waits with its code, K38's other end.
  // Design golden: TV19 goldens/tv_add_tv19
  _frames('tv19', 'receive from phone or computer', (tester, receiver) async {
    await openReceive(tester);
    await pumpFrames(tester);
  });

  // TV22: the code closed, and New code holds the ring.
  // Design golden: TV22 goldens/tv_add_tv22
  _frames('tv22', 'a code that closed', (tester, receiver) async {
    await openReceive(tester);
    await pumpFrames(tester);
    receiver.latest.settle(const Err(LinkCodeExpired()));
    await pumpFrames(tester);
  });

  // TV69: the TV has no address to listen on.
  // Design golden: TV69 goldens/tv_add_tv69
  _frames('tv69', 'no network', (tester, receiver) async {
    receiver.failToOpen = const LinkCannotListen();
    await openReceive(tester);
    await pumpFrames(tester);
  });

  // TV189: the address does not open, Try again holding the ring.
  // Design golden: TV189 goldens/tv_add_tv189
  _noServersFrames(
    'tv189',
    'an address that does not open',
    const NoServers(
      NoServersReason.unreachable,
      failure: FetchFailure(FetchFailureKind.timeout),
    ),
  );

  // TV190: a device limit, the support address in text.
  // Design golden: TV190 goldens/tv_add_tv190
  _noServersFrames(
    'tv190',
    'a device limit',
    const NoServers(
      NoServersReason.deviceLimit,
      providerText:
          'Device limit reached: 3 of 3. Remove a device in the bot, then '
          'update the subscription.',
    ),
  );

  // TV71: a computer proved the code and is being served.
  // Design golden: TV71 goldens/tv_add_tv71
  _frames('tv71', 'receiving from a device', (tester, receiver) async {
    await openReceive(tester);
    await pumpFrames(tester);
    receiver.latest.peerArrives('DESKTOP-4F7K2QX');
    await pumpFrames(tester);
  });

  // TV21: the link read, Add holding the ring.
  // Design golden: TV21 goldens/tv_add_tv21
  _frames('tv21', 'step 2.2', (tester, receiver) async {
    await openTypeLink(tester);
    await enterLink(tester, tvAddedLink);
    await pressKeyboardDone(tester);
  });

  // TV84: step 4, two columns like TV63, Done in the band holding the ring.
  // Design golden: TV84 goldens/tv_add_tv84
  _frames('tv84', 'step 4', (tester, receiver) async {
    await openTypeLink(tester);
    await enterLink(tester, tvAddedLink);
    await pressKeyboardDone(tester);
    await pressKeys(tester, [LogicalKeyboardKey.select]);
    landFirstFetch(
      added: AddedSubscription(
        providerId: 7,
        name: 'Example',
        serverCount: 3,
        trafficTotal: 500 * 1024 * 1024 * 1024,
        refillAt: DateTime(2026, 12, 1),
        expiresAt: DateTime(2027, 6, 30),
      ),
    );
    await pumpFrames(tester);
  });

  // TV85: a subscription link from outside, Add in the band.
  // Design golden: TV85 goldens/tv_add_tv85
  _frames(
    'tv85',
    'a subscription link from outside',
    (tester, receiver) async {},
    incoming: incomingImportFrom('glitch://import/${base64Text(tvAddedLink)}'),
  );

  // TV86: a server link from outside, Add in the band, Server a reading stop.
  // Design golden: TV86 goldens/tv_add_tv86
  _frames(
    'tv86',
    'a server link from outside',
    (tester, receiver) async {},
    incoming: incomingImportFrom(
      'glitch://import/${base64Text(_serverWithPath)}',
    ),
  );

  testWidgets('a received list marks the server that skips the certificate '
      'check', (tester) async {
    final receiver = FakeConfigReceiver();
    await pumpTvAdd(tester, receiver: receiver);
    await _receive(
      tester,
      receiver,
      '$_unverifiedServer\nvless://id@nl.example.net:443?security=tls#Amsterdam',
    );

    expect(find.byType(TlsUnverifiedMark), findsOneWidget);
  });

  // Design golden: TV173 goldens/tv_add_tv173
  _frames(
    'tv173',
    'a server link that skips the certificate check',
    (tester, receiver) async {},
    incoming: incomingImportFrom(
      'glitch://import/${base64Text(_unverifiedServer)}',
    ),
  );

  // Design golden: TV152 goldens/tv_add_tv152
  _frames('tv152', 'a received AmneziaWG config', (tester, receiver) async {
    final payload = valueOf(
      await serverSendChoice(tvReceivedFileServer).read(),
    );
    await _receive(tester, receiver, payload);
  });

  // Design golden: TV153 goldens/tv_add_tv153
  _frames('tv153', 'a received server link', (tester, receiver) async {
    await _receive(tester, receiver, tvReceivedServer);
  });

  // Design golden: TV154 goldens/tv_add_tv154
  _frames('tv154', 'a received subscription', (tester, receiver) async {
    await _receive(tester, receiver, tvAddedLink);
  });

  // Design golden: TV155 goldens/tv_add_tv155
  _frames('tv155', 'received server list with Add in focus', (
    tester,
    receiver,
  ) async {
    await _receive(tester, receiver, tvReceivedServers);
  });

  // Design golden: TV156 goldens/tv_add_tv156
  _frames('tv156', 'received server list with the last row in focus', (
    tester,
    receiver,
  ) async {
    await _receive(tester, receiver, tvReceivedServers);
    await pressKeys(tester, List.filled(7, LogicalKeyboardKey.arrowDown));
  });

  // Design golden: TV157 goldens/tv_add_tv157
  _frames('tv157', 'received server list with link security', (
    tester,
    receiver,
  ) async {
    await _receive(tester, receiver, _securedServers);
    for (final text in [
      'vless reality xhttp',
      'trojan tls httpupgrade',
      'vless tcp',
    ]) {
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(text, findRichText: true))
            .didExceedMaxLines,
        isFalse,
        reason: text,
      );
    }
  });
}

Future<void> _receive(
  WidgetTester tester,
  FakeConfigReceiver receiver,
  String config,
) async {
  await openReceive(tester);
  await pumpFrames(tester);
  receiver.latest.settle(Ok(receivedText(config)));
  await pumpFrames(tester);
}
