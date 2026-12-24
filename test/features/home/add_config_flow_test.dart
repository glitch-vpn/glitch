// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';

import '../../support/base64_text.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/scan_flow.dart';

/// The reader runs on a worker isolate, which the test clock never completes,
/// so each call runs in real time.
Future<ImportedLink> _read(WidgetTester tester, String text) async =>
    (await tester.runAsync(() => readPastedLink(text)))!;

void main() {
  testWidgets('a lone address reads as a subscription', (tester) async {
    final link = await _read(tester, 'https://panel.example.com/sub/abc');

    expect(link, isA<ImportedSubscription>());
  });

  testWidgets('a server link reads as configs', (tester) async {
    final link = await _read(tester, 'vless://uuid@a.example.com:443#A');

    expect(link, isA<ImportedConfigs>());
  });

  testWidgets('text that holds no server is unreadable, not configs', (
    tester,
  ) async {
    final link = await _read(tester, 'hello, this is not a config');

    expect(link, isA<ImportedUnreadable>());
  });

  testWidgets('a crypt link is named for what it is', (tester) async {
    final link = await _read(tester, 'happ://crypt2/abcdef');

    expect(link, isA<ImportedEncrypted>());
  });

  group('the error under the field', () {
    AddConfigFlow flowReading(ImportedLink Function(String text) read) {
      final flow = AddConfigFlow(
        addSubscription:
            (_, {onCreated, cancelled}) async => throw UnimplementedError(),
        deleteSubscription: (_) async => throw UnimplementedError(),
        addConfigs:
            (_, {wireguardConfigName}) async => throw UnimplementedError(),
        readLink: (text) async => read(text),
      );
      addTearDown(flow.dispose);
      return flow;
    }

    ImportedLink readAsPrefix(String text) =>
        text.startsWith('https://')
            ? ImportedSubscription(text)
            : const ImportedUnreadable();

    test('names the links of a text that holds several', () async {
      final flow = flowReading(pastedLinkFrom);

      await flow.load('https://a.example.com/s https://b.example.com/s');
      expect(flow.fieldError, AddConfigFieldError.several);
      expect(flow.severalLinks, hasLength(2));
      expect(flow.canSubmit, isFalse);

      await flow.load('https://a.example.com/s');
      expect(flow.fieldError, isNull);
      expect(flow.severalLinks, isEmpty);
    });

    test('a pasted message leaves its one address in the field', () async {
      final flow = flowReading(pastedLinkFrom);

      await flow.load('Your subscription: https://a.example.com/s');

      expect(flow.input.text, 'https://a.example.com/s');
      expect(flow.step, AddConfigStep.subscription);
    });

    testWidgets('waits for typing to pause', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'h';
      await tester.pump();
      flow.input.text = 'ht';
      await tester.pump(unreadableErrorDelay - const Duration(milliseconds: 1));
      expect(flow.fieldError, isNull);

      await tester.pump(unreadableErrorDelay);
      expect(flow.fieldError, AddConfigFieldError.unreadable);
    });

    testWidgets('is cleared by the next keystroke and never shows if the '
        'text then reads', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'ht';
      await tester.pump(unreadableErrorDelay);
      expect(flow.fieldError, AddConfigFieldError.unreadable);

      flow.input.text = 'htt';
      await tester.pump();
      expect(flow.fieldError, isNull);

      flow.input.text = 'https://a.example.invalid';
      await tester.pump(unreadableErrorDelay * 2);
      expect(flow.fieldError, isNull);
      expect(flow.step, AddConfigStep.subscription);
    });

    testWidgets('shows at once for text that arrived in one piece', (
      tester,
    ) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'hello, this is not a config';
      await tester.pump();

      expect(flow.fieldError, AddConfigFieldError.unreadable);
    });

    testWidgets('keeps a recognised link immediate', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'https://a.example.invalid';
      await tester.pump();

      expect(flow.step, AddConfigStep.subscription);
    });
  });

  group('a link from outside', () {
    const subscriptionLink =
        'glitch://import/https://sub.example.invalid/api/token123';
    const serverLink =
        'glitch://import/vless://00000000-0000-4000-8000-000000000000'
        '@ams1.example.invalid:443?type=tcp&security=tls&fp=chrome#Amsterdam';

    final fetchedUrls = <String>[];
    final storedBlobs = <String>[];
    final routed = <String>[];

    AddConfigFlow flowFor(
      IncomingLink? incoming, {
      Future<Result<FirstFetch, RepositoryFailure>> Function()? fetch,
      Future<void> Function()? beforeStoring,
      Future<ImportedLink> Function(String text)? read,
    }) {
      fetchedUrls.clear();
      storedBlobs.clear();
      routed.clear();
      final flow = AddConfigFlow(
        addSubscription: (url, {onCreated, cancelled}) async {
          fetchedUrls.add(url);
          if (fetch != null) return fetch();
          return const Err<FirstFetch, RepositoryFailure>(
            SubscriptionUrlInvalid(),
          );
        },
        deleteSubscription: (_) async => const Ok(null),
        addConfigs: (blob, {wireguardConfigName}) async {
          await beforeStoring?.call();
          storedBlobs.add(blob);
          return const AddConfigOutcome(
            added: 1,
            duplicates: 0,
            rejected: [],
            unstored: [],
          );
        },
        readLink: read ?? (text) async => importedLinkFrom(text),
        incoming: incoming as IncomingImport?,
        onRoutingProfile: routed.add,
      );
      addTearDown(flow.dispose);
      return flow;
    }

    testWidgets('stands on its confirmation, stores and fetches nothing, and '
        'closes without asking', (tester) async {
      final flow = flowFor(incomingLinkFrom(subscriptionLink));

      expect(flow.step, AddConfigStep.linkConfirm);
      expect(flow.canSubmit, isTrue);
      expect(flow.asksBeforeClosing, isFalse);
      expect(flow.input.text, isEmpty);
      expect(fetchedUrls, isEmpty);
      expect(storedBlobs, isEmpty);
    });

    testWidgets('a subscription goes on to its first fetch with the masked '
        'address in the field and never the link', (tester) async {
      final flow = flowFor(incomingLinkFrom(subscriptionLink));

      final submission = await flow.submit();

      expect(fetchedUrls, ['https://sub.example.invalid/api/token123']);
      expect(flow.input.text, 'https://sub.example.invalid/********');
      expect(flow.confirming, isNull);
      expect(submission, isA<SubscriptionRefused>());
    });

    testWidgets('a server is stored as the link came when no fingerprint is '
        'picked', (tester) async {
      final link = incomingLinkFrom(serverLink) as IncomingServer;
      final flow = flowFor(link);

      expect(flow.fingerprintChoice, 'chrome');
      final submission = await flow.submit();

      expect(submission, isA<ConfigsStored>());
      expect(storedBlobs, [link.server.rawLink]);
    });

    testWidgets(
      'a picked fingerprint, or the settings own, goes into the stored '
      'link',
      (tester) async {
        final link = incomingLinkFrom(serverLink) as IncomingServer;
        var flow = flowFor(link)..chooseFingerprint('firefox');
        await flow.submit();
        expect(storedBlobs.single, contains('fp=firefox'));
        expect(storedBlobs.single, isNot(contains('fp=chrome')));

        flow = flowFor(link)..chooseFingerprint(null);
        await flow.submit();
        expect(storedBlobs.single, isNot(contains('fp=')));
        expect(storedBlobs.single, endsWith('#Amsterdam'));
      },
    );

    testWidgets('one that arrives while a confirmation stands does not replace '
        'it', (tester) async {
      final first = incomingLinkFrom(subscriptionLink) as IncomingImport;
      final flow = flowFor(first);

      flow.confirmIncoming(
        incomingLinkFrom(serverLink) as IncomingImport,
        replacing: false,
      );

      expect(flow.confirming, same(first));
    });

    testWidgets('one that arrives while a server is being stored is ignored', (
      tester,
    ) async {
      final release = Completer<void>();
      final flow = flowFor(
        incomingLinkFrom(serverLink),
        beforeStoring: () => release.future,
      );

      final submission = flow.submit();
      await tester.pump();
      expect(flow.storing, isTrue);
      flow.confirmIncoming(
        incomingLinkFrom(subscriptionLink) as IncomingImport,
        replacing: false,
      );
      release.complete();
      await submission;

      expect(flow.confirming, isNotNull);
      expect(flow.confirming, isA<IncomingServer>());
      expect(storedBlobs, hasLength(1));
    });

    testWidgets('one that arrives while a submit awaits its read is ignored, '
        'and a second submit does not start another fetch', (tester) async {
      final read = Completer<ImportedLink>();
      var reads = 0;
      final flow = flowFor(
        null,
        read: (_) async {
          // The first read recognises the pasted text; the second is submit's.
          if (++reads == 1) {
            return const ImportedSubscription('https://a.example.invalid/s');
          }
          return read.future;
        },
      );
      flow.input.text = 'https://a.example.invalid/sub';
      await tester.pump();

      final first = flow.submit();
      expect(await flow.submit(), isA<NothingSubmitted>());
      flow.confirmIncoming(
        incomingLinkFrom(subscriptionLink) as IncomingImport,
        replacing: false,
      );
      read.complete(const ImportedSubscription('https://a.example.invalid/s'));
      await first;

      expect(flow.confirming, isNull);
      expect(fetchedUrls, ['https://a.example.invalid/s']);
    });

    IncomingConfigs servers() =>
        incomingLinkFrom(
              'glitch://import/${base64Text('vless://u@a.example.invalid:443#A\nvless://u@b.example.invalid:443#B')}',
            )
            as IncomingConfigs;

    testWidgets('servers a link carried fill an empty field, and Add stores '
        'them as a paste would', (tester) async {
      final flow = flowFor(null);
      final carried = servers();

      expect(flow.fillIncomingServers(carried.blob, replacing: false), isTrue);
      await tester.pump();
      expect(flow.input.text, carried.blob);
      expect(flow.step, AddConfigStep.rawConfig);
      expect(storedBlobs, isEmpty);

      await flow.submit();
      expect(storedBlobs, [carried.blob]);
    });

    testWidgets('servers a link from outside carried leave typed text as it '
        'was', (tester) async {
      final flow = flowFor(null);
      flow.input.text = 'vless://u@mine.example.invalid:443#mine';
      await tester.pump();
      expect(flow.step, AddConfigStep.rawConfig);

      expect(
        flow.fillIncomingServers(servers().blob, replacing: false),
        isFalse,
      );
      await tester.pump();

      expect(flow.input.text, 'vless://u@mine.example.invalid:443#mine');
    });

    testWidgets('servers a scan carried replace what the field held, as a '
        'paste does', (tester) async {
      final flow = flowFor(null);
      flow.input.text = 'vless://u@mine.example.invalid:443#mine';
      await tester.pump();

      final carried = servers();
      expect(flow.fillIncomingServers(carried.blob, replacing: true), isTrue);
      await tester.pump();

      expect(flow.input.text, carried.blob);
      expect(flow.step, AddConfigStep.rawConfig);
    });

    testWidgets('servers a scan carried replace the field and close the '
        'scanner even when the field held text', (tester) async {
      final flow = stubFlow(
        scanner: FakeQrScanner([const ScannerReady()]),
        scanHost: QrScanHost(),
      );
      addTearDown(flow.dispose);
      flow.input.text = 'vless://mine';
      await tester.pump();
      flow.openScanner();
      expect(flow.step, AddConfigStep.scanner);

      final carried = servers();
      expect(flow.fillIncomingServers(carried.blob, replacing: true), isTrue);
      await tester.pump();

      expect(flow.scan, isNull);
      expect(flow.input.text, carried.blob);
      expect(flow.step, AddConfigStep.rawConfig);
    });

    testWidgets('a stepper with a confirmation does not take them', (
      tester,
    ) async {
      final confirming = flowFor(incomingLinkFrom(subscriptionLink));

      confirming.fillIncomingServers(servers().blob, replacing: true);

      expect(confirming.input.text, isEmpty);
    });

    testWidgets('an idle stepper shows it, and one that is fetching is left '
        'alone', (tester) async {
      final idle = flowFor(null);
      idle.confirmIncoming(
        incomingLinkFrom(subscriptionLink) as IncomingImport,
        replacing: false,
      );
      expect(idle.step, AddConfigStep.linkConfirm);

      final fetching = flowFor(
        null,
        fetch: () => Completer<Result<FirstFetch, RepositoryFailure>>().future,
      );
      fetching.input.text = 'https://a.example.invalid/sub';
      await tester.pump();
      unawaited(fetching.submit());
      await tester.pump();
      expect(fetching.step, AddConfigStep.fetching);

      fetching.confirmIncoming(
        incomingLinkFrom(subscriptionLink) as IncomingImport,
        replacing: false,
      );
      expect(fetching.step, isNot(AddConfigStep.linkConfirm));
    });

    testWidgets('a stepper that is fetching or confirming is busy, an idle one '
        'is not', (tester) async {
      expect(flowFor(null).isBusy, isFalse);
      expect(flowFor(incomingLinkFrom(subscriptionLink)).isBusy, isTrue);

      final fetching = flowFor(
        null,
        fetch: () => Completer<Result<FirstFetch, RepositoryFailure>>().future,
      );
      fetching.input.text = 'https://a.example.invalid/sub';
      await tester.pump();
      unawaited(fetching.submit());
      await tester.pump();

      expect(fetching.isBusy, isTrue);
    });

    testWidgets('a stepper holding a pasted subscription is in use though it '
        'is not busy, and an idle one is not', (tester) async {
      final idle = flowFor(null);
      expect(idle.isInUse, isFalse);

      final pasted = flowFor(null);
      pasted.input.text = 'https://sub.example.invalid/api/token123';
      await tester.pump(const Duration(milliseconds: 500));

      expect(pasted.step, AddConfigStep.subscription);
      expect(pasted.isBusy, isFalse);
      expect(pasted.isInUse, isTrue);
    });

    testWidgets('a routing link pasted goes to the routing import', (
      tester,
    ) async {
      final flow = flowFor(null);
      const profile = '{"proxy":["example.org"]}';

      flow.input.text = 'glitch://routing/add/${base64Text(profile)}';
      await tester.pump();

      expect(routed, [profile]);
      expect(flow.step, AddConfigStep.empty);
    });
  });
}
