// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/notifications/presentation/notification_centre.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/diagnostics_run.dart';
import '../support/diagnostics_step_host.dart';
import '../support/fake_diagnostics_run.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/overflow_collector.dart';
import '../support/no_servers_store.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/settings_host.dart';
import '../support/standard_routing_host.dart';
import '../support/subscription_details_fixture.dart';

/// Every screen of the simple window holds at its frame's width, in every
/// locale: nothing overflows and no label is cut. A width a screen needs more
/// than the frame gives fails here. The drawers hold too in the window a short
/// screen leaves, at each interface scale. Run with `--dart-define=SIMPLE_WIDTH=<logical
/// pixels>` to find the narrowest width instead: the home, in Russian and
/// Spanish, binds it.
const _candidate = int.fromEnvironment('SIMPLE_WIDTH');

final _window = Size(
  _candidate > 0 ? _candidate.toDouble() : ShellMode.desktopSimple.frame.width,
  ShellMode.desktopSimple.frame.height,
);

typedef _Window = ({Size size, double scale});

/// What Full HD at 150 % leaves of the frame, and less.
const _short = <_Window>[
  (size: Size(744, 620), scale: 1),
  (size: Size(744, 672), scale: 0.75),
  (size: Size(744, 672), scale: 1.25),
  (size: Size(744, 672), scale: 1.5),
];

final _now = DateTime(2026, 8, 10, 12);

const _link = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
const _providerId = 2;

typedef _Scene = Future<void> Function(WidgetTester tester, _Run run);

/// What a scene is run with: the locale, the window, and where problems are
/// recorded.
class _Run {
  _Run(this.locale, this.window);

  final AppLocale locale;
  final _Window window;

  /// Read once the screen is pumped: a locale but the base one loads then.
  Translations get labels => locale.buildSync();

  final collector = OverflowCollector();
  final cut = <String>[];

  /// Notes every label cut at this moment of the walk.
  void checkpoint(String step) {
    for (final label in OverflowCollector.cutLabels()) {
      cut.add('$step: $label');
    }
  }
}

Future<void> _settle(WidgetTester tester) => pumpFrames(tester, frames: 12);

/// The home as the app builds it: a server picked in a subscription, which puts
/// the status bar under the page.
Future<void> _pumpHome(
  WidgetTester tester,
  _Run run, {
  FakeVpnService? vpn,
}) async {
  final service = vpn ?? FakeVpnService();
  final groups = threeProviders();
  await pumpHome(
    tester,
    root: const HomeShell(),
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    overrides: [
      ...homeOverrides(
        vpn: service,
        groups: groups,
        subscriptions: {
          2: meteredSubscription(
            2,
            'Example VPN',
            20,
            refillAt: DateTime(2026, 8, 12, 22, 30),
          ),
          3: meteredSubscription(3, 'SecureNet VPN', 2),
        },
      ),
      statusBarMomentProvider.overrideWithValue(_now),
    ],
    locale: run.locale,
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(HomeShell)),
  );
  await container.read(homeControllerProvider.notifier).selectServer(200);
  await _settle(tester);
}

Future<void> _openHome(WidgetTester tester, _Run run) => _pumpHome(tester, run);

Future<void> _connectedHome(WidgetTester tester, _Run run) async {
  final vpn = FakeVpnService();
  await _pumpHome(tester, run, vpn: vpn);
  vpn.emit(VpnStatus.connected);
  await _settle(tester);
}

Future<void> _homeUnderDrawer(WidgetTester tester, _Run run) async {
  await _pumpHome(tester, run);
  run.checkpoint('home');
  await tester.tap(find.text(run.labels.serverSelection.change));
  await _settle(tester);
  run.checkpoint('drawer open');
  await tester.tap(find.text('Example VPN').last);
  await _settle(tester);
}

Future<void> _settings(WidgetTester tester, _Run run) async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  await pumpScreen(
    tester,
    const SettingsScreen(),
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    locale: run.locale,
    overrides: [
      ...settingsOverrides(db, advanced: false),
      ...standardRoutingOverrides(),
    ],
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
  final strip = tester.widget<GlitchTabStrip<Object?>>(
    find.byWidgetPredicate((widget) => widget is GlitchTabStrip),
  );
  for (final tab in strip.tabs) {
    // A strip too narrow for its labels shows icons alone.
    expect(
      find.text(tab.label),
      findsWidgets,
      reason: 'the strip keeps ${tab.label}',
    );
    await tester.tap(find.text(tab.label).first);
    await pumpFrames(tester);
    run.checkpoint('settings ${tab.label}');
  }
}

/// The drawer holding [builder] over an empty page, as the shell opens it.
Future<void> _inDrawer(
  WidgetTester tester,
  _Run run,
  GlitchPanelBuilder builder, {
  List<Override> overrides = const [],
}) async {
  await pumpPanelHost(
    tester,
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    locale: run.locale,
    overrides: overrides,
  );
  await showPanelOverHost(tester, builder: builder);
  await _settle(tester);
}

Future<void> _serverList(WidgetTester tester, _Run run) async {
  await _pumpHome(tester, run);
  final change = find.text(run.labels.serverSelection.change);
  await tester.ensureVisible(change);
  await _settle(tester);
  await tester.tap(change);
  await _settle(tester);
  run.checkpoint('providers');
  await tester.tap(find.text('SecureNet VPN').last);
  await _settle(tester);
}

Future<void> _details(WidgetTester tester, _Run run) async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  await db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(
          id: const Value(_providerId),
          name: 'SecureNet VPN',
          kind: ProviderKind.subscription,
        ),
      );
  await db
      .into(db.subscriptions)
      .insert(
        SubscriptionsCompanion.insert(
          providerId: const Value(_providerId),
          url: 'https://sub.securenet.io/api/v1/client/subscribe?token=c41d',
        ),
      );
  await _inDrawer(
    tester,
    run,
    (_) => GlitchPanelContent(
      title: run.labels.subscriptionDetails.title,
      focusesField: false,
      onBack: () {},
      body: const SubscriptionDetailsBody(providerId: _providerId),
    ),
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      detailsOverride(securenetDetails(providerId: _providerId)),
    ],
  );
}

Future<void> _addConfig(WidgetTester tester, _Run run) async {
  final fetching = Completer<Result<FirstFetch, RepositoryFailure>>();
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) => fetching.future,
    deleteSubscription: (_) async => const Ok(null),
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
    readLink: (text) async => ImportedSubscription(text.trim()),
  );
  final host = await pumpPanelHost(
    tester,
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    locale: run.locale,
    overrides: [
      detailsOverride(spellboxDetails()),
      ...NoServersStore().overrides,
    ],
  );
  unawaited(showAddConfigPanel(host.context, flow: flow));
  await _settle(tester);
  run.checkpoint('add: link');

  await tester.enterText(find.byType(TextField), _link);
  await _settle(tester);
  run.checkpoint('add: link entered');

  await tester.tap(find.text(run.labels.addConfig.submit));
  await _settle(tester);
  run.checkpoint('add: fetching');

  fetching.complete(
    const Ok(
      FirstFetchFailed(
        1,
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
  await _settle(tester);
  run.checkpoint('add: failed');
}

Future<void> _notificationCentre(WidgetTester tester, _Run run) async {
  final subscription = subscriptionWithProvider(
    providerId: 1,
    providerName: 'Example VPN',
    subscriptionHost: 'example.net',
  );
  final notice = announcementNotice(
    providerName: 'Example VPN',
    text:
        'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. '
        'Status: https://example.net/status.',
    arrivedAt: _now.subtract(const Duration(hours: 2)),
  );
  final host = await pumpPanelHost(
    tester,
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    locale: run.locale,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        subscriptions: {1: subscription},
        notices: [notice],
      ),
      noticeMomentProvider.overrideWithValue(_now),
    ],
  );
  unawaited(showNotificationCentre(host.context, host.ref));
  await _settle(tester);
}

Future<void> _diagnostics(WidgetTester tester, _Run run) async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  final host = await pumpPanelHost(
    tester,
    mode: ShellMode.desktopSimple,
    size: run.window.size,
    scale: run.window.scale,
    locale: run.locale,
    overrides: [
      ...diagnosticsOverrides(
        settings: FakeCheckSettings(defaultCheckAddresses, db),
        groups: threeProviders(),
      ),
      vpnServiceProvider.overrideWithValue(FakeVpnService()),
      coreVersionsProvider.overrideWith((ref) async => const CoreVersions()),
      reportFilesProvider.overrideWithValue(FakeReportFiles()),
      fakeDiagnosticsStarter(
        initial:
            (_) => sampleRun(
              count: 30,
              checked: 12,
              checking: true,
              places: const [
                ('Amsterdam', 'nl'),
                ('Frankfurt', 'de'),
                ('New York', 'us'),
              ],
              checksPerServer: 6,
              failures: {3: DiagnosticFailureKind.timedOut},
            ),
      ),
    ],
  );
  unawaited(showDiagnosticsPanel(host.context));
  await _settle(tester);
  run.checkpoint('diagnostics: provider');
  await tester.tap(
    find.widgetWithText(GlitchButton, run.labels.diagnostics.run),
  );
  await _settle(tester);
  run.checkpoint('diagnostics: run');
  await tester.tap(
    find.widgetWithText(GlitchButton, run.labels.diagnostics.stop),
  );
  await _settle(tester);
  await _settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  final drawers = <String, _Scene>{
    'server list': _serverList,
    'subscription details': _details,
    'add config steps': _addConfig,
    'notification centre': _notificationCentre,
    'diagnostics steps': _diagnostics,
  };
  final scenes = <String, _Scene>{
    'home': _openHome,
    'connected home': _connectedHome,
    'home under the servers drawer': _homeUnderDrawer,
    'settings': _settings,
    ...drawers,
  };

  for (final locale in AppLocale.values) {
    for (final scene in scenes.entries) {
      testWidgets('${scene.key} holds at ${_window.width} in ${locale.name}', (
        tester,
      ) async {
        final run = _Run(locale, (size: _window, scale: 1));
        await run.collector.collecting(() async {
          await scene.value(tester, run);
          run.checkpoint(scene.key);
        });

        expect(run.collector.overflows, isEmpty);
        expect(run.cut, isEmpty, reason: 'a label is never cut');
      });
    }
  }

  for (final window in _short) {
    for (final locale in [AppLocale.en, AppLocale.ru]) {
      for (final scene in drawers.entries) {
        testWidgets('${scene.key} holds at ${window.size.width} by '
            '${window.size.height}, scale ${window.scale}, in ${locale.name}', (
          tester,
        ) async {
          // An action out of the window's reach fails the tap on it.
          WidgetController.hitTestWarningShouldBeFatal = true;
          addTearDown(
            () => WidgetController.hitTestWarningShouldBeFatal = false,
          );
          final run = _Run(locale, window);
          await run.collector.collecting(() => scene.value(tester, run));

          expect(run.collector.overflows, isEmpty);
        });
      }
    }
  }
}
