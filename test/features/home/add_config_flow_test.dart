// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';

import '../../support/base64_text.dart';
import '../../support/ended_leave.dart';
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
        replaceSubscriptionLink:
            (_, _, {onCreated, cancelled, letThrough}) =>
                fail('no link is replaced'),
        addSubscription:
            (_, {onCreated, cancelled, letThrough}) async =>
                throw UnimplementedError(),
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

    test('what is shown of a page inside a page is what is fetched', () async {
      String page(String host, String address) =>
          'https://$host.example.com/r'
          '?u=${Uri.encodeComponent('happ://add/$address')}';
      final fetched = <String>[];
      final flow = AddConfigFlow(
        replaceSubscriptionLink:
            (_, _, {onCreated, cancelled, letThrough}) =>
                fail('no link is replaced'),
        addSubscription: (url, {onCreated, cancelled, letThrough}) async {
          fetched.add(url);
          return const Err(SubscriptionUrlInvalid());
        },
        deleteSubscription: (_) async => const Ok(null),
        addConfigs:
            (_, {wireguardConfigName}) async => throw UnimplementedError(),
        readLink: (text) async => pastedLinkFrom(text),
      );
      addTearDown(flow.dispose);

      final nested = page('one', page('two', 'http://plain.example.com/x'));
      await flow.load('Your key: $nested');
      expect(flow.input.text, nested);
      expect(flow.step, AddConfigStep.subscription);
      await flow.submit();
      expect(fetched, [nested]);

      await flow.load('Your key: ${page('one', 'http://plain.example.com/x')}');
      expect(flow.input.text, 'http://plain.example.com/x');
      expect(flow.step, AddConfigStep.warnedLink);
      await flow.submit();
      expect(fetched.last, 'http://plain.example.com/x');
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
        replaceSubscriptionLink:
            (_, _, {onCreated, cancelled, letThrough}) =>
                fail('no link is replaced'),
        addSubscription: (url, {onCreated, cancelled, letThrough}) async {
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

    test(
      'a scan or deep link submits an Amnezia export with refused containers',
      () async {
        const config =
            '[Interface]\nJc = 4\n[Peer]\n'
            'Endpoint = awg.example.invalid:51820';
        final key =
            'vpn://${base64Text(jsonEncode({
              'containers': [
                {
                  'container': 'amnezia-awg',
                  'awg': {
                    'last_config': jsonEncode({'config': config}),
                  },
                },
                {'container': 'amnezia-openvpn'},
              ],
            }))}';
        for (final incoming in [
          scannedImportFrom(key),
          incomingLinkFrom('glitch://import/${base64Text(key)}'),
        ]) {
          expect(incoming, isA<IncomingServer>());
          await flowFor(incoming).submit();
          expect(storedBlobs, [key]);
          expect(
            parseConfigBlob(storedBlobs.single).failures.single,
            isA<UnsupportedServer>(),
          );
        }
      },
    );

    test(
      'a single readable server keeps the other lines of an incoming list',
      () async {
        const blob = 'vless://uuid@ams.example.invalid:443\nssr://unreadable';
        final incoming = incomingLinkFrom(
          'glitch://import/${base64Text(blob)}',
        );
        expect(incoming, isA<IncomingServer>());
        await flowFor(incoming).submit();
        expect(storedBlobs, [blob]);
      },
    );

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

  group('a subscription that brought no servers', () {
    const link = 'https://sub.example.invalid/api/token123';
    const other = 'https://sub.example.invalid/api/token456';
    const none = NoServers(NoServersReason.unreachable);
    final arrived = AddedSubscription(
      providerId: 7,
      name: 'Example VPN',
      serverCount: 3,
      trafficTotal: null,
      refillAt: null,
      expiresAt: null,
    );
    late List<(int, String)> replaced;
    late List<FetchLeave?> leaves;
    late List<String> asked;

    /// The next ask is held until this completes.
    Completer<void>? held;
    late List<Result<FirstFetch, RepositoryFailure>> answers;

    void clipboardHolds(FutureOr<String?> Function() text) {
      TestWidgetsFlutterBinding.ensureInitialized();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        final held = await text();
        return held == null ? null : {'text': held};
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
    }

    AddConfigFlow newFlow({
      IncomingConfig? incoming,
      bool savedBefore = false,
      Future<Result<void, RepositoryFailure>> Function(int)? deleteSubscription,
      PastedLinkReader? readLink,
    }) {
      Future<Result<FirstFetch, RepositoryFailure>> answer(
        FetchLeave? leave,
      ) async {
        final answer =
            answers.isEmpty
                ? const Ok<FirstFetch, RepositoryFailure>(
                  FirstFetchFailed(7, none),
                )
                : answers.removeAt(0);
        await held?.future;
        endLeave(leave, answer);
        return answer;
      }

      final flow = AddConfigFlow(
        addSubscription: (url, {onCreated, cancelled, letThrough}) {
          asked.add(url);
          leaves.add(letThrough);
          if (!savedBefore) onCreated?.call(7);
          return answer(letThrough);
        },
        replaceSubscriptionLink: (
          providerId,
          url, {
          onCreated,
          cancelled,
          letThrough,
        }) {
          leaves.add(letThrough);
          replaced.add((providerId, url));
          return answer(letThrough);
        },
        deleteSubscription:
            deleteSubscription ?? (_) async => fail('nothing is deleted'),
        addConfigs: (_, {wireguardConfigName}) async => fail('no config'),
        readLink: readLink ?? (text) async => ImportedSubscription(text.trim()),
        incoming: incoming,
      );
      addTearDown(() {
        if (!flow.isDisposed) flow.dispose();
      });
      return flow;
    }

    Future<AddConfigFlow> failedFlow({bool savedBefore = false}) async {
      final flow = newFlow(savedBefore: savedBefore);
      flow.input.text = link;
      await pumpEventQueue();
      await flow.submit();
      expect(flow.step, AddConfigStep.noServers);
      return flow;
    }

    setUp(() {
      replaced = [];
      asked = [];
      leaves = [];
      answers = [];
      held = null;
    });

    test('is mended by a scan, which takes the place of its address', () async {
      final flow = await failedFlow();

      expect(
        flow.confirmIncoming(
          const IncomingSubscription(url: other, maskedAddress: 'sub'),
          replacing: true,
        ),
        isTrue,
      );
      await flow.submit();

      expect(replaced, [(7, other)]);
    });

    group('and a link from outside', () {
      const elsewhere = 'https://other.example.invalid/api/token';

      bool open(AddConfigFlow flow, String url) => flow.confirmIncoming(
        IncomingSubscription(url: url, maskedAddress: 'sub'),
        replacing: false,
      );

      test('of the same provider is pasted over the refused one', () async {
        final flow = await failedFlow();
        expect(flow.isInUse, isFalse);

        expect(open(flow, other), isTrue);
        await pumpEventQueue();
        expect(flow.step, AddConfigStep.subscription);
        expect(flow.input.text, other);
        expect(asked, [link], reason: 'nothing is fetched before Add');

        await flow.submit();
        expect(replaced, [(7, other)]);
      });

      test('that is the same one is asked for again', () async {
        final flow = await failedFlow();

        expect(open(flow, link), isTrue);
        await pumpEventQueue();

        expect(asked, [link, link]);
        expect(flow.step, AddConfigStep.noServers);
      });

      test('is taken while the return from the page tries again, whose answer '
          'is dropped', () async {
        final flow = await failedFlow();
        answers = [Ok(FirstFetchLanded(arrived))];
        held = Completer();
        final again = flow.tryAgain();
        await pumpEventQueue();
        expect(flow.step, AddConfigStep.fetching);

        expect(open(flow, other), isTrue);
        await pumpEventQueue();
        expect(flow.step, AddConfigStep.subscription);
        final added = flow.submit();
        await pumpEventQueue();
        expect(replaced, [(7, other)]);

        held!.complete();
        await again;
        await added;
        expect(flow.added, isNull);
        expect(flow.step, AddConfigStep.noServers);
      });

      test('of another provider is confirmed and added on its own', () async {
        final flow = await failedFlow();

        expect(open(flow, elsewhere), isTrue);
        expect(flow.step, AddConfigStep.linkConfirm);

        await flow.submit();
        expect(replaced, isEmpty);
        expect(asked, [link, elsewhere]);
      });

      test('that names a server is confirmed, and several fill the '
          'field', () async {
        final one = await failedFlow();
        expect(
          one.confirmIncoming(
            incomingLinkFrom('glitch://import/vless://uuid@a.example.com:443#A')
                as IncomingImport,
            replacing: false,
          ),
          isTrue,
        );
        expect(one.step, AddConfigStep.linkConfirm);

        final several = await failedFlow();
        expect(
          several.fillIncomingServers('two servers', replacing: false),
          isTrue,
        );
        expect(several.input.text, 'two servers');
        expect(several.storedProviderId, isNull);
      });

      test('leaves a link that is not stored alone', () async {
        final flow = await failedFlow();
        flow.input.text = other;
        await pumpEventQueue();
        answers = [const Err(KillSwitchHolding())];
        await flow.submit();

        expect(open(flow, elsewhere), isFalse);
        expect(flow.isInUse, isTrue);
        expect(flow.input.text, other);
      });
    });

    test('saved before keeps its address: another link is an add of its '
        'own', () async {
      final flow = await failedFlow(savedBefore: true);

      flow.input.text = other;
      await pumpEventQueue();
      await flow.submit();

      expect(replaced, isEmpty);
      expect(asked, [link, other]);
    });

    test('is this add\'s no more once its link proved to be a saved '
        'one\'s', () async {
      final flow = await failedFlow();
      answers = [const Ok(FirstFetchFailed(3, none))];
      flow.input.text = other;
      await pumpEventQueue();
      await flow.submit();
      expect(replaced, [(7, other)]);

      flow.input.text = '${other}00';
      await pumpEventQueue();
      await flow.submit();
      expect(replaced, hasLength(1));
      expect(asked, [link, '${other}00']);
    });

    test('empties a masked field for typing when there is nothing to '
        'paste', () async {
      clipboardHolds(() => null);
      answers = [
        const Ok(FirstFetchFailed(7, NoServers(NoServersReason.refused))),
      ];
      final flow = newFlow(
        incoming: const IncomingSubscription(url: link, maskedAddress: 'sub'),
      );
      await flow.submit();
      expect(flow.fieldLocked, isTrue);

      await flow.pasteLink();
      expect(flow.input.text, isEmpty);
      expect(flow.fieldLocked, isFalse);
      expect(flow.fieldError, AddConfigFieldError.unreadable);
      expect(flow.noServers, isNull);

      flow.input.text = other;
      await pumpEventQueue();
      await flow.submit();
      expect(replaced, isEmpty);
      expect(asked, [link, other]);
    });

    group('stays as it is, and the next Add is an add of its own,', () {
      test('once the field was emptied', () async {
        final flow = await failedFlow();

        flow.input.clear();
        await pumpEventQueue();
        expect(flow.storedProviderId, isNull);
        flow.input.text = other;
        await pumpEventQueue();
        await flow.submit();

        expect(replaced, isEmpty);
        expect(asked, [link, other]);
      });

      test('when the field was emptied and a link came from '
          'outside', () async {
        final flow = await failedFlow();
        flow.input.clear();
        await pumpEventQueue();

        expect(
          flow.confirmIncoming(
            const IncomingSubscription(url: other, maskedAddress: 'sub'),
            replacing: false,
          ),
          isTrue,
        );
        await flow.submit();

        expect(replaced, isEmpty);
        expect(asked, [link, other]);
      });

      test('when a link of another host stands in the field, and stopping '
          'that add deletes nothing', () async {
        const elsewhere = 'https://other.example.invalid/api/token';
        var asks = 0;
        final flow = AddConfigFlow(
          addSubscription: (url, {onCreated, cancelled, letThrough}) async {
            if (++asks > 1) return Completer<Never>().future;
            onCreated?.call(7);
            return const Ok(FirstFetchFailed(7, none));
          },
          replaceSubscriptionLink:
              (_, _, {onCreated, cancelled, letThrough}) =>
                  fail('no link is replaced'),
          deleteSubscription: (_) async => fail('nothing is deleted'),
          addConfigs: (_, {wireguardConfigName}) async => fail('no config'),
          readLink: (text) async => ImportedSubscription(text.trim()),
        );
        addTearDown(flow.dispose);
        flow.input.text = link;
        await pumpEventQueue();
        await flow.submit();

        flow.input.text = elsewhere;
        await pumpEventQueue();
        unawaited(flow.submit());
        await pumpEventQueue();

        expect(asks, 2);
        expect(flow.storedProviderId, isNull);
        expect(flow.asksBeforeClosing, isTrue);
        await flow.stopFetching();
      });
    });

    test('is not told of a text that has changed since', () async {
      final flow = await failedFlow();
      flow.input.text = other;
      await pumpEventQueue();

      expect(flow.step, AddConfigStep.subscription);
      expect(flow.noServers, isNull);
    });

    group('Add takes the link that stood in the field at the press', () {
      test('and the field takes no other until it is read', () async {
        Completer<void>? reading;
        final flow = newFlow(
          readLink: (text) async {
            await reading?.future;
            return ImportedSubscription(text.trim());
          },
        );
        flow.input.text = link;
        await pumpEventQueue();

        reading = Completer();
        final adding = flow.submit();
        expect(flow.fieldLocked, isTrue);
        flow.input.text = other;
        reading.complete();
        await adding;

        expect(asked, [link]);
        expect(flow.input.text, link);
        expect(flow.step, AddConfigStep.noServers);
      });

      test('and a paste that answers after it is dropped', () async {
        final clipboard = Completer<String?>();
        clipboardHolds(() => clipboard.future);
        held = Completer();
        final flow = newFlow();
        flow.input.text = link;
        await pumpEventQueue();

        final pasting = flow.pasteLink();
        final adding = flow.submit();
        clipboard.complete(other);
        await pasting;
        held!.complete();
        await adding;

        expect(asked, [link]);
        expect(flow.input.text, link);
      });
    });

    group('Paste', () {
      test('of the link that brought none asks for it again', () async {
        clipboardHolds(() => link);
        final flow = await failedFlow();

        await flow.pasteLink();

        expect(asked, [link, link]);
        expect(replaced, isEmpty);
      });

      test('of the text the field holds already leaves it ready to '
          'add', () async {
        clipboardHolds(() => link);
        final flow = newFlow();

        await flow.pasteLink();
        await flow.pasteLink();

        expect(flow.step, AddConfigStep.subscription);
        expect(flow.canSubmit, isTrue);
      });

      test('over an empty clipboard says there is no link only where the field '
          'holds none', () async {
        clipboardHolds(() => null);
        final flow = newFlow(readLink: (text) async => pastedLinkFrom(text));
        await flow.pasteLink();
        expect(flow.fieldError, AddConfigFieldError.unreadable);

        flow.input.text = link;
        await pumpEventQueue();
        expect(flow.fieldError, isNull);
        await flow.pasteLink();
        expect(flow.fieldError, isNull);
        expect(flow.input.text, link);
        expect(flow.canSubmit, isTrue);

        await flow.load('$link $other');
        expect(flow.fieldError, AddConfigFieldError.several);
        await flow.pasteLink();
        expect(flow.fieldError, AddConfigFieldError.several);
      });

      test('over a clipboard that cannot be read says the same', () async {
        clipboardHolds(() => throw PlatformException(code: 'locked'));
        final flow = newFlow();
        await flow.pasteLink();
        expect(flow.fieldError, AddConfigFieldError.unreadable);
      });

      test('over an empty clipboard leaves a masked address that did not '
          'answer, and its Try again', () async {
        clipboardHolds(() => null);
        final flow = newFlow(
          incoming: const IncomingSubscription(url: link, maskedAddress: 'sub'),
        );
        await flow.submit();

        await flow.pasteLink();

        expect(flow.step, AddConfigStep.noServers);
        expect(flow.input.text, 'sub');
        expect(flow.fieldError, isNull);
      });
    });

    test('keeps in mind a page that did not open, whatever is tried '
        'again', () async {
      final flow = await failedFlow();
      flow.pageDidNotOpen('https://sub.example.invalid/account');

      await flow.tryAgain();

      expect(flow.unopenedPages, {'https://sub.example.invalid/account'});
    });

    test('keeps a masked address out of reach, and its tries ask for the '
        'real one', () async {
      final flow = newFlow(
        incoming: const IncomingSubscription(url: link, maskedAddress: 'sub'),
      );
      await flow.submit();

      expect(flow.step, AddConfigStep.noServers);
      expect(flow.input.text, 'sub');
      expect(flow.fieldLocked, isTrue);
      expect(flow.inputLocked, isFalse);

      flow.input.text = other;
      await pumpEventQueue();
      expect(flow.fieldLocked, isFalse);
    });

    test('shows the servers one of the app\'s own tries brought', () async {
      final flow = await failedFlow();

      flow.followTries(running: true, noServers: none);
      expect(flow.appIsTrying, isTrue);
      flow.showArrived(arrived);

      expect(flow.step, AddConfigStep.added);
      expect(flow.added, same(arrived));
    });

    test('leaves a text being changed alone when servers arrive', () async {
      final flow = await failedFlow();
      flow.input.text = other;
      await pumpEventQueue();

      flow.showArrived(arrived);

      expect(flow.step, AddConfigStep.subscription);
    });

    test('asks before a new link the kill switch held back is dropped, and '
        'tries that link again', () async {
      final flow = await failedFlow();
      flow.input.text = other;
      await pumpEventQueue();
      answers = [const Err(KillSwitchHolding())];
      await flow.submit();

      expect(flow.killSwitchHolds, isTrue);
      expect(flow.linkIsStored, isFalse);

      // What the old address comes to is not about the link in the field.
      flow.followTries(running: true, noServers: none);
      flow.showArrived(arrived);
      expect(flow.killSwitchHolds, isTrue);
      expect(flow.step, AddConfigStep.noServers);
      expect(flow.asksBeforeClosing, isTrue);

      await flow.tryAgain();
      expect(replaced, [(7, other), (7, other)]);
      expect(flow.linkIsStored, isTrue);
      expect(flow.asksBeforeClosing, isFalse);
    });

    group('let past the kill switch', () {
      final cdn = fetchOriginOf(Uri.parse('https://cdn.example.com/list'));

      Future<AddConfigFlow> heldFlow() async {
        answers = [const Err(KillSwitchHolding())];
        return failedFlow();
      }

      Future<void> allow(AddConfigFlow flow) =>
          flow.tryAgain(letThrough: FetchLeave({letThroughOriginOf(link)!}));

      test(
        'a masked link is kept for the next stepper, still masked',
        () async {
          final flow = newFlow(
            incoming: const IncomingSubscription(
              url: link,
              maskedAddress: 'sub',
            ),
          );
          answers = [const Err(KillSwitchHolding())];
          await flow.submit();

          final kept = flow.linkToKeep! as IncomingSubscription;
          expect((kept.url, kept.maskedAddress), (link, 'sub'));
          final next = newFlow(incoming: kept);
          await next.submit();
          expect(next.input.text, 'sub');
          expect(asked.last, link);
        },
      );

      group('after the question', () {
        final own = letThroughOriginOf(link)!;
        final confirmation = const IncomingSubscription(
          url: link,
          maskedAddress: 'sub',
        );

        test('Cancel leaves a link from outside on its confirmation', () async {
          final flow = newFlow(incoming: confirmation)
            ..askToBypass =
                (_, {last}) async => (isCancelled: true, leave: null);

          expect(await flow.submit(), isA<NothingSubmitted>());
          expect(flow.confirming, same(confirmation));
          expect(flow.step, AddConfigStep.linkConfirm);
          expect(flow.inputLocked, isFalse);
          expect(asked, isEmpty);
        });

        test('a link from outside waits for the question over a try', () async {
          final flow = await failedFlow();
          final answer = Completer<BypassAnswer>();
          flow.askToBypass = (_, {last}) => answer.future;
          final again = flow.tryAgain();
          await pumpEventQueue();

          expect(
            flow.confirmIncoming(
              const IncomingSubscription(url: other, maskedAddress: 'sub'),
              replacing: false,
            ),
            isFalse,
          );
          expect(flow.input.text, link);
          answer.complete((isCancelled: true, leave: null));
          expect(await again, isA<NothingSubmitted>());
          expect(flow.step, AddConfigStep.noServers);
        });

        test('one that waited for a connect is asked about once that '
            'failed', () async {
          answers = [
            const Err(KillSwitchHolding()),
            const Err(KillSwitchHolding()),
          ];
          var questions = 0;
          final flow = newFlow(incoming: confirmation)
            ..askToBypass =
                (_, {last}) async =>
                    ++questions == 1
                        ? ordinaryDownload
                        : (isCancelled: false, leave: FetchLeave({own}));

          await flow.submit();

          expect(questions, 2);
          expect(leaves.map((leave) => leave?.origins), [
            null,
            {own},
          ]);
        });

        test('a link from outside goes with the leave, asked once', () async {
          final questions = <String>[];
          final flow = newFlow(incoming: confirmation)
            ..askToBypass = (url, {last}) async {
              questions.add(url);
              return (isCancelled: false, leave: FetchLeave({own}));
            };

          await flow.submit();
          expect(questions, [link]);
          expect(leaves.single!.origins, {own});
        });
      });

      test('is asked once a press', () async {
        final flow = await heldFlow();
        expect(leaves, [null]);

        held = Completer<void>();
        final press = allow(flow);
        await allow(flow);
        expect(flow.step, AddConfigStep.fetching);
        expect(asked, [link, link]);

        held!.complete();
        await press;
        // The provider answered and gave no servers: its own reason stands, and
        // the next try is asked about anew.
        expect(flow.noServers, same(none));
        await flow.tryAgain();
        expect(leaves.last, isNull);
      });

      test('is not taken for the arrival of servers a saved subscription had '
          'before', () async {
        answers = [
          const Err(KillSwitchHolding()),
          endedBy(Ok(FirstFetchFailed(7, none)), NeedsOrigin(cdn)),
        ];
        final flow = await failedFlow(savedBefore: true);
        await allow(flow);

        flow.showArrived(arrived);
        expect(flow.step, AddConfigStep.noServers);
      });

      test('gives way to what the app\'s own try comes to', () async {
        final flow = await heldFlow();
        answers = [endedBy(Ok(FirstFetchFailed(7, none)), const BrokenOff())];
        await allow(flow);
        expect(flow.leave!.end, isA<BrokenOff>());

        flow.followTries(running: true, noServers: null);
        flow.followTries(running: false, noServers: none);
        expect(flow.leave, isNull);
        expect(flow.noServers, same(none));
      });

      test(
        'another link ends the allowed try of a stored subscription',
        () async {
          final flow = await failedFlow(savedBefore: true);
          answers = [const Err(KillSwitchHolding())];
          await flow.tryAgain();
          held = Completer<void>();
          final download = allow(flow);
          await pumpEventQueue();
          final leave = leaves.last!;

          final taken = flow.confirmIncoming(
            const IncomingSubscription(url: other, maskedAddress: 'sub'),
            replacing: false,
          );
          held!.complete();
          await download;
          expect(taken, isTrue);
          expect(leave.isCancelled, isTrue);
          expect(flow.input.text, other);
        },
      );

      test(
        'Stop cancels even when deletion fails and the panel stays open',
        () async {
          final flow = newFlow(
            deleteSubscription:
                (_) async => const Err(ProviderIsConnected('Remote')),
          );
          answers = [const Err(KillSwitchHolding())];
          flow.input.text = link;
          await pumpEventQueue();
          await flow.submit();
          held = Completer<void>();
          final download = allow(flow);
          await pumpEventQueue();
          expect(
            await flow.stopFetching(),
            isA<Err<void, RepositoryFailure>>(),
          );
          expect(leaves.last!.isCancelled, isTrue);
          held!.complete();
          await download;
        },
      );

      test(
        'Stop succeeds when a join already removed the new subscription',
        () async {
          final flow = newFlow(
            deleteSubscription: (id) async => Err(ProviderMissing(id)),
          );
          answers = [const Err(KillSwitchHolding())];
          flow.input.text = link;
          await pumpEventQueue();
          await flow.submit();
          held = Completer<void>();
          final download = allow(flow);
          await pumpEventQueue();
          final stopped = await flow.stopFetching();
          held!.complete();
          await download;
          expect(stopped, isA<Ok<void, RepositoryFailure>>());
          expect(leaves.last!.isCancelled, isTrue);
        },
      );

      test('ends when the container closes over it', () async {
        final flow = newFlow();
        answers = [const Err(KillSwitchHolding())];
        flow.input.text = link;
        await pumpEventQueue();
        await flow.submit();
        held = Completer<void>();
        unawaited(allow(flow));
        await pumpEventQueue();
        expect(leaves.last!.isCancelled, isFalse);

        flow.dispose();
        expect(leaves.last!.isCancelled, isTrue);
        held!.complete();
      });
    });
  });
}
