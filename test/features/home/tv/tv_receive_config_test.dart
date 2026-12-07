// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button_loader.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:glitch_vpn/core/ui/tv_more_below.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/net/device_link/link_listener.dart';
import 'package:glitch_vpn/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fake_listening_link.dart';
import '../../../support/pump_screen.dart';
import '../../../support/results.dart';
import '../../../support/semantics_expectations.dart';
import '../../../support/tv_add_harness.dart';
import '../../../support/tv_harness.dart';

// TV19 and TV22: Receive from phone or computer. The listener opens with the
// screen and closes with it, what arrives waits for Add (TV152–TV154), and a
// code that closed offers New code.
// The confirmation must keep credentials out of text widgets, not just out of
// the visible area captured by a golden.

final _t = AppLocale.en.translations;

/// A routing link, which the routing import takes and the flow does not add.
final _routingLink =
    'glitchvpn://routing/add/'
    '${base64.encode(utf8.encode(jsonEncode({
      'proxy': ['example.org'],
    })))}';

Future<FakeConfigReceiver> _openTv19(WidgetTester tester) async {
  final receiver = FakeConfigReceiver();
  await pumpTvAdd(tester, receiver: receiver);
  await openReceive(tester);
  await pumpFrames(tester);
  return receiver;
}

Future<void> _settle(
  WidgetTester tester,
  FakeListeningLink<LinkReceived> link,
  Result<LinkReceived, LinkFailure> result,
) async {
  link.settle(result);
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('TV19 opens a listener and shows its code, address and time', (
    tester,
  ) async {
    await underAndroid(() async {
      final receiver = await _openTv19(tester);

      expect(receiver.opened, hasLength(1));
      expect(find.text(_t.addConfig.tvReceiveTitle), findsOneWidget);
      expect(find.text(_t.deviceLink.scanWithCamera), findsOneWidget);
      expect(find.text(_t.deviceLink.chooseSendToTv), findsOneWidget);
      expect(find.text('192.168.1.24:41873'), findsOneWidget);
      expect(find.text('K7Q-M2X'), findsOneWidget);
      expect(find.text(_t.deviceLink.closesIn(time: '2:00')), findsOneWidget);
      final code = tester.widget<GlitchQrCode>(find.byType(GlitchQrCode));
      expect(
        code.data,
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X',
      );
      // Nothing but the way up takes the D-pad.
      expect(focusedSpot(), tvScreenBackLabel);
    });
  });

  group('the listener closes on every way out', () {
    testWidgets('Back', (tester) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await pressBack(tester);

        expect(receiver.latest.closed, isTrue);
        expect(find.text(_t.addConfig.tvImportFromFile), findsOneWidget);
      });
    });

    testWidgets("the strip's way back", (tester) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(receiver.latest.closed, isTrue);
        expect(find.text(_t.addConfig.tvImportFromFile), findsOneWidget);
      });
    });

    testWidgets('a listener that opens after the screen left is closed', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = FakeConfigReceiver()..opening = Completer<void>();
        await pumpTvAdd(tester, receiver: receiver);
        await openReceive(tester);
        await pressBack(tester);

        receiver.opening!.complete();
        await pumpFrames(tester);

        expect(receiver.opened, hasLength(1));
        expect(receiver.opened.single.closed, isTrue);
      });
    });

    testWidgets('the app going to the background closes it, and TV22 waits', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        expect(receiver.latest.closed, isTrue);
        // Frames stop while paused; the person finds TV22 on return.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await pumpFrames(tester);

        expect(receiver.latest.closed, isTrue);
        expect(find.text(_t.deviceLink.closed), findsOneWidget);
        expect(find.byType(GlitchQrCode), findsNothing);
      });
    });
  });

  group('what arrives', () {
    testWidgets(
      'a file transfer shows the saved server name and adds its file',
      (tester) async {
        await underAndroid(() async {
          final receiver = await _openTv19(tester);
          final payload = valueOf(
            await serverSendChoice(tvReceivedFileServer).read(),
          );
          await _settle(tester, receiver.latest, Ok(receivedText(payload)));

          expect(find.text('Home router', findRichText: true), findsOneWidget);
          expect(
            find.text('198.51.100.24:51820', findRichText: true),
            findsOneWidget,
          );
          expect(find.byType(EditableText), findsNothing);
          expect(
            find.textContaining(tvReceivedPrivateKey, findRichText: true),
            findsNothing,
          );
          expect(
            find.textContaining(tvReceivedPresharedKey, findRichText: true),
            findsNothing,
          );
          expect(RecordingAddController.stored, isEmpty);

          await pressKeys(tester, [LogicalKeyboardKey.select]);
          expect(RecordingAddController.stored, [tvReceivedAmneziaConfig]);
          expect(RecordingAddController.storedWireguardNames, ['Home router']);
        });
      },
    );

    for (final (label, config, address, hidden) in [
      (
        'AmneziaWG config',
        tvReceivedAmneziaConfig,
        '198.51.100.24:51820',
        [tvReceivedPrivateKey, tvReceivedPresharedKey],
      ),
      (
        'server link',
        tvReceivedServer,
        '203.0.113.40:443',
        ['11111111-2222-3333-4444-555555555555'],
      ),
      (
        'proxy link',
        'http://user:example-password@proxy.example.net:8080#Example',
        'proxy.example.net:8080',
        ['example-password'],
      ),
    ]) {
      testWidgets('a received $label shows server details and adds on OK', (
        tester,
      ) async {
        await underAndroid(() async {
          final receiver = await _openTv19(tester);
          await _settle(tester, receiver.latest, Ok(receivedText(config)));

          expect(
            find.text(_t.linkConfirm.section.server.toUpperCase()),
            findsOneWidget,
          );
          expect(find.text(address, findRichText: true), findsWidgets);
          expect(find.byType(EditableText), findsNothing);
          for (final value in hidden) {
            expect(
              find.textContaining(value, findRichText: true),
              findsNothing,
            );
          }
          expect(focusedSpot(), _t.addConfig.submit);
          expect(RecordingAddController.stored, isEmpty);
          expect(receiver.latest.closed, isTrue);

          await pressKeys(tester, [LogicalKeyboardKey.select]);

          expect(RecordingAddController.stored, [config]);
          expect(find.byKey(tvAddOpener), findsOneWidget);
        });
      });
    }

    testWidgets(
      'TV155 and TV156 let the remote read each server before adding all',
      (tester) async {
        await underAndroid(() async {
          final receiver = await _openTv19(tester);
          await _settle(
            tester,
            receiver.latest,
            Ok(receivedText(tvReceivedServers)),
          );

          final count = find.text(
            _t.serverSelection.serverCount(n: 7).toUpperCase(),
          );
          final fade = find.descendant(
            of: find.byType(TvMoreBelow),
            matching: find.byType(AnimatedOpacity),
          );
          final countTop = tester.getTopLeft(count);
          expect(tester.widget<AnimatedOpacity>(fade).opacity, 1);
          expect(focusedSpot(), _t.addConfig.submit);
          expect(find.byType(EditableText), findsNothing);
          expect(find.text(_t.serverSelection.unencrypted), findsNWidgets(3));

          for (final (name, address) in [
            ('Frankfurt 1', 'de1.example.net:443'),
            ('Frankfurt 2', 'de2.example.net:443'),
            ('Amsterdam', 'nl.example.net:443'),
            ('Home proxy', '192.168.1.20:1080'),
            ('Helsinki', 'fi.example.net:8443'),
            ('Warsaw', 'pl.example.net:443'),
            ('Tokyo', '198.51.100.7:8388'),
          ]) {
            await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
            expect(focusedSpot(), name);
            expect(semanticsRead(tester, address), isTrue);
            expect(tester.getTopLeft(count), countTop);
            // A golden cannot catch a credential exposed only to accessibility.
            for (final secret in [
              '://',
              '11111111-2222-3333-4444-555555555555',
              'example-user',
              'example-proxy-password',
              'example-trojan',
              'example-hysteria',
              'YWVzLTEyOC1nY206ZXhhbXBsZS1zcw',
            ]) {
              expect(
                find.textContaining(secret, findRichText: true),
                findsNothing,
              );
              expect(semanticsRead(tester, secret), isFalse);
            }
          }
          expect(tester.widget<AnimatedOpacity>(fade).opacity, 0);

          await pressKeys(tester, [LogicalKeyboardKey.select]);
          expect(RecordingAddController.stored, isEmpty);
          await pressKeys(tester, [
            LogicalKeyboardKey.arrowLeft,
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowDown,
          ]);
          expect(focusedSpot(), 'Frankfurt 1');
          await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
          expect(focusedSpot(), _t.addConfig.submit);
          await pressKeys(tester, [LogicalKeyboardKey.select]);
          expect(RecordingAddController.stored, [tvReceivedServers]);
        });
      },
      semanticsEnabled: true,
    );

    testWidgets('a received subscription stays masked and adds on OK', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        await _settle(tester, receiver.latest, Ok(receivedText(tvAddedLink)));

        expect(find.text('https://sub.example.net/********'), findsOneWidget);
        expect(
          find.textContaining('token=ab12', findRichText: true),
          findsNothing,
        );
        expect(find.byType(EditableText), findsNothing);
        expect(focusedSpot(), _t.addConfig.submit);
        expect(RecordingAddController.subscribed, isEmpty);

        await pressKeys(tester, [LogicalKeyboardKey.select]);
        expect(RecordingAddController.subscribed, [tvAddedLink]);
        expect(
          find.textContaining('token=ab12', findRichText: true),
          findsNothing,
        );
        landFirstFetch();
        await pumpFrames(tester);
        expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      });
    });

    testWidgets('Home and Back ask before dropping the received config', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        await _settle(tester, receiver.latest, Ok(receivedText(tvAddedServer)));

        await pressKeys(tester, [
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.select,
        ]);
        expect(find.text(_t.addConfig.exit.title), findsOneWidget);
        await tester.tap(find.text(_t.common.cancel));
        await pumpFrames(tester);
        expect(
          find.text(_t.linkConfirm.section.server.toUpperCase()),
          findsOneWidget,
        );

        await pressBack(tester);
        expect(find.text(_t.addConfig.exit.title), findsOneWidget);
        await tester.tap(find.text(_t.addConfig.exit.verb));
        await pumpFrames(tester);

        expect(find.byKey(tvAddOpener), findsOneWidget);
        expect(RecordingAddController.stored, isEmpty);
      });
    });

    testWidgets('text that does not read closes the code with its reason', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await _settle(tester, receiver.latest, Ok(receivedText('not a link')));

        expect(find.text(_t.configImport.malformedLink), findsOneWidget);
        expect(focusedSpot(), 'tv link new code');
        expect(find.text(_t.addConfig.submit), findsNothing);
        expect(RecordingAddController.stored, isEmpty);
      });
    });

    testWidgets('bytes that are not text close the code with its reason', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await _settle(
          tester,
          receiver.latest,
          Ok(
            LinkReceived(
              peerName: 'Pixel 8',
              payload: Uint8List.fromList([0xff, 0xfe, 0x00]),
            ),
          ),
        );

        expect(find.text(_t.configImport.malformedLink), findsOneWidget);
        expect(RecordingAddController.stored, isEmpty);
      });
    });
  });

  group('an arrival that is read after the person left', () {
    testWidgets('opens nothing, and the card stays while it is read', (
      tester,
    ) async {
      await underAndroid(() async {
        final gate = Completer<void>();
        final receiver = FakeConfigReceiver();
        await pumpTvAdd(
          tester,
          receiver: receiver,
          readReceived: (text) async {
            await gate.future;
            return readReceivedAtOnce(text);
          },
        );
        await openReceive(tester);
        await pumpFrames(tester);
        receiver.latest.peerArrives('Pixel 8');
        receiver.latest.settle(Ok(receivedText(tvAddedServer)));
        await pumpFrames(tester);

        expect(find.byType(GlitchQrCode), findsNothing);
        expect(find.byType(GlitchButtonLoader), findsOneWidget);
        expect(
          find.text(_t.deviceLink.receivingFrom(name: isolatedName('Pixel 8'))),
          findsOneWidget,
        );
        expect(find.text('K7Q-M2X'), findsOneWidget);

        await pressBack(tester);
        gate.complete();
        await pumpFrames(tester);

        expect(find.text(_t.addConfig.submit), findsNothing);
        expect(find.text(_t.addConfig.tvImportFromFile), findsOneWidget);
        expect(RecordingAddController.stored, isEmpty);
      });
    });
  });

  group('an arrival that is not a config to add', () {
    for (final leave in ['Back', 'the app going to the background']) {
      testWidgets('a routing link read after $leave starts no import', (
        tester,
      ) async {
        await underAndroid(() async {
          final gate = Completer<void>();
          final receiver = FakeConfigReceiver();
          await pumpTvAdd(
            tester,
            receiver: receiver,
            readReceived: (text) async {
              await gate.future;
              return readReceivedAtOnce(text);
            },
          );
          await openReceive(tester);
          await pumpFrames(tester);
          receiver.latest.settle(Ok(receivedText(_routingLink)));
          await pumpFrames(tester);

          if (leave == 'Back') {
            await pressBack(tester);
          } else {
            tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.paused,
            );
            tester.binding.handleAppLifecycleStateChanged(
              AppLifecycleState.resumed,
            );
          }
          gate.complete();
          await pumpFrames(tester);

          expect(routingProfilesHandedOn, isEmpty);
        });
      });
    }

    testWidgets('a routing link returns to TV18 and the import asks itself', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await _settle(tester, receiver.latest, Ok(receivedText(_routingLink)));

        expect(routingProfilesHandedOn, hasLength(1));
        expect(find.text(_t.addConfig.tvImportFromFile), findsOneWidget);
        expect(find.text(_t.deviceLink.closed), findsNothing);
        expect(receiver.latest.closed, isTrue);
      });
    });

    testWidgets('blank text closes the code as text that does not read', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await _settle(tester, receiver.latest, Ok(receivedText('  \n ')));

        expect(find.text(_t.configImport.malformedLink), findsOneWidget);
        expect(find.text(_t.deviceLink.closed), findsNothing);
      });
    });

    testWidgets('an encrypted link says it is not supported', (tester) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        await _settle(
          tester,
          receiver.latest,
          Ok(receivedText('happ://crypt2/abcdef')),
        );

        expect(find.text(_t.addConfig.cryptUnsupported), findsOneWidget);
        expect(find.text(_t.addConfig.submit), findsNothing);
      });
    });
  });

  group('a code that closed', () {
    final reasons = <String, (LinkFailure, String Function())>{
      'time ran out': (
        const LinkCodeExpired(),
        () => _t.deviceLink.codeExpired,
      ),
      'three wrong codes': (
        const LinkAttemptsExhausted(),
        () => _t.deviceLink.codeExpired,
      ),
      'a payload over the ceiling': (
        const LinkPayloadTooLarge(),
        () => _t.deviceLink.tooLarge,
      ),
      'a connection cut': (const LinkClosed(), () => _t.deviceLink.closed),
    };
    reasons.forEach((name, expected) {
      testWidgets('$name shows TV22 with New code in focus', (tester) async {
        await underAndroid(() async {
          final receiver = await _openTv19(tester);

          await _settle(tester, receiver.latest, Err(expected.$1));

          expect(find.text(expected.$2()), findsOneWidget);
          expect(find.byType(GlitchQrCode), findsNothing);
          expect(find.text('K7Q-M2X'), findsNothing);
          expect(focusedSpot(), 'tv link new code');
        });
      });
    });

    testWidgets('a listener that cannot open says the TV has no network', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver =
            FakeConfigReceiver()..failToOpen = const LinkCannotListen();
        await pumpTvAdd(tester, receiver: receiver);
        await openReceive(tester);
        await pumpFrames(tester);

        expect(find.text(_t.deviceLink.noNetwork), findsOneWidget);
        expect(find.text(_t.deviceLink.noNetworkHint), findsOneWidget);
        expect(find.text(_t.deviceLink.closed), findsNothing);
        expect(find.byType(GlitchQrCode), findsNothing);
        expect(focusedSpot(), 'tv link new code');
      });
    });

    testWidgets('New code on the no-network card tries to listen again', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver =
            FakeConfigReceiver()..failToOpen = const LinkCannotListen();
        await pumpTvAdd(tester, receiver: receiver);
        await openReceive(tester);
        await pumpFrames(tester);

        receiver.failToOpen = null;
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await pumpFrames(tester);

        expect(find.text(_t.deviceLink.noNetwork), findsNothing);
        expect(find.byType(GlitchQrCode), findsOneWidget);
      });
    });

    testWidgets('New code opens a new listener with a new code', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        final first = receiver.latest;
        await _settle(tester, first, const Err(LinkCodeExpired()));

        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await pumpFrames(tester);

        expect(receiver.opened, hasLength(2));
        expect(first.closed, isTrue);
        expect(receiver.latest.closed, isFalse);
        expect(find.text('K7Q-M2X'), findsNothing);
        expect(find.text('P3R-9TV'), findsOneWidget);
        expect(find.byType(GlitchQrCode), findsOneWidget);
      });
    });
  });

  group('the peer that proved the code', () {
    testWidgets('is named on a card in the place of the QR, in an isolate', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        final name = 'Pixel 8 ${'x' * 300}';

        receiver.latest.peerArrives(name);
        await pumpFrames(tester);

        final line = tester.widget<Text>(
          find.textContaining(_t.deviceLink.receivingFrom(name: '').trim()),
        );
        expect(
          line.data,
          startsWith(_t.deviceLink.receivingFrom(name: '\u2068')),
        );
        expect(line.data, contains('\u2068$name\u2069'));
        expect(line.overflow, TextOverflow.ellipsis);
        expect(find.byType(GlitchQrCode), findsNothing);
        expect(find.byType(GlitchButtonLoader), findsOneWidget);
      });
    });

    testWidgets('keeps the address and code in place and drops the time', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        final addressAt = tester.getTopLeft(find.text('192.168.1.24:41873'));
        final timeBox = tester.getSize(
          find.textContaining(_t.deviceLink.closesIn(time: '').trim()),
        );

        receiver.latest.peerArrives('Pixel 8');
        await pumpFrames(tester);

        expect(tester.getTopLeft(find.text('192.168.1.24:41873')), addressAt);
        final time = find.textContaining(
          _t.deviceLink.closesIn(time: '').trim(),
          skipOffstage: false,
        );
        expect(time, findsOneWidget);
        expect(tester.getSize(time), timeBox);
        expect(find.byType(Visibility), findsOneWidget);
        expect(
          tester.widget<Visibility>(find.byType(Visibility)).visible,
          isFalse,
        );
        // The way back holds the ring: nothing else on the screen can.
        expect(focusedSpot(), tvScreenBackLabel);
      });
    });

    testWidgets('dims the line under the card, the address and the code', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        double dimOf(Finder of) =>
            tester
                .widget<Opacity>(
                  find.ancestor(of: of, matching: find.byType(Opacity)).first,
                )
                .opacity;
        final caption = find.text(_t.deviceLink.scanWithCamera);
        final address = find.text('192.168.1.24:41873');
        final code = find.text('K7Q-M2X');
        expect([dimOf(caption), dimOf(address), dimOf(code)], everyElement(1));

        receiver.latest.peerArrives('Pixel 8');
        await pumpFrames(tester);

        // 0.4 is what the screen dims a spent code to.
        expect([
          dimOf(caption),
          dimOf(address),
          dimOf(code),
        ], everyElement(0.4));
      });
    });

    testWidgets('does not read the spent code out', (tester) async {
      await underAndroid(() async {
        final semantics = tester.ensureSemantics();
        final receiver = await _openTv19(tester);
        bool read(String text) => semanticsRead(tester, text);
        for (final text in [
          'K7Q-M2X',
          _t.deviceLink.code,
          '192.168.1.24:41873',
          _t.deviceLink.scanWithCamera,
        ]) {
          expect(read(text), isTrue, reason: text);
        }

        receiver.latest.peerArrives('Pixel 8');
        await pumpFrames(tester);

        for (final text in [
          'K7Q-M2X',
          '192.168.1.24:41873',
          _t.deviceLink.scanWithCamera,
        ]) {
          expect(read(text), isFalse, reason: text);
        }
        expect(
          semanticsLabels(tester),
          isNot(contains(_t.deviceLink.code)),
          reason: 'the Code label',
        );
        expect(
          read(_t.deviceLink.receivingFrom(name: '').trim()),
          isTrue,
          reason: 'the card is still read',
        );
        semantics.dispose();
      });
    });

    testWidgets('the code running out ends on TV22 with New code in focus', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);
        receiver.latest.peerArrives('Pixel 8');
        await pumpFrames(tester);

        await _settle(tester, receiver.latest, const Err(LinkCodeExpired()));

        expect(find.text(_t.deviceLink.codeExpired), findsOneWidget);
        expect(find.byType(GlitchButtonLoader), findsNothing);
        expect(focusedSpot(), 'tv link new code');
      });
    });

    testWidgets(
      'the app going to the background ends on TV22 with New code in focus',
      (tester) async {
        await underAndroid(() async {
          final receiver = await _openTv19(tester);
          receiver.latest.peerArrives('Pixel 8');
          await pumpFrames(tester);

          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await pumpFrames(tester);

          expect(receiver.latest.closed, isTrue);
          expect(find.text(_t.deviceLink.closed), findsOneWidget);
          expect(find.byType(GlitchButtonLoader), findsNothing);
          expect(focusedSpot(), 'tv link new code');
        });
      },
    );

    testWidgets('leaving without a transfer brings the code and time back', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        receiver.latest.peerArrives('Pixel 8');
        await pumpFrames(tester);
        receiver.latest.peerArrives(null);
        await pumpFrames(tester);

        expect(find.textContaining('Pixel 8'), findsNothing);
        expect(find.byType(GlitchQrCode), findsOneWidget);
        expect(
          tester.widget<Visibility>(find.byType(Visibility)).visible,
          isTrue,
        );
        expect(
          find.textContaining(_t.deviceLink.closesIn(time: '').trim()),
          findsOneWidget,
        );
      });
    });

    testWidgets('an empty name reads as another device', (tester) async {
      await underAndroid(() async {
        final receiver = await _openTv19(tester);

        receiver.latest.peerArrives('');
        await pumpFrames(tester);

        expect(find.byType(GlitchQrCode), findsNothing);
        expect(find.byType(GlitchButtonLoader), findsOneWidget);
        expect(
          find.text(_t.deviceLink.receivingFromAnotherDevice),
          findsOneWidget,
        );
      });
    });
  });
}
