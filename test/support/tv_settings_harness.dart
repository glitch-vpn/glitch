// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/app/route_observer.dart';
import 'package:glitch/app/tv_settings_notifications.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/shell_mode_provider.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/features/diagnostics/presentation/tv/tv_diagnostics_screen.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/tv/tv_settings_screen.dart';
import 'package:glitch/features/settings/presentation/tv/tv_settings_sections.dart';
import 'package:glitch/data/updates/app_update.dart' show AppUpdateView;
import 'package:glitch/i18n/translations.g.dart' show AppLocale;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'diagnostics_run.dart';
import 'fake_diagnostics_run.dart';
import 'fake_vpn_service.dart';
import 'held_routing.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'licence_registry.dart';
import 'tv_harness.dart';

/// The projection Routing draws: the default group with a few rules, one
/// provider's group, Automatic DNS.
final tvRoutingProjection = tvRoutingProjectionWith();

/// The same, with [customDnsServers] kept on the default group and
/// [providerDnsServers] on the provider's.
StandardProjection tvRoutingProjectionWith({
  String? customDnsServers,
  String? providerDnsServers,
  CatchAll mode = CatchAll.proxyAll,
}) => StandardProjection.read(
  mode: mode,
  appKind: RuleKind.app,
  groups: [
    ruleGroupWithRules(
      dnsServers: customDnsServers,
      rules: [
        routingRule(1, RuleKind.domain, 'sberbank.ru', RuleOutcome.direct),
        routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct),
        routingRule(3, RuleKind.app, 'org.example.mail', RuleOutcome.direct),
        routingRule(4, RuleKind.app, 'org.example.maps', RuleOutcome.proxy),
      ],
    ),
    ruleGroupWithRules(
      id: 2,
      provider: true,
      providerId: 2,
      name: 'Example VPN',
      position: 1,
      dnsServers: providerDnsServers,
    ),
  ],
);

/// The core's report as K20 draws it.
const tvVersions = CoreVersions(
  core: 'v0.2.18',
  xrayCore: 'v1.260327.1-0.20261021115930-1b1647cd9ddf',
  mihomo: 'v1.19.34-0.20261105120044-7e1c4f9a2b3d',
);

class _OnSettings extends ShellController {
  @override
  ShellState build() =>
      const ShellState(destination: ShellDestination.settings);
}

/// The television's Settings at 960x540: the shell on Settings with the sections
/// in its lead and the page's rows in main. Every provider and subscription of
/// the television's Home is there, so Announcements has its rows.
///
/// [chosen] is told each destination the navigation is asked for. With
/// [sessionUp] the tunnel is connected, and [asks] counts the reconnects the app then asks
/// for by itself.
Future<void> pumpTvSettings(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  StandardDns standardDns = StandardDns.automatic,
  String? tlsFingerprint,
  String? customDnsServers,
  ValueChanged<ShellDestination>? chosen,
  bool sessionUp = false,
  CatchAll mode = CatchAll.proxyAll,
  Stream<StandardProjection> Function()? routingProjection,
  ReconnectsAsked? asks,
  bool diagnosticsOpen = false,
  bool? reduceMotionChoice,
  bool startWithSystem = false,
  bool connectOnLaunch = false,
  bool shareHwid = true,
  Stream<AppPreferences>? preferencesStream,
  AppLocale locale = AppLocale.en,
  AppUpdateView appUpdate = const AppUpdateView(),
  List<Override> extraOverrides = const [],
  Override? geoFileWaits,
  AppDatabase? db,
  List<NoticeItem> notices = const [],
  Stream<List<NoticeItem>>? noticesStream,
}) async {
  final licences = await licenceCatalogueOverrides(tester, windows: false);
  final preferencesInForce = preferences(
    themeMode: variant.mode,
    lightPalette: variant.palette,
    standardDns: standardDns,
    tlsFingerprint: tlsFingerprint,
    reduceMotion: reduceMotionChoice,
    startWithSystem: startWithSystem,
    connectOnLaunch: connectOnLaunch,
    shareHwid: shareHwid,
  );

  await pumpHome(
    tester,
    root: Consumer(
      builder: (context, ref, _) {
        final unread = ref.watch(hasUnreadNoticeProvider);
        return HeldRoutingListener(
          routeObserver: ref.watch(appRouteObserverProvider),
          child: tvShell(
            selected: ShellDestination.settings,
            onSelected: chosen,
            unreadNotifications: unread,
            lead: TvSettingsSections(unreadNotifications: unread),
            body: Builder(
              builder:
                  (context) => TvSettingsScreen(
                    notificationCentre: tvSettingsNotifications(),
                    onCollectDiagnostics:
                        diagnosticsOpen
                            ? () => pushTvDiagnostics(context)
                            : () {},
                  ),
            ),
          ),
        );
      },
    ),
    mode: ShellMode.television,
    variant: variant,
    locale: locale,
    appUpdate: appUpdate,
    // The look follows the stored choice the preferences carry.
    reduceMotion: null,
    overrides: [
      // The Connect button's default is the television's own.
      shellModeProvider.overrideWithValue(ShellMode.television),
      shellControllerProvider.overrideWith(_OnSettings.new),
      ...homeOverrides(
        db: db ?? inMemoryStore(),
        vpn:
            FakeVpnService()
              ..emit(sessionUp ? VpnStatus.connected : VpnStatus.disconnected),
        groups: homeGroups(),
        subscriptions: homeSubscriptions(),
        preferences: preferencesInForce,
        preferencesStream: preferencesStream,
        notices: notices,
        noticesStream: noticesStream,
        geoFileWaits: geoFileWaits,
      ),
      standardRoutingProvider.overrideWith(
        (ref) =>
            routingProjection?.call() ??
            Stream.value(
              tvRoutingProjectionWith(
                customDnsServers: customDnsServers,
                mode: mode,
              ),
            ),
      ),
      ...?asks?.overrides,
      coreVersionsProvider.overrideWith((ref) async => tvVersions),
      ...licences,
      ...extraOverrides,
    ],
  );
}

/// Opens the switches from the Notifications section in the lead.
Future<void> openTvNoticeSettings(WidgetTester tester) async {
  final labels = AppLocale.en.translations.notificationCentre;
  await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
  await downTo(tester, labels.settings);
  await pressKeys(tester, [LogicalKeyboardKey.select]);
}

/// The television's Settings with Collect diagnostics opened from About: the
/// first step over the television's providers with the default check
/// addresses. A run started from it is [fakeRun]'s, never a live one;
/// [onStarted] hears it.
Future<void> pumpTvDiagnostics(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  DiagnosticsProgress Function(List<SavedServer> servers)? fakeRun,
  void Function(FakeDiagnosticsRun run)? onStarted,
  List<Override> extraOverrides = const [],
}) async {
  await pumpTvSettings(
    tester,
    variant: variant,
    diagnosticsOpen: true,
    extraOverrides: [
      clockProvider.overrideWithValue(() => tvMoment),
      fakeDiagnosticsStarter(
        initial:
            fakeRun ??
            (servers) => sampleRun(count: servers.length, checked: 0),
        onStarted: onStarted,
      ),
      ...extraOverrides,
    ],
  );
  await pressKeys(tester, [
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowRight,
  ]);
  await downTo(tester, 'Collect diagnostics');
  await pressKeys(tester, [LogicalKeyboardKey.select]);
}
