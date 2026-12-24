// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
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
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/copy_button.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/panel_host.dart';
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
  providerId: 1,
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
    this.deletion = const Ok(null),
    this.outcome = const AddConfigOutcome(
      added: 1,
      duplicates: 0,
      rejected: [],
      unstored: [],
    ),
  }) : fetch = fetch ?? ((url) async => Ok(FirstFetchLanded(_summary)));

  final Future<_Fetched> Function(String url) fetch;
  final ShellMode mode;
  final Result<void, RepositoryFailure> deletion;
  final AddConfigOutcome outcome;
  final deletedProviders = <int>[];
  bool Function()? cancelledProbe;
  final fetchedUrls = <String>[];
  final storedBlobs = <String>[];
  late final AddConfigFlow flow = AddConfigFlow(
    addSubscription: (url, {onCreated, cancelled}) {
      fetchedUrls.add(url);
      cancelledProbe = cancelled;
      onCreated?.call(7);
      return fetch(url);
    },
    addConfigs: (blob, {wireguardConfigName}) async {
      storedBlobs.add(blob);
      return outcome;
    },
    deleteSubscription: (providerId) async {
      deletedProviders.add(providerId);
      return deletion;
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
  }) async {
    await pumpPanelHost(
      tester,
      mode: mode,
      size: size,
      locale: locale,
      scale: interfaceScale,
      overrides: [detailsOverride(spellboxDetails())],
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

  testWidgets('a summary leaves out a fact the provider did not report', (
    tester,
  ) async {
    final run = _Run(
      fetch:
          (_) async => const Ok(
            FirstFetchLanded(
              AddedSubscription(
                providerId: 1,
                name: 'Spellbox VPN',
                serverCount: 3,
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
    expect(
      find.text(_translations.addConfig.unsupportedFormat),
      findsOneWidget,
    );
    expect(_addEnabled(tester), isFalse);

    await _enter(tester, '');
    expect(_field(tester).tone, GlitchFieldTone.none);
  });

  testWidgets('a crypt link says it is not supported', (tester) async {
    final run = _Run();
    await run.open(tester);

    await _enter(tester, 'crypt2://abc');

    expect(find.text(_labels.cryptUnsupported), findsOneWidget);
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
        'after it failed', (tester) async {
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
      expect(run.flow.step, AddConfigStep.fetchFailed);
      expect(qrButton(tester).onPressed, isNull);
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

  group('a first fetch that did not land', () {
    const failure = FirstFetchFailed(
      7,
      NoServers(
        NoServersReason.providerDown,
        failure: FetchFailure(FetchFailureKind.serverUnavailable, status: 503),
      ),
    );

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      group('in ${mode.name}', () {
        Future<_Run> failed(
          WidgetTester tester, {
          Result<void, RepositoryFailure> deletion = const Ok(null),
        }) async {
          final run = _Run(
            fetch: (_) async => const Ok(failure),
            mode: mode,
            deletion: deletion,
          );
          await run.open(tester);
          await _enter(tester, _subscriptionLink);
          await _tapAdd(tester);
          return run;
        }

        testWidgets('stays on step 3.1 with the reason and both actions', (
          tester,
        ) async {
          final run = await failed(tester);

          expect(run.flow.step, AddConfigStep.fetchFailed);
          expect(find.text(_labels.failure.title), findsOneWidget);
          expect(
            find.text(_labels.failure.serverUnavailable(status: 503)),
            findsOneWidget,
          );
          expect(find.text(_labels.failure.retriedHourly), findsOneWidget);
          expect(find.text(_translations.home.delete), findsOneWidget);
          expect(find.text(_labels.failure.keep), findsOneWidget);
          expect(_field(tester).enabled, isFalse);
        });

        testWidgets('Keep closes with the subscription kept', (tester) async {
          final run = await failed(tester);

          await tester.tap(find.text(_labels.failure.keep));
          await tester.pumpAndSettle();

          expect(find.byType(GlitchSheet), findsNothing);
          expect(find.byType(GlitchDrawer), findsNothing);
          expect(run.deletedProviders, isEmpty);
        });

        testWidgets('Delete removes the subscription and closes', (
          tester,
        ) async {
          final run = await failed(tester);

          await tester.tap(find.text(_translations.home.delete));
          await tester.pumpAndSettle();

          expect(run.deletedProviders, [7]);
          expect(find.byType(GlitchSheet), findsNothing);
          expect(find.byType(GlitchDrawer), findsNothing);
        });

        testWidgets('a refused Delete stays on the step with its reason', (
          tester,
        ) async {
          final run = await failed(
            tester,
            deletion: const Err(ProviderMissing(7)),
          );

          await tester.tap(find.text(_translations.home.delete));
          await _pumpStep(tester);

          expect(run.flow.step, AddConfigStep.fetchFailed);
          expect(
            tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
            GlitchToastType.error,
          );
        });

        testWidgets('closing any other way asks, and Cancel returns', (
          tester,
        ) async {
          final run = await failed(tester);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();

          expect(find.text(_labels.exitFailed.title), findsOneWidget);
          expect(find.text(_labels.exitFailed.body), findsOneWidget);

          await tester.tap(find.text(_translations.common.cancel));
          await tester.pumpAndSettle();

          expect(find.text(_labels.exitFailed.title), findsNothing);
          expect(find.text(_labels.failure.title), findsOneWidget);
          expect(run.deletedProviders, isEmpty);
        });

        testWidgets('closing any other way, Delete removes it and closes', (
          tester,
        ) async {
          final run = await failed(tester);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          // The dialog's Delete is drawn over the step's own.
          await tester.tap(find.text(_translations.home.delete).last);
          await tester.pumpAndSettle();

          expect(run.deletedProviders, [7]);
          expect(find.byType(GlitchSheet), findsNothing);
          expect(find.byType(GlitchDrawer), findsNothing);
        });
      });
    }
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
