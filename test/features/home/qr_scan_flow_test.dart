// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/receive_from_tv/receive_from_tv_flow.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/device_link/link_invitation.dart';
import 'package:glitch/data/sources/deep_link_schemes.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/device_link_steps.dart';
import 'package:glitch/features/home/application/qr_camera.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/application/send_to_tv_flow.dart';

import '../../support/fake_link_opener.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/fake_receiving_link.dart';
import '../../support/fake_sending_link.dart';
import '../../support/scan_flow.dart';

const _toListener = 'glitch://link/to-listener/192.168.1.24:41873/K7QM2X';
const _fromListener = 'glitch://link/from-listener/192.168.1.24:41873/K7QM2X';
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid#Amsterdam';
const _subscription = 'https://sub.example.invalid/api/token123';
final _routingLink =
    'glitch://routing/add/${base64.encode(utf8.encode(jsonEncode({
      'proxy': ['example.org'],
    })))}';

/// Lets a scan's reads and a link's answers land.
Future<void> _flush() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

/// A host that reads as the app shell's does and records where a scan went.
class _Scan {
  _Scan({
    FakeLinkOpener<SendingLink>? sending,
    FakeLinkOpener<ReceivingLink>? receiving,
  }) : sending = sending ?? FakeLinkOpener.sending(),
       receiving = receiving ?? FakeLinkOpener.receiving() {
    host.read = (text) async {
      final own = ownSchemeLinkFrom(text);
      return own != null ? incomingLinkFrom(own) : scannedImportFrom(text);
    };
    host.open = (link, {required connectNow}) async {
      opened.add(link);
      if (link is IncomingDeviceLink) await connectNow(link.invitation);
    };
    host.newStep = (direction) {
      switch (direction) {
        case LinkDirection.toListener:
          return SendToTvFlow(open: this.sending.opener);
        case LinkDirection.fromListener:
          return ReceiveFromTvFlow(open: this.receiving.opener);
      }
    };
    host.handOver = (step) async => handedOver.add(step);
  }

  final FakeLinkOpener<SendingLink> sending;
  final FakeLinkOpener<ReceivingLink> receiving;
  final host = QrScanHost();
  final scanner = FakeQrScanner([const ScannerReady()]);
  final opened = <IncomingLink>[];
  final handedOver = <DeviceLinkStep>[];

  late final QrScanFlow flow = QrScanFlow(scanner: scanner, host: host);

  Future<void> start() => flow.start();

  Future<void> scan(String text) async {
    scanner.scan(text);
    await _flush();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Scan scan;

  Future<_Scan> open({
    FakeLinkOpener<SendingLink>? sending,
    FakeLinkOpener<ReceivingLink>? receiving,
  }) async {
    scan = _Scan(sending: sending, receiving: receiving);
    addTearDown(scan.flow.dispose);
    await scan.start();
    return scan;
  }

  group('what a scan opens', () {
    test(
      'the camera reads again if the server confirmation stays closed',
      () async {
        await open();
        await scan.scan(_vless);

        expect(scan.opened.single, isA<IncomingServer>());
        expect(scan.scanner.stopCount, 1);
        expect(scan.flow.camera.state, QrCameraState.reading);
      },
    );

    test('a code that left the scanner open is not opened again, and another '
        'is', () async {
      await open();
      await scan.scan(_vless);
      await scan.scan(_vless);
      expect(scan.opened, hasLength(1));

      await scan.scan(_subscription);
      expect(scan.opened.last, isA<IncomingSubscription>());
    });

    test('a subscription address goes to its confirmation', () async {
      await open();
      await scan.scan(_subscription);

      expect(scan.opened.single, isA<IncomingSubscription>());
    });

    test('a routing profile goes to its import', () async {
      await open();
      await scan.scan(_routingLink);

      expect(scan.opened.single, isA<IncomingRoutingProfile>());
    });

    test(
      'a link in the app\'s own scheme is read as one from outside',
      () async {
        await open();
        await scan.scan('glitch://import/$_vless');

        expect(scan.opened.single, isA<IncomingServer>());
      },
    );
  });

  group('a TV\'s code', () {
    test('that receives connects at once and hands over Send to TV', () async {
      await open();
      await scan.scan(_toListener);

      expect(scan.sending.opened.single.host, '192.168.1.24');
      await scan.scan(_toListener);
      final step = scan.handedOver.single;
      expect(step, isA<SendToTvFlow>());
      expect((step as SendToTvFlow).phase, SendToTvPhase.choose);
      expect(scan.receiving.opened, isEmpty);
    });

    test(
      'that sends connects at once and hands over Receive from TV',
      () async {
        await open(
          receiving: FakeLinkOpener.receiving(
            Ok(FakeReceivingLink(payload: null)),
          ),
        );
        await scan.scan(_fromListener);

        final step = scan.handedOver.single;
        expect(step, isA<ReceiveFromTvFlow>());
        expect((step as ReceiveFromTvFlow).phase, ReceiveFromTvPhase.receiving);
        expect(scan.sending.opened, isEmpty);
      },
    );

    test('shows the host in the camera\'s place while it connects', () async {
      final answer = Completer<Result<SendingLink, LinkFailure>>();
      await open(
        sending: FakeLinkOpener(Err(const LinkPeerNotReached()))
          ..answer = Err(const LinkPeerNotReached()),
      );
      scan.host.newStep =
          (direction) => SendToTvFlow(
            open:
                ({required address, required port, required code}) =>
                    answer.future,
          );
      scan.scanner.scan(_toListener);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect((scan.flow.phase as ScanConnecting).host, '192.168.1.24');
      expect(scan.flow.camera.state, isNull);

      answer.complete(Ok(FakeSendingLink()));
      await Future<void>.delayed(Duration.zero);
      expect(scan.handedOver, hasLength(1));
    });

    test('that expired stays in the scanner and scan again reads on', () async {
      await open(sending: FakeLinkOpener.sending(Err(const LinkCodeExpired())));
      await scan.scan(_toListener);

      expect((scan.flow.phase as ScanFailed).failure, LinkScanFailure.expired);
      expect(scan.handedOver, isEmpty);

      await scan.flow.scanAgain();
      expect(scan.flow.phase, isA<ScanReading>());
      expect(scan.flow.camera.state, QrCameraState.reading);

      await scan.scan(_toListener);
      expect(scan.sending.opened, hasLength(2));
    });

    test('that no TV answered stays in the scanner', () async {
      await open(
        receiving: FakeLinkOpener.receiving(Err(const LinkPeerNotReached())),
      );
      await scan.scan(_fromListener);

      expect(
        (scan.flow.phase as ScanFailed).failure,
        LinkScanFailure.tvNotReached,
      );
      expect(scan.handedOver, isEmpty);
    });
  });

  group('a code that is none of the app\'s', () {
    test('reads Not a Glitch code and the camera keeps reading', () async {
      await open();
      await scan.scan('hello');

      expect(scan.opened, isEmpty);
      expect(scan.flow.phase, isA<ScanReading>());
      expect((scan.flow.phase as ScanReading).notGlitchCode, isTrue);
      expect(scan.flow.camera.state, QrCameraState.reading);
    });

    test('is dropped when a code of the app is read', () async {
      await open();
      await scan.scan('hello');
      await scan.scan(_vless);

      expect((scan.flow.phase as ScanReading).notGlitchCode, isFalse);
      expect(scan.opened.single, isA<IncomingServer>());
    });
  });

  group('inside Add configuration', () {
    test('QR opens the scanner a step deeper and ← leaves it', () async {
      final host = QrScanHost();
      final flow = stubFlow(scanner: FakeQrScanner([const ScannerReady()]));
      addTearDown(flow.dispose);
      expect(flow.offersScan, isFalse);

      final withScanner = stubFlow(
        scanner: FakeQrScanner([const ScannerReady()]),
        scanHost: host,
      );
      addTearDown(withScanner.dispose);
      expect(withScanner.offersScan, isTrue);

      withScanner.openScanner();
      expect(withScanner.step, AddConfigStep.scanner);
      expect(withScanner.scan?.camera.state, isNotNull);

      withScanner.leaveScanner();
      expect(withScanner.step, AddConfigStep.empty);
    });

    test('a scan never fills the field, and a server confirms', () async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final host = QrScanHost();
      final flow = stubFlow(
        scanner: scanner,
        scanHost: host,
        openSender: FakeLinkOpener.sending().opener,
      );
      addTearDown(flow.dispose);
      host.read = (text) async => scannedImportFrom(text);
      host.open = (link, {required connectNow}) async {
        if (link case final IncomingImport import) {
          flow.confirmIncoming(import, replacing: true);
        }
      };

      flow.openScanner();
      await Future<void>.delayed(Duration.zero);
      scanner.scan(_vless);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(flow.input.text, isEmpty);
      expect(flow.step, AddConfigStep.linkConfirm);
      expect(flow.scan, isNull);
    });

    test('a connected Send to TV replaces the scanner', () async {
      final host = QrScanHost();
      final flow = stubFlow(
        scanner: FakeQrScanner([const ScannerReady()]),
        scanHost: host,
      );
      addTearDown(flow.dispose);
      flow.openScanner();

      final step = SendToTvFlow(open: FakeLinkOpener.sending().opener);
      await (step..fillFromLink(readLinkInvitation(_toListener)!)).connect();
      flow.adoptSendToTv(step);

      expect(flow.step, AddConfigStep.sendToTv);
      expect(flow.sendToTv, same(step));
      expect(flow.scan, isNull);
    });
  });

  group('leaving the scanner while a TV link opens', () {
    late FakeLinkOpener<SendingLink> sending;

    /// A host whose Send to TV links open when a test completes them.
    QrScanHost deferredHost() {
      sending = FakeLinkOpener<SendingLink>.deferred();
      return QrScanHost()
        ..read = ((text) async => incomingLinkFrom(text))
        ..open = ((link, {required connectNow}) async {
          if (link is IncomingDeviceLink) await connectNow(link.invitation);
        })
        ..newStep = ((_) => SendToTvFlow(open: sending.opener));
    }

    ({AddConfigFlow flow, FakeQrScanner scanner}) addFlow() {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final host = deferredHost();
      late final AddConfigFlow flow;
      flow = stubFlow(
        scanner: scanner,
        scanHost: host,
        openSender: FakeLinkOpener.sending().opener,
      );
      host.handOver = (step) async => flow.adoptSendToTv(step as SendToTvFlow);
      addTearDown(flow.dispose);
      return (flow: flow, scanner: scanner);
    }

    test(
      'a TV scan replaces a partly typed address and keeps the link open',
      () async {
        final (:flow, :scanner) = addFlow();
        flow.openSendToTv();
        final sendToTv = flow.sendToTv!;
        sendToTv.form.address.text = '192.168.';
        sendToTv.openScanner();
        await _flush();
        scanner.scan(_toListener);
        await _flush();
        expect(sending.opened.single.host, '192.168.1.24');
        final link = FakeSendingLink();
        sending.pending.single.complete(Ok(link));
        await _flush();

        expect(flow.sendToTv!.phase, SendToTvPhase.choose);
        expect(flow.sendToTv!.scan, isNull);
        expect(link.closed, isFalse);
      },
    );

    test('several servers scanned over a partly typed address fill the '
        'field', () {
      final (:flow, scanner: _) = addFlow();
      flow.openSendToTv();
      flow.sendToTv!.form.address.text = '192.168.';
      flow.sendToTv!.openScanner();

      expect(
        flow.fillIncomingServers('$_vless\n$_vless', replacing: false),
        isFalse,
      );
      expect(
        flow.fillIncomingServers('$_vless\n$_vless', replacing: true),
        isTrue,
      );
      expect(flow.sendToTv, isNull);
      expect(flow.input.text, contains(_vless));
    });

    test('a cancelled scan hands nothing over and closes the link', () async {
      final host = deferredHost();
      final handedOver = <DeviceLinkStep>[];
      host.handOver = (step) async => handedOver.add(step);
      final scanner = FakeQrScanner([const ScannerReady()]);
      final scan = QrScanFlow(scanner: scanner, host: host);
      addTearDown(scan.dispose);
      await scan.start();
      scanner.scan(_toListener);
      await _flush();
      expect(scan.phase, isA<ScanConnecting>());

      scan.cancel();
      final link = FakeSendingLink();
      sending.pending.single.complete(Ok(link));
      await _flush();

      expect(handedOver, isEmpty);
      expect(link.closed, isTrue);
    });

    test('a link that opens with nobody to take it over closes', () async {
      final host = deferredHost()..handOver = null;
      final scanner = FakeQrScanner([const ScannerReady()]);
      final scan = QrScanFlow(scanner: scanner, host: host);
      await scan.start();
      scanner.scan(_toListener);
      await _flush();

      final link = FakeSendingLink();
      sending.pending.single.complete(Ok(link));
      await _flush();
      scan.cancel();
      scan.dispose();
      await _flush();

      expect(link.closed, isTrue);
    });

    test('← during Connecting leaves step 1 and closes the link', () async {
      final (:flow, :scanner) = addFlow();
      flow.openScanner();
      await _flush();
      scanner.scan(_toListener);
      await _flush();

      flow.leaveScanner();
      final link = FakeSendingLink();
      sending.pending.single.complete(Ok(link));
      await _flush();

      expect(flow.step, AddConfigStep.empty);
      expect(flow.sendToTv, isNull);
      expect(link.closed, isTrue);
    });

    test('scan, ←, scan again with the links completing in reverse order '
        'leaves nothing open', () async {
      final (:flow, :scanner) = addFlow();
      flow.openScanner();
      await _flush();
      scanner.scan(_toListener);
      await _flush();
      flow.leaveScanner();

      flow.openScanner();
      await _flush();
      scanner.scan(_toListener);
      await _flush();
      expect(sending.pending, hasLength(2));

      final second = FakeSendingLink();
      final first = FakeSendingLink();
      sending.pending[1].complete(Ok(second));
      await _flush();
      expect(flow.step, AddConfigStep.sendToTv);
      sending.pending[0].complete(Ok(first));
      await _flush();

      expect(first.closed, isTrue);
      expect(second.closed, isFalse);
      expect(flow.sendToTv, isNotNull);

      flow.leaveSendToTv();
      await _flush();
      expect(second.closed, isTrue);
    });

    test('a link from outside leaves a scan that is connecting, which then '
        'hands its own link over', () async {
      final (:flow, :scanner) = addFlow();
      flow.openScanner();
      await _flush();
      scanner.scan(_toListener);
      await _flush();
      expect(flow.scanConnecting, isTrue);

      flow.openSendToTvFor(readLinkInvitation(_toListener)!);
      expect(flow.sendToTv, isNull);

      final link = FakeSendingLink();
      sending.pending.single.complete(Ok(link));
      await _flush();

      expect(flow.sendToTv, isNotNull);
      expect(link.closed, isFalse);
    });

    test('a connected step offered to a stepper that shows a Send to TV is '
        'refused and ended', () async {
      final flow = stubFlow(
        scanner: FakeQrScanner([const ScannerReady()]),
        scanHost: QrScanHost(),
        openSender: FakeLinkOpener.sending().opener,
      );
      addTearDown(flow.dispose);
      flow.openScanner();
      flow.openSendToTvFor(readLinkInvitation(_toListener)!);
      final shown = flow.sendToTv!;

      final link = FakeSendingLink();
      final offered = SendToTvFlow(
        open: FakeLinkOpener.sending(Ok(link)).opener,
      );
      await (offered..fillFromLink(readLinkInvitation(_toListener)!)).connect();
      flow.adoptSendToTv(offered);
      await _flush();

      expect(flow.sendToTv, same(shown));
      expect(link.closed, isTrue);
    });
  });
}
