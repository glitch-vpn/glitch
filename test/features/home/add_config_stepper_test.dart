// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:flutter/services.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/utils/timestamp_format.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/data/live_session.dart' show ConnectionPhase;

import '../../support/copy_button.dart';
import '../../support/ended_leave.dart';
import '../../support/empty_subscription_home.dart' show arrivedOverride;
import '../../support/fake_qr_scanner.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/no_servers_store.dart';
import '../../support/panel_host.dart';
import '../../support/recording_url_launcher.dart';
import '../../support/pump_screen.dart';
import '../../support/subscription_details_fixture.dart';

final _translations = AppLocale.en.translations;
final _labels = _translations.addConfig;

const _subscriptionLink = 'https://spellbox.io/sub/8f3ac91e2b7d';
const _insecureLink = 'http://spellbox.io/sub/8f3ac91e2b7d';
const _localLink = 'https://192.168.1.1/sub/8f3ac91e2b7d';
const _localHttpLink = 'http://192.168.1.1/sub/8f3ac91e2b7d';
const _serverLink = 'vless://uuid@a.example.com:443#A';

final _summary = AddedSubscription(
  providerId: 7,
  name: 'Spellbox VPN',
  serverCount: 15,
  trafficTotal: 100 * 1024 * 1024 * 1024,
  refillAt: DateTime(2026, 9, 12),
  expiresAt: DateTime(2026, 9, 28),
);

/// Reads the text the way the stepper's own reader does for these inputs,
/// without the worker isolate, which the test clock never completes.
Future<ImportedLink> _readLink(String text) async {
  final trimmed = text.trim();
  if (trimmed.startsWith('crypt')) return const ImportedEncrypted('INCY');
  if (trimmed.startsWith('http')) return ImportedSubscription(trimmed);
  if (trimmed.startsWith('vless://')) return ImportedConfigs(trimmed);
  return const ImportedUnreadable();
}

typedef _Fetched = Result<FirstFetch, RepositoryFailure>;

class _Run {
  _Run({
    Future<_Fetched> Function(String url)? fetch,
    this.mode = ShellMode.mobile,
    this.savedBefore = false,
    this.clock = DateTime.now,
    NoServersStore? store,
    this.hold,
    this.outcome = const AddConfigOutcome(
      added: 1,
      duplicates: 0,
      rejected: [],
      unstored: [],
    ),
  }) : fetch = fetch ?? ((url) async => Ok(FirstFetchLanded(_summary))),
       store = store ?? NoServersStore();

  final Future<_Fetched> Function(String url) fetch;
  final ShellMode mode;

  /// Whether every address asked for is a subscription's that was there already.
  final bool savedBefore;
  final DateTime Function() clock;
  final AddConfigOutcome outcome;
  final deletedProviders = <int>[];
  bool Function()? cancelledProbe;
  final NoServersStore store;
  final KillSwitchHold? hold;
  final leaves = <FetchLeave?>[];
  final fetchedUrls = <String>[];
  final replacedLinks = <(int, String)>[];
  final storedBlobs = <String>[];

  /// What Paste finds.
  String clipboard = '';
  late final AddConfigFlow flow = AddConfigFlow(
    replaceSubscriptionLink: (
      providerId,
      url, {
      onCreated,
      cancelled,
      letThrough,
    }) {
      replacedLinks.add((providerId, url));
      return fetch(url);
    },
    addSubscription: (url, {onCreated, cancelled, letThrough}) {
      fetchedUrls.add(url);
      leaves.add(letThrough);
      cancelledProbe = cancelled;
      if (!savedBefore) onCreated?.call(7);
      return fetch(url).then((answer) {
        endLeave(letThrough, answer);
        return answer;
      });
    },
    addConfigs: (blob, {wireguardConfigName}) async {
      storedBlobs.add(blob);
      return outcome;
    },
    deleteSubscription: (providerId) async {
      deletedProviders.add(providerId);
      return const Ok(null);
    },
    readLink: _readLink,
    scanner: mode.hasCamera ? FakeQrScanner([const ScannerReady()]) : null,
    scanHost: mode.hasCamera ? QrScanHost() : null,
  );

  Future<void> open(
    WidgetTester tester, {
    Size? size,
    AppLocale locale = AppLocale.en,
    double interfaceScale = 1,
    List<Override> overrides = const [],
  }) async {
    await pumpPanelHost(
      tester,
      mode: mode,
      size: size,
      locale: locale,
      scale: interfaceScale,
      overrides: [
        subscriptionDetailsProvider(
          7,
        ).overrideWith((_) => spellboxDetails(added: flow.added)),
        clockProvider.overrideWithValue(clock),
        ...overrides,
        ...store.overrides,
        ...?hold?.overrides,
      ],
    );
    final host = tester.element(find.byKey(const Key('panel-host-body')));
    unawaited(showAddConfigPanel(host, flow: flow));
    await tester.pumpAndSettle();
  }
}

Future<void> _enter(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pumpAndSettle();
}

/// Pumped by hand: the fetching step holds a loader that never settles, and
/// settling would run a toast's own countdown out.
Future<void> _tapAdd(WidgetTester tester) async {
  await tester.tap(find.text(_labels.submit));
  await _pumpStep(tester);
}

Future<void> _pumpStep(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

GlitchField _field(WidgetTester tester) =>
    tester.widget<GlitchField>(find.byType(GlitchField));

bool _addEnabled(WidgetTester tester) =>
    tester
        .widget<GlitchButton>(
          find.ancestor(
            of: find.text(_labels.submit),
            matching: find.byType(GlitchButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  setUpAll(loadAppFonts);

  for (final (state, down, title) in [
    (SubscriptionState.paymentRequired, 1, 'Payment required'),
    (SubscriptionState.paymentRequired, 99, 'Traffic used up'),
    (SubscriptionState.ok, 99, 'Traffic used up'),
    (SubscriptionState.ended, 1, 'The provider rejected the update'),
  ]) {
    testWidgets('the added $state list says $title before Done', (
      tester,
    ) async {
      final added = AddedSubscription.fromSubscription(
        subscriptionWithProvider(
          state: state,
          trafficUp: 1,
          trafficDown: down,
          trafficTotal: 100,
        ),
        serverCount: 2,
        refused: const [],
      );
      await pumpScreen(
        tester,
        Scaffold(body: AddedSummary(added: added)),
        overrides: [
          subscriptionDetailsProvider(
            added.providerId,
          ).overrideWith((_) => null),
        ],
      );
      expect(find.text(title), findsOneWidget);
      if (down == 99) {
        expect(find.text('Payment required'), findsNothing);
      }
    });
  }

  testWidgets('the added list stops reporting spent traffic at reset', (
    tester,
  ) async {
    final refill = DateTime(2026, 8, 12, 14);
    var now = refill.subtract(const Duration(minutes: 1));
    final added = AddedSubscription.fromSubscription(
      subscriptionWithProvider(
        state: SubscriptionState.paymentRequired,
        trafficDown: 100,
        trafficTotal: 100,
        refillAt: refill,
      ),
      serverCount: 2,
      refused: const [],
    );
    await pumpScreen(
      tester,
      Scaffold(body: AddedSummary(added: added)),
      // Riverpod pauses the clock while the summary is offstage.
      tickersEnabled: true,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        subscriptionDetailsProvider(added.providerId).overrideWith((_) => null),
      ],
    );
    expect(find.text('Traffic used up'), findsOneWidget);
    now = refill;
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.text('Payment required'), findsOneWidget);
    expect(find.text('Traffic used up'), findsNothing);
  });

  testWidgets('the address on the confirmation is copied as a secret', (
    tester,
  ) async {
    final secrets = <String?>[];
    captureSecretClipboard(secrets.add);
    final run = _Run();
    await run.open(tester);
    run.flow.confirmIncoming(
      const IncomingSubscription(
        url: _subscriptionLink,
        maskedAddress: 'spellbox.io',
      ),
      replacing: true,
    );
    await tester.pumpAndSettle();

    await tester.tap(
      findIconButton(AppLocale.en.buildSync().accessibility.copy),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(secrets, [_subscriptionLink]);
  });

  for (final interfaceScale in [1.0, 1.5]) {
    testWidgets(
      'expanded formats leave the full Russian placeholder visible at interface ×$interfaceScale',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final run = _Run();
        await run.open(
          tester,
          size: const Size(360, 640),
          locale: AppLocale.ru,
          interfaceScale: interfaceScale,
        );

        final words = AppLocale.ru.buildSync().addConfig;
        final formats = find.text(words.formats.toggle);
        await tester.ensureVisible(formats);
        await tester.pumpAndSettle();
        await tester.tap(formats);
        await tester.pumpAndSettle();
        expect(run.flow.formatsOpen, isTrue);
        final hint = tester.getRect(find.text(words.fieldPlaceholder));
        final field = tester.getRect(find.byType(GlitchField));
        expect(hint.top, greaterThanOrEqualTo(field.top));
        expect(hint.bottom, lessThanOrEqualTo(field.bottom));
      },
    );
  }

  testWidgets('typing keeps the field and its focus while the link starts to '
      'read', (tester) async {
    final run = _Run();
    await run.open(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final editable = tester.state(find.byType(EditableText));

    const typed = 'https://sub.example.invalid/abc';
    for (var length = 1; length <= typed.length; length++) {
      await tester.enterText(
        find.byType(TextField),
        typed.substring(0, length),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.state(find.byType(EditableText)), same(editable));
      expect(_field(tester).focusNode?.hasFocus ?? true, isTrue);
    }
    expect(run.flow.input.text, typed);
    expect(run.flow.step, AddConfigStep.subscription);
  });

  testWidgets('a subscription link goes from the field to its summary', (
    tester,
  ) async {
    final fetching = Completer<_Fetched>();
    final run = _Run(fetch: (_) => fetching.future);
    await run.open(tester);

    expect(find.text(_labels.title), findsOneWidget);
    expect(find.text(_labels.fieldPlaceholder), findsOneWidget);
    expect(_addEnabled(tester), isFalse);

    await _enter(tester, _subscriptionLink);
    expect(run.flow.step, AddConfigStep.subscription);
    expect(_field(tester).tone, GlitchFieldTone.none);
    expect(_addEnabled(tester), isTrue);

    await _tapAdd(tester);
    expect(run.fetchedUrls, [_subscriptionLink]);
    expect(run.flow.step, AddConfigStep.fetching);
    expect(find.text(_labels.fetching), findsOneWidget);
    expect(find.text(_labels.subscriptionKind), findsOneWidget);
    expect(_field(tester).enabled, isFalse);

    fetching.complete(Ok(FirstFetchLanded(_summary)));
    await _pumpStep(tester);

    expect(find.text(_labels.addedTitle), findsOneWidget);
    expect(find.text('Spellbox VPN'), findsOneWidget);
    expect(find.text(_labels.facts.servers), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('100 GB'), findsOneWidget);
    expect(find.text('12.09.2026'), findsOneWidget);
    expect(find.text('28.09.2026'), findsOneWidget);
    expect(find.byType(GlitchField), findsNothing);

    await tester.tap(find.text(_labels.done));
    await tester.pumpAndSettle();
    expect(find.byType(GlitchSheet), findsNothing);
  });

  testWidgets('a subscription saved before is shown, and not called added', (
    tester,
  ) async {
    final run = _Run(savedBefore: true);
    await run.open(tester);

    await _enter(tester, _subscriptionLink);
    await _tapAdd(tester);

    expect(run.flow.step, AddConfigStep.added);
    expect(find.text(_labels.addedTitle), findsNothing);
    expect(find.text(_translations.subscriptionDetails.title), findsOneWidget);
    expect(find.text('Spellbox VPN'), findsOneWidget);
  });

  testWidgets('a summary tells what did not read and leaves out a fact the '
      'provider did not report', (tester) async {
    final run = _Run(
      fetch:
          (_) async => const Ok(
            FirstFetchLanded(
              AddedSubscription(
                providerId: 7,
                name: 'Spellbox VPN',
                serverCount: 3,
                refused: [MalformedLink('ss://…', 'unreadable link')],
              ),
            ),
          ),
    );
    await run.open(tester);

    await _enter(tester, _subscriptionLink);
    await _tapAdd(tester);

    expect(find.text(_labels.facts.servers), findsOneWidget);
    expect(find.text(_labels.facts.trafficLimit), findsNothing);
    expect(find.text(_labels.facts.trafficReset), findsNothing);
    expect(find.text(_labels.facts.expires), findsNothing);
    expect(find.text(_labels.rejected(count: 1)), findsOneWidget);
  });

  testWidgets('a raw config is stored and closes with its toast', (
    tester,
  ) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, _serverLink);
    expect(run.flow.step, AddConfigStep.rawConfig);
    expect(_field(tester).tone, GlitchFieldTone.none);

    await _tapAdd(tester);

    expect(run.storedBlobs, [_serverLink]);
    expect(run.fetchedUrls, isEmpty);
    expect(find.byType(GlitchSheet), findsNothing);
    expect(find.text(_labels.added(count: 1)), findsOneWidget);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.success,
    );
  });

  testWidgets('a server that is not supported is told as one', (tester) async {
    final run = _Run(
      outcome: const AddConfigOutcome(
        added: 0,
        duplicates: 0,
        rejected: [UnsupportedServer('ss://…')],
        unstored: [],
      ),
    );
    await run.open(tester);

    await _enter(tester, _serverLink);
    await _tapAdd(tester);

    expect(
      find.text(
        [
          _labels.rejected(count: 1),
          t.subscription.noServers.unsupportedFormat,
        ].join('\n'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a mixed outcome stands one part per line in its toast', (
    tester,
  ) async {
    final run = _Run(
      outcome: const AddConfigOutcome(
        added: 2,
        duplicates: 1,
        rejected: [UnsupportedScheme('ssr://x', 'ssr')],
        unstored: [],
      ),
    );
    await run.open(tester);

    await _enter(tester, _serverLink);
    await _tapAdd(tester);

    expect(
      find.text(
        [
          _labels.added(count: 2),
          _labels.duplicates(count: 1),
          _labels.rejected(count: 1),
        ].join('\n'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an http link warns and still adds', (tester) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, _insecureLink);

    expect(run.flow.step, AddConfigStep.warnedLink);
    expect(_field(tester).tone, GlitchFieldTone.warning);
    expect(find.text(_labels.insecureLink), findsOneWidget);
    expect(_addEnabled(tester), isTrue);

    await _tapAdd(tester);
    expect(run.fetchedUrls, [_insecureLink]);
  });

  testWidgets('an https link to a local address warns as local and still '
      'adds', (tester) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, _localLink);

    expect(run.flow.step, AddConfigStep.warnedLink);
    expect(_field(tester).tone, GlitchFieldTone.warning);
    expect(find.text(_labels.localLink), findsOneWidget);
    expect(find.text(_labels.insecureLink), findsNothing);
    expect(_addEnabled(tester), isTrue);

    await _tapAdd(tester);
    expect(run.fetchedUrls, [_localLink]);
  });

  testWidgets('an http link to a local address warns as insecure', (
    tester,
  ) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, _localHttpLink);

    expect(run.flow.step, AddConfigStep.warnedLink);
    expect(find.text(_labels.insecureLink), findsOneWidget);
    expect(find.text(_labels.localLink), findsNothing);
  });

  testWidgets('text that reads as nothing is an error and cannot be added', (
    tester,
  ) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, 'hello');

    expect(run.flow.step, AddConfigStep.empty);
    expect(_field(tester).tone, GlitchFieldTone.error);
    expect(find.text(_translations.addConfig.noLinkOrConfig), findsOneWidget);
    expect(_addEnabled(tester), isFalse);

    await _enter(tester, '');
    expect(_field(tester).tone, GlitchFieldTone.none);
  });

  testWidgets('a crypt link says it is not supported', (tester) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, 'crypt2://abc');

    expect(find.text(_labels.appLinks(app: 'INCY')), findsOneWidget);
    expect(_addEnabled(tester), isFalse);
  });

  group('QR beside Paste', () {
    // The top bar behind the panel has a QR of its own; the stepper's
    // stands last.
    GlitchButton qrButton(WidgetTester tester) => tester.widget<GlitchButton>(
      find
          .ancestor(
            of: find.byIcon(GlitchIcons.qrScan),
            matching: find.byType(GlitchButton),
          )
          .last,
    );

    testWidgets('stands disabled with Paste while the first fetch runs and '
        'comes back once it failed', (tester) async {
      final fetching = Completer<_Fetched>();
      final run = _Run(fetch: (_) => fetching.future);
      await run.open(tester);
      expect(qrButton(tester).onPressed, isNotNull);

      await _enter(tester, _subscriptionLink);
      await _tapAdd(tester);
      expect(run.flow.step, AddConfigStep.fetching);
      expect(qrButton(tester).onPressed, isNull);

      fetching.complete(
        const Ok(
          FirstFetchFailed(
            7,
            NoServers(
              NoServersReason.providerDown,
              failure: FetchFailure(
                FetchFailureKind.serverUnavailable,
                status: 503,
              ),
            ),
          ),
        ),
      );
      await _pumpStep(tester);
      expect(run.flow.step, AddConfigStep.noServers);
      expect(qrButton(tester).onPressed, isNotNull);
    });
  });

  group('closing while the first fetch runs', () {
    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      group('in ${mode.name}', () {
        Future<_Run> fetching(WidgetTester tester) async {
          final pending = Completer<_Fetched>();
          final run = _Run(fetch: (_) => pending.future, mode: mode);
          await run.open(tester);
          await _enter(tester, _subscriptionLink);
          await _tapAdd(tester);
          expect(run.flow.step, AddConfigStep.fetching);
          return run;
        }

        testWidgets('asks, and Cancel returns to the loader', (tester) async {
          final run = await fetching(tester);

          await tester.binding.handlePopRoute();
          await _pumpStep(tester);

          expect(find.text(_labels.exit.title), findsOneWidget);
          expect(find.text(_labels.exit.body), findsOneWidget);

          await tester.tap(find.text(_translations.common.cancel));
          await _pumpStep(tester);

          expect(find.text(_labels.exit.title), findsNothing);
          expect(find.text(_labels.fetching), findsOneWidget);
          expect(run.flow.step, AddConfigStep.fetching);
          expect(run.deletedProviders, isEmpty);
          expect(run.cancelledProbe!(), isFalse);
        });

        testWidgets('Stop ends the retries, deletes the group and closes', (
          tester,
        ) async {
          final run = await fetching(tester);

          await tester.binding.handlePopRoute();
          await _pumpStep(tester);
          await tester.tap(find.text(_labels.exit.verb));
          await tester.pumpAndSettle();

          expect(run.deletedProviders, [7]);
          expect(run.cancelledProbe!(), isTrue);
          expect(find.byType(GlitchSheet), findsNothing);
          expect(find.byType(GlitchDrawer), findsNothing);
        });
      });
    }
  });

  group('a subscription that brought no servers', () {
    _Fetched none(NoServers noServers) => Ok(FirstFetchFailed(7, noServers));
    const down = NoServers(
      NoServersReason.providerDown,
      failure: FetchFailure(FetchFailureKind.serverUnavailable, status: 503),
    );
    const limit = NoServers(
      NoServersReason.deviceLimit,
      providerText: 'Device limit reached: 3 of 3.',
    );
    const refused = NoServers(
      NoServersReason.refused,
      failure: FetchFailure(FetchFailureKind.rejected, status: 403),
    );
    final words = _translations.subscription;
    final tryAgain = find.text(_translations.appUpdate.tryAgain);
    final later = find.text(_translations.appUpdate.later);

    void expectClosed() {
      expect(find.byType(GlitchSheet), findsNothing);
      expect(find.byType(GlitchDrawer), findsNothing);
      expect(find.text(_labels.exit.title), findsNothing);
    }

    void comeBack(WidgetTester tester) {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      group('in ${mode.name}', () {
        Future<_Run> open(
          WidgetTester tester,
          NoServers noServers, {
          String? webPageUrl,
          String? supportUrl,
          Future<_Fetched> Function(String url)? fetch,
        }) async {
          final run = _Run(
            fetch: fetch ?? (_) async => none(noServers),
            mode: mode,
            store: NoServersStore(
              subscriptionWithProvider(
                providerId: 7,
                subscriptionHost: 'spellbox.io',
                noServers: noServers,
                webPageUrl: webPageUrl,
                supportUrl: supportUrl,
              ),
            ),
          );
          await run.open(tester);
          await _enter(tester, _subscriptionLink);
          await _tapAdd(tester);
          await _pumpStep(tester);
          return run;
        }

        testWidgets('says why, over a link that can be mended', (tester) async {
          final run = await open(tester, down);

          expect(run.flow.step, AddConfigStep.noServers);
          expect(
            find.text(_labels.failure.serverUnavailable(status: 503)),
            findsOneWidget,
          );
          expect(find.text(_labels.valid), findsNothing);
          expect(find.text(_labels.addedTitle), findsNothing);
          expect(_field(tester).enabled, isTrue);
          expect(run.flow.input.text, _subscriptionLink);
        });

        testWidgets('Try again asks for the same subscription', (tester) async {
          final answers = [
            none(down),
            Ok<FirstFetch, RepositoryFailure>(FirstFetchLanded(_summary)),
          ];
          final run = await open(
            tester,
            down,
            fetch: (_) async => answers.removeAt(0),
          );

          await tester.tap(tryAgain);
          await _pumpStep(tester);

          expect(run.fetchedUrls, [_subscriptionLink, _subscriptionLink]);
          expect(run.replacedLinks, isEmpty);
          expect(run.flow.step, AddConfigStep.added);
        });

        testWidgets('Later, and any other close, keep it and ask nothing', (
          tester,
        ) async {
          final run = await open(tester, down);
          await tester.tap(later);
          await tester.pumpAndSettle();
          expectClosed();
          expect(run.deletedProviders, isEmpty);
        });

        testWidgets('Back keeps it and asks nothing', (tester) async {
          final run = await open(tester, down);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expectClosed();
          expect(run.deletedProviders, isEmpty);
        });

        testWidgets('Back during Try again keeps it and asks nothing', (
          tester,
        ) async {
          var first = true;
          final run = await open(
            tester,
            down,
            fetch: (_) {
              if (!first) return Completer<_Fetched>().future;
              first = false;
              return Future.value(none(down));
            },
          );
          await tester.tap(tryAgain);
          await _pumpStep(tester);
          expect(run.flow.step, AddConfigStep.fetching);
          expect(find.text(_labels.valid), findsNothing);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expectClosed();
          expect(run.deletedProviders, isEmpty);
        });

        testWidgets('a changed link replaces the address of the same one', (
          tester,
        ) async {
          final run = await open(tester, down);

          await _enter(tester, '${_subscriptionLink}00');
          expect(run.flow.step, AddConfigStep.subscription);
          await _tapAdd(tester);

          expect(run.replacedLinks, [(7, '${_subscriptionLink}00')]);
          expect(run.fetchedUrls, [_subscriptionLink]);
        });

        testWidgets('at the device limit Account opens the page, and the app '
            'tries again once the person is back', (tester) async {
          final browser = RecordingUrlLauncher()..install();
          final run = await open(
            tester,
            limit,
            webPageUrl: 'https://spellbox.io/account',
          );
          expect(find.text(words.noServers.deviceLimit), findsOneWidget);
          expect(
            find.textContaining('3 of 3', findRichText: true),
            findsOneWidget,
          );

          await tester.tap(find.text(_translations.serverSelection.account));
          await _pumpStep(tester);
          expect(browser.launched, ['https://spellbox.io/account']);
          expect(run.fetchedUrls, hasLength(1));

          comeBack(tester);
          await _pumpStep(tester);
          expect(run.fetchedUrls, hasLength(2));

          comeBack(tester);
          await _pumpStep(tester);
          expect(run.fetchedUrls, hasLength(2), reason: 'once a visit');
        });

        testWidgets('a page no browser opens gives way to Try again, and no '
            'later return starts a try', (tester) async {
          final browser =
              RecordingUrlLauncher()
                ..opens = false
                ..install();
          final run = await open(
            tester,
            limit,
            webPageUrl: 'https://spellbox.io/account',
          );

          await tester.tap(find.text(_translations.serverSelection.account));
          await _pumpStep(tester);
          expect(browser.launched, hasLength(1));
          expect(tryAgain, findsOneWidget);

          comeBack(tester);
          await _pumpStep(tester);
          expect(run.fetchedUrls, hasLength(1));
        });

        testWidgets(
          'Paste link over an empty clipboard says there is no link',
          (tester) async {
            final run = await open(tester, refused);
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
              SystemChannels.platform,
              (call) async => null,
            );
            addTearDown(
              () => tester.binding.defaultBinaryMessenger
                  .setMockMethodCallHandler(SystemChannels.platform, null),
            );

            await tester.tap(find.text(words.pasteLink));
            await _pumpStep(tester);

            expect(find.text(_labels.noLinkOrConfig), findsOneWidget);
            expect(run.flow.input.text, _subscriptionLink);
            expect(_field(tester).enabled, isTrue);
          },
        );

        testWidgets('with no page of the provider the step is Try again', (
          tester,
        ) async {
          await open(tester, limit, supportUrl: 'tg://resolve?domain=x');
          expect(tryAgain, findsOneWidget);
        });

        for (final answer in [
          refused,
          const NoServers(NoServersReason.noSubscription),
        ]) {
          testWidgets(
            'Paste link replaces the address after ${answer.reason.name}',
            (tester) async {
              final run = await open(tester, answer);
              expect(tryAgain, findsNothing);
              expect(
                find.text(_translations.accessibility.paste),
                findsNothing,
              );
              final paste = find.text(words.pasteLink);

              tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
                SystemChannels.platform,
                (call) async =>
                    call.method == 'Clipboard.getData'
                        ? {'text': run.clipboard}
                        : null,
              );
              addTearDown(
                () => tester.binding.defaultBinaryMessenger
                    .setMockMethodCallHandler(SystemChannels.platform, null),
              );

              run.clipboard = _subscriptionLink;
              await tester.tap(paste);
              await _pumpStep(tester);
              expect(
                run.fetchedUrls,
                hasLength(2),
                reason: 'the same is asked for',
              );

              run.clipboard = '${_subscriptionLink}00';
              await tester.tap(paste);
              await _pumpStep(tester);
              expect(run.flow.step, AddConfigStep.subscription);
              expect(run.flow.input.text, '${_subscriptionLink}00');
            },
          );
        }

        testWidgets('Paste, and QR where there is a camera, come back once a '
            'refused link is changed or emptied', (tester) async {
          final run = await open(tester, refused);
          final paste = find.text(_translations.accessibility.paste);
          final scan = find.descendant(
            of: find.byType(AddConfigStepperBody),
            matching: find.byIcon(GlitchIcons.qrScan),
          );
          final scans = mode.hasCamera ? findsOneWidget : findsNothing;
          expect(paste, findsNothing);

          await _enter(tester, '${_subscriptionLink}00');
          expect(paste, findsOneWidget);
          expect(scan, scans);

          await _enter(tester, '');
          expect(paste, findsOneWidget);
          expect(scan, scans);

          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            (call) async => null,
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(SystemChannels.platform, null),
          );
          await tester.tap(paste);
          await _pumpStep(tester);
          expect(find.text(_labels.noLinkOrConfig), findsOneWidget);
          expect(run.fetchedUrls, hasLength(1));
        });

        testWidgets(
          'an automatic try joins a saved subscription and shows its servers',
          (tester) async {
            final run = _Run(
              mode: mode,
              fetch: (_) async => none(down),
              store: NoServersStore(
                subscriptionWithProvider(providerId: 7, noServers: down),
              ),
            );
            await run.open(
              tester,
              overrides: [
                vpnServiceProvider.overrideWithValue(FakeVpnService()),
                arrivedOverride,
              ],
            );
            await _enter(tester, _subscriptionLink);
            await _tapAdd(tester);
            run.store.fetching = {7};
            await _pumpStep(tester);
            expect(find.text(_labels.fetching), findsOneWidget);
            final container = ProviderScope.containerOf(
              tester.element(find.byType(AddConfigTriesFollower)),
              listen: false,
            );
            final db = container.read(appDatabaseProvider);
            for (final id in [6, 7]) {
              await db
                  .into(db.providers)
                  .insert(subscriptionProvider(id, 'Saved'));
              await db
                  .into(db.subscriptions)
                  .insert(
                    SubscriptionsCompanion.insert(
                      providerId: Value(id),
                      url: _subscriptionLink,
                    ),
                  );
            }
            expect(
              await container.read(configRepositoryProvider).joinSameAddress(),
              isA<Ok>(),
            );
            run.store.row = subscriptionWithProvider(providerId: 6);
            run.store.fetching = {};
            await pumpFrames(tester);
            expect(run.flow.appIsTrying, isFalse);
            expect(run.flow.step, AddConfigStep.added);
            expect(run.flow.added?.providerId, 6);
            expect(run.flow.added?.serverCount, 15);
            expect(run.flow.addedIsNew, isFalse);
          },
        );

        testWidgets('follows the tries the app makes by itself', (
          tester,
        ) async {
          final run = await open(tester, down);

          run.store.fetching = {7};
          await _pumpStep(tester);
          expect(find.text(_labels.fetching), findsOneWidget);
          expect(run.flow.step, AddConfigStep.noServers);

          run.store.row = subscriptionWithProvider(
            providerId: 7,
            noServers: const NoServers(NoServersReason.offline),
          );
          run.store.fetching = {};
          await _pumpStep(tester);
          await _pumpStep(tester);
          expect(find.text(_translations.common.noInternet), findsOneWidget);
          expect(tryAgain, findsOneWidget);
        });
      });
    }

    testWidgets(
      'the kill switch keeps the drawer and the link',
      (tester) async {
        final answers = <_Fetched>[
          const Err(KillSwitchHolding()),
          Ok(FirstFetchLanded(_summary)),
        ];
        final hold = KillSwitchHold();
        final run = _Run(
          fetch: (_) async => answers.removeAt(0),
          mode: ShellMode.desktopSimple,
          hold: hold,
        );
        await run.open(tester);
        await _enter(tester, _subscriptionLink);
        await _tapAdd(tester);

        expect(find.byType(GlitchDrawer), findsOneWidget);
        expect(find.byType(GlitchToast), findsNothing);
        expect(find.text(words.noServers.killSwitch), findsOneWidget);
        expect(run.flow.input.text, _subscriptionLink);
        // Nothing is stored, so closing would drop the link.
        expect(later, findsNothing);
        expect(run.flow.asksBeforeClosing, isTrue);

        hold.killSwitch.setOn(false);
        await _pumpStep(tester);
        await tester.tap(tryAgain);
        await _pumpStep(tester);
        expect(run.flow.step, AddConfigStep.added);
      },
      variant: const TargetPlatformVariant({TargetPlatform.windows}),
    );

    group('the kill switch holds the download', () {
      const windows = TargetPlatformVariant({TargetPlatform.windows});
      final letThrough = words.noServers.letThrough;
      final allow = find.text(letThrough.allow);
      final host = letThroughOriginOf(_subscriptionLink)!.host;
      final cdn = fetchOriginOf(Uri.parse('https://cdn.example.com/list'));
      const unreachable = NoServers(NoServersReason.unreachable);

      Future<_Run> open(
        WidgetTester tester,
        List<_Fetched> answers, {
        KillSwitchHold? hold,
        ShellMode mode = ShellMode.desktopSimple,
        String link = _subscriptionLink,
      }) async {
        final run = _Run(
          fetch: (_) async => answers.removeAt(0),
          mode: mode,
          hold: hold ?? KillSwitchHold(),
        );
        await run.open(tester);
        await _enter(tester, link);
        await _tapAdd(tester);
        return run;
      }

      for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
        testWidgets('Allow names the host and leads to the servers, '
            '${mode.name}', (tester) async {
          final run = await open(tester, [
            const Err(KillSwitchHolding()),
            Ok(FirstFetchLanded(_summary)),
          ], mode: mode);

          expect(find.text(words.noServers.killSwitch), findsOneWidget);
          expect(find.text(letThrough.onceTo(host: host)), findsOneWidget);
          expect(tryAgain, findsNothing);
          expect(later, findsNothing);
          expect(run.leaves, [null]);

          await tester.tap(allow);
          await _pumpStep(tester);
          expect(run.leaves.last!.origins, {
            letThroughOriginOf(_subscriptionLink),
          });
          expect(run.flow.step, AddConfigStep.added);
        }, variant: windows);
      }

      testWidgets('an http link says it goes without encryption', (
        tester,
      ) async {
        await open(tester, [
          const Err(KillSwitchHolding()),
        ], link: _insecureLink);
        expect(
          find.text(letThrough.onceToUnencrypted(host: host)),
          findsOneWidget,
        );
      }, variant: windows);

      testWidgets('a move asks only for the new address', (tester) async {
        final run = await open(tester, [
          const Err(KillSwitchHolding()),
          endedBy(Ok(FirstFetchFailed(7, unreachable)), NeedsNewAddress(cdn)),
          Ok(FirstFetchLanded(_summary)),
        ]);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(find.text(letThrough.redirect(host: cdn.host)), findsOneWidget);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(run.leaves.last!.origins, {cdn});
        expect(run.leaves.last!.forMove, isTrue);
        expect(run.flow.step, AddConfigStep.added);
      }, variant: windows);

      testWidgets('a redirect is told and asked about', (tester) async {
        final run = await open(tester, [
          const Err(KillSwitchHolding()),
          endedBy(Ok(FirstFetchFailed(7, unreachable)), NeedsOrigin(cdn)),
          Ok(FirstFetchLanded(_summary)),
        ]);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(find.text(letThrough.redirect(host: cdn.host)), findsOneWidget);
        expect(find.text(letThrough.once), findsOneWidget);
        expect(later, findsOneWidget);

        await tester.tap(allow);
        await _pumpStep(tester);
        expect(run.leaves.last!.origins, {
          letThroughOriginOf(_subscriptionLink),
          cdn,
        });
        expect(run.flow.step, AddConfigStep.added);
      }, variant: windows);

      for (final (end, title) in [
        (const NotLetThrough(), letThrough.notLetThrough),
        (const BrokenOff(), letThrough.interrupted),
      ]) {
        testWidgets('«$title», and Try again asks to allow anew', (
          tester,
        ) async {
          final run = await open(tester, [
            const Err(KillSwitchHolding()),
            endedBy(Ok(FirstFetchFailed(7, unreachable)), end),
            const Err(KillSwitchHolding()),
          ]);
          await tester.tap(allow);
          await _pumpStep(tester);
          expect(find.text(title), findsOneWidget);
          expect(allow, findsNothing);

          await tester.tap(tryAgain);
          await _pumpStep(tester);
          expect(run.leaves.last, isNull);
          expect(find.text(letThrough.onceTo(host: host)), findsOneWidget);
          expect(allow, findsOneWidget);
        }, variant: windows);
      }

      testWidgets('any other end has the words it always has', (tester) async {
        await open(tester, [
          const Err(KillSwitchHolding()),
          const Ok(FirstFetchFailed(7, down)),
        ]);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(
          find.text(_labels.failure.serverUnavailable(status: 503)),
          findsOneWidget,
        );
        expect(tryAgain, findsOneWidget);
      }, variant: windows);

      final service = _translations.settings.killSwitch;
      testWidgets(
        'a service that does not start says so, and Try again asks for what '
        'was allowed',
        (tester) async {
          final run = await open(tester, [
            const Err(KillSwitchHolding()),
            endedBy(
              Ok(FirstFetchFailed(7, unreachable)),
              const NoServiceAnswer(),
            ),
            Ok(FirstFetchLanded(_summary)),
          ]);
          await tester.tap(allow);
          await _pumpStep(tester);
          expect(find.text(service.unavailable), findsOneWidget);
          expect(find.text(words.noServers.restartComputer), findsOneWidget);
          expect(allow, findsNothing);

          await tester.tap(tryAgain);
          await _pumpStep(tester);
          final [_, first, second] = run.leaves;
          expect(second, isNot(same(first)));
          expect(second!.origins, first!.origins);
          expect(run.flow.step, AddConfigStep.added);
        },
        variant: windows,
      );

      testWidgets('without a service, once the switch goes off, the next press '
          'is an ordinary one', (tester) async {
        final hold = KillSwitchHold();
        final run = await open(tester, [
          const Err(KillSwitchHolding()),
          endedBy(
            Ok(FirstFetchFailed(7, unreachable)),
            const NoServiceAnswer(),
          ),
          Ok(FirstFetchLanded(_summary)),
        ], hold: hold);
        await tester.tap(allow);
        await _pumpStep(tester);
        hold.killSwitch.setOn(false);
        await _pumpStep(tester);
        expect(find.text(service.unavailable), findsNothing);

        await tester.tap(tryAgain);
        await _pumpStep(tester);
        expect(run.leaves.last, isNull);
      }, variant: windows);

      for (final (link, target, name) in [
        (
          _subscriptionLink,
          Uri.parse(_subscriptionLink).replace(port: 8443),
          '$host:8443',
        ),
        (
          _subscriptionLink,
          Uri.parse('https://cdn.example.com:8443/list'),
          'cdn.example.com:8443',
        ),
      ]) {
        testWidgets('a redirect to $name is told with its port', (
          tester,
        ) async {
          await open(tester, [
            const Err(KillSwitchHolding()),
            endedBy(
              Ok(FirstFetchFailed(7, unreachable)),
              NeedsOrigin(fetchOriginOf(target)),
            ),
          ], link: link);
          await tester.tap(allow);
          await _pumpStep(tester);
          expect(find.text(letThrough.redirect(host: name)), findsOneWidget);
        }, variant: windows);
      }

      testWidgets('closing ends the download', (tester) async {
        final pending = Completer<_Fetched>();
        final answers = [
          Future<_Fetched>.value(const Err(KillSwitchHolding())),
          Future<_Fetched>.value(
            endedBy(Ok(FirstFetchFailed(7, unreachable)), NeedsOrigin(cdn)),
          ),
          pending.future,
        ];
        final run = _Run(
          fetch: (_) => answers.removeAt(0),
          mode: ShellMode.desktopSimple,
          hold: KillSwitchHold(),
        );
        await run.open(tester);
        await _enter(tester, _subscriptionLink);
        await _tapAdd(tester);
        await tester.tap(allow);
        await _pumpStep(tester);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(find.text(_labels.fetching), findsOneWidget);
        expect(run.leaves.last!.isCancelled, isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsNothing);
        expect(run.leaves.last!.isCancelled, isTrue);
      }, variant: windows);

      for (final (what, supported, link) in [
        ('', true, _subscriptionLink),
        (' of a core without passes', false, _subscriptionLink),
        (' in the local network', true, _localLink),
      ]) {
        for (final (name, release) in <(String, void Function(KillSwitchHold))>[
          (
            'the VPN comes up',
            (hold) => hold.phase = ConnectionPhase.connected,
          ),
          ('the switch goes off', (hold) => hold.killSwitch.setOn(false)),
        ]) {
          testWidgets('once $name the next press$what is an ordinary one', (
            tester,
          ) async {
            final hold = KillSwitchHold(supported: supported);
            final run = await open(
              tester,
              [const Err(KillSwitchHolding()), Ok(FirstFetchLanded(_summary))],
              hold: hold,
              link: link,
            );
            expect(find.text(words.noServers.killSwitch), findsOneWidget);

            release(hold);
            await _pumpStep(tester);
            expect(allow, findsNothing);
            expect(find.text(words.noServers.connectOrTurnOff), findsNothing);
            expect(run.fetchedUrls, hasLength(1));

            await tester.tap(tryAgain);
            await _pumpStep(tester);
            expect(run.leaves, [null, null]);
            expect(run.flow.step, AddConfigStep.added);
          }, variant: windows);
        }
      }

      for (final (name, hold, link) in [
        (
          'a core without passes',
          KillSwitchHold(supported: false),
          _subscriptionLink,
        ),
        ('the local network', KillSwitchHold(), _localLink),
      ]) {
        testWidgets(
          '$name leads to the kill switch\'s row, and the link stays',
          (tester) async {
            final run = await open(
              tester,
              [const Err(KillSwitchHolding())],
              hold: hold,
              link: link,
            );
            expect(find.text(words.noServers.killSwitch), findsOneWidget);
            expect(find.text(words.noServers.connectOrTurnOff), findsOneWidget);
            expect(allow, findsNothing);
            expect(tryAgain, findsNothing);

            final container = ProviderScope.containerOf(
              tester.element(find.byType(GlitchDrawer)),
            );
            await tester.tap(
              find.text(_translations.settings.killSwitch.title),
            );
            await tester.pumpAndSettle();
            expect(find.byType(GlitchDrawer), findsNothing);
            expect(
              container.read(shellControllerProvider).destination,
              ShellDestination.settings,
            );
            final kept = container.read(openAddConfigProvider).keptLink!;
            expect((kept as IncomingConfigs).blob, link);
            expect(run.deletedProviders, isEmpty);
          },
          variant: windows,
        );
      }

      testWidgets('a connected VPN that lost its link offers it once an '
          'ordinary download went unanswered, and not after one let through', (
        tester,
      ) async {
        await open(
          tester,
          [
            const Ok(FirstFetchFailed(7, unreachable)),
            const Ok(FirstFetchFailed(7, unreachable)),
          ],
          hold: KillSwitchHold(
            phase: ConnectionPhase.connected,
            linkLost: true,
          ),
        );
        expect(find.text(words.noServers.killSwitch), findsOneWidget);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(find.text(words.noServers.unreachable), findsOneWidget);
        expect(tryAgain, findsOneWidget);
      }, variant: windows);

      testWidgets('Stop over the loader ends the download', (tester) async {
        final answers = [
          Future<_Fetched>.value(const Err(KillSwitchHolding())),
          Completer<_Fetched>().future,
        ];
        final run = _Run(
          fetch: (_) => answers.removeAt(0),
          mode: ShellMode.desktopSimple,
          hold: KillSwitchHold(),
        );
        await run.open(tester);
        await _enter(tester, _subscriptionLink);
        await _tapAdd(tester);
        await tester.tap(allow);
        await _pumpStep(tester);
        expect(find.text(_labels.fetching), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await _pumpStep(tester);
        await tester.tap(find.text(_labels.exit.verb));
        await _pumpStep(tester);
        expect(run.leaves.last!.isCancelled, isTrue);
        expect(run.deletedProviders, [7]);
        await tester.pumpAndSettle();
        expect(find.byType(GlitchDrawer), findsNothing);
      }, variant: windows);
    });

    testWidgets('the date the traffic comes back stays on a short sheet, where '
        'the technical reason goes', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final resetsAt = DateTime.now().add(const Duration(days: 40));
      final spent = NoServers(NoServersReason.trafficUsed, refillAt: resetsAt);
      final run = _Run(
        fetch: (_) async => none(spent),
        store: NoServersStore(
          subscriptionWithProvider(
            providerId: 7,
            subscriptionHost: 'spellbox.io',
            trafficTotal: 100,
            trafficDown: 100,
            refillAt: resetsAt,
            noServers: spent,
          ),
        ),
      );
      await run.open(tester, size: const Size(360, 640));
      await _enter(tester, _subscriptionLink);
      await tester.ensureVisible(find.text(_labels.submit));
      await _tapAdd(tester);
      final resets = words.noServers.resets(
        date: formatDayAndMonth(resetsAt.toLocal()),
      );
      expect(find.text(resets), findsOneWidget);

      const unreachable = NoServers(NoServersReason.unreachable);
      run.store.row = subscriptionWithProvider(
        providerId: 7,
        subscriptionHost: 'spellbox.io',
        noServers: unreachable,
      );
      await _pumpStep(tester);
      await _pumpStep(tester);
      expect(find.text(words.noServers.unreachable), findsOneWidget);
      expect(find.text('spellbox.io'), findsNothing);
    });

    testWidgets('a refill that comes while the step is open is not still to '
        'come', (tester) async {
      var now = DateTime(2026, 8, 12, 13, 5);
      final refillAt = DateTime(2026, 8, 12, 14);
      final spent = NoServers(NoServersReason.trafficUsed, refillAt: refillAt);
      final run = _Run(
        fetch: (_) async => none(spent),
        clock: () => now,
        store: NoServersStore(
          subscriptionWithProvider(
            providerId: 7,
            trafficTotal: 100,
            trafficDown: 100,
            refillAt: refillAt,
            noServers: spent,
          ),
        ),
      );
      await run.open(tester);
      await _enter(tester, _subscriptionLink);
      await _tapAdd(tester);
      final resets = words.noServers.resets(date: formatDayAndMonth(refillAt));
      expect(find.text(resets), findsOneWidget);

      now = DateTime(2026, 8, 12, 14, 1);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text(words.noServers.trafficUsed), findsOneWidget);
      expect(find.text(resets), findsNothing);
    });

    testWidgets('the words of the drawer stand under the field', (
      tester,
    ) async {
      final run = _Run(
        fetch: (_) async => none(down),
        mode: ShellMode.desktopSimple,
      );
      await run.open(tester);
      await _enter(tester, _subscriptionLink);
      await _tapAdd(tester);

      final paste = tester.getRect(
        find.widgetWithText(GlitchButton, _translations.accessibility.paste),
      );
      final title = tester.getRect(
        find.text(_labels.failure.serverUnavailable(status: 503)),
      );
      final metrics = tester.element(find.byType(GlitchDrawer)).tokens.metrics;
      expect(title.top - paste.bottom, metrics.spacingLg);
    });
  });

  testWidgets('a group that could not be created closes with the reason', (
    tester,
  ) async {
    final run = _Run(fetch: (_) async => const Err(SubscriptionUrlInvalid()));
    await run.open(tester);

    await _enter(tester, _subscriptionLink);
    await _tapAdd(tester);

    expect(find.byType(GlitchSheet), findsNothing);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.error,
    );
  });

  testWidgets('the formats row opens a card of chips and the docs link', (
    tester,
  ) async {
    final run = _Run();
    await run.open(tester);

    expect(find.text(_labels.formats.toggle), findsOneWidget);
    expect(find.text('vless://'), findsNothing);

    await tester.tap(find.text(_labels.formats.toggle));
    await tester.pumpAndSettle();

    expect(find.text('vless://'), findsOneWidget);
    expect(find.text('glitch://'), findsOneWidget);
    expect(
      find.text(_labels.formats.docs(host: 'glitch-vpn.github.io/docs')),
      findsOneWidget,
    );
  });

  testWidgets('the formats row looks the same after a fold opens', (
    tester,
  ) async {
    final run = _Run();
    await run.open(tester);
    await _enter(
      tester,
      '{\n  "outbounds": [\n    {\n      "port": 443\n    }\n  ]\n}',
    );

    TextStyle? toggleStyle() =>
        tester.widget<Text>(find.text(_labels.formats.toggle)).style;
    double opacityAbove(Finder finder) => tester
        .widgetList<Opacity>(
          find.ancestor(of: finder, matching: find.byType(Opacity)),
        )
        .fold(1.0, (product, widget) => product * widget.opacity);
    final before = toggleStyle()?.color;
    expect(opacityAbove(find.text(_labels.formats.toggle)), 1);

    await tester.tap(find.byIcon(GlitchIcons.keyboardArrowDown).at(1));
    await tester.pumpAndSettle();
    expect(find.byIcon(GlitchIcons.arrowForwardIos), findsOneWidget);
    expect(toggleStyle()?.color, before);
    expect(opacityAbove(find.text(_labels.formats.toggle)), 1);

    await tester.tap(find.byIcon(GlitchIcons.arrowForwardIos));
    await tester.pumpAndSettle();
    expect(find.byIcon(GlitchIcons.arrowForwardIos), findsNothing);
    expect(toggleStyle()?.color, before);
    expect(opacityAbove(find.text(_labels.formats.toggle)), 1);

    await tester.tap(find.text(_labels.formats.toggle));
    await tester.pumpAndSettle();
    final docs = find.text(
      _labels.formats.docs(host: 'glitch-vpn.github.io/docs'),
    );
    expect(opacityAbove(docs), 1);
  });

  group('closing', () {
    testWidgets('an empty stepper closes at once', (tester) async {
      final run = _Run();
      await run.open(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
      expect(find.text(_labels.exit.title), findsNothing);
    });

    testWidgets('over a recognised link, Cancel keeps it', (tester) async {
      final run = _Run();
      await run.open(tester);
      await _enter(tester, _subscriptionLink);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_labels.exit.title), findsOneWidget);
      expect(find.text(_labels.exit.body), findsOneWidget);

      await tester.tap(find.text(_translations.common.cancel));
      await tester.pumpAndSettle();

      expect(find.text(_labels.exit.title), findsNothing);
      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(find.text(_subscriptionLink), findsOneWidget);
      expect(run.fetchedUrls, isEmpty);
    });

    testWidgets('the scanner asks before a scrim tap drops a recognised link', (
      tester,
    ) async {
      final run = _Run();
      await run.open(tester);
      await _enter(tester, _subscriptionLink);
      await tester.tap(find.byIcon(GlitchIcons.qrScan).hitTestable());
      await _pumpStep(tester);
      expect(run.flow.step, AddConfigStep.scanner);

      await tester.tapAt(const Offset(10, 10));
      await _pumpStep(tester);
      expect(find.text(_labels.exit.title), findsOneWidget);
      await tester.tap(find.text(_translations.common.cancel));
      await _pumpStep(tester);
      expect(run.flow.step, AddConfigStep.scanner);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_subscriptionLink), findsOneWidget);
    });

    testWidgets('over a recognised link, Stop discards it', (tester) async {
      final run = _Run();
      await run.open(tester);
      await _enter(tester, _insecureLink);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(GlitchButton),
          matching: find.text(_translations.addConfig.exit.verb),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
      expect(run.fetchedUrls, isEmpty);
    });

    testWidgets('over a raw config it closes at once', (tester) async {
      final run = _Run();
      await run.open(tester);
      await _enter(tester, _serverLink);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_labels.exit.title), findsNothing);
      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('on the summary it closes at once', (tester) async {
      final run = _Run();
      await run.open(tester);
      await _enter(tester, _subscriptionLink);
      await _tapAdd(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_labels.exit.title), findsNothing);
      expect(find.byType(GlitchSheet), findsNothing);
    });
  });

  testWidgets('the desktop shows the stepper in a drawer', (tester) async {
    final run = _Run(mode: ShellMode.desktopSimple);
    await run.open(tester);

    expect(find.byType(GlitchDrawer), findsOneWidget);
    expect(find.byType(GlitchSheet), findsNothing);

    await _enter(tester, _subscriptionLink);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_labels.exit.title), findsOneWidget);
  });
}
