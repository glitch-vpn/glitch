// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch_vpn/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/app_choice_row.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_rows.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show GlitchVpnCore;
import 'package:mocktail/mocktail.dart';

import 'advanced_routing_host.dart';
import 'home_harness.dart' show inMemoryStore;
import 'routing_fixtures.dart';
import 'tv_harness.dart';
import 'tv_settings_harness.dart';

class _UnusedCore extends Mock implements GlitchVpnCore {}

/// The launchable apps of a TV and the system packages Hide system apps
/// leaves out, in the order the device lists them. Nothing here reaches a
/// device.
class FakeInstalledApps extends InstalledAppsSource {
  FakeInstalledApps()
    : super(core: _UnusedCore(), platform: RoutingPlatform.android);

  static PickableApp app(String label, String package) => PickableApp(
    value: package,
    label: label,
    subtitle: package,
    iconKey: package,
  );

  static final launchable = [
    app('Kodi', 'org.xbmc.kodi'),
    app('Plex', 'com.plexapp.android'),
    app('Spotify', 'com.spotify.tv.android'),
    app('TV Bro', 'com.phlox.tvwebbrowser'),
    app('Twitch', 'tv.twitch.android.app'),
    app('VLC', 'org.videolan.vlc'),
    app('YouTube', 'com.google.android.youtube.tv'),
  ];

  static final system = [
    app('Chromecast built-in', 'com.google.android.apps.mediashell'),
    app('Google Play services', 'com.google.android.gms'),
  ];

  @override
  Future<Result<List<PickableApp>, InstalledAppsFailure>> list({
    String? query,
    bool hideSystemApps = true,
  }) async => Ok([...system.where((_) => !hideSystemApps), ...launchable]);

  @override
  Future<Map<String, Uint8List>> icons(List<String> keys) async => const {};
}

/// The default group: Kodi, Plex and VLC bypass the VPN and Twitch goes
/// through it.
RoutingState tvSplitTunnelingState() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.app, 'org.xbmc.kodi', RuleOutcome.direct),
        ruleView(2, RuleKind.app, 'com.plexapp.android', RuleOutcome.direct),
        ruleView(3, RuleKind.app, 'tv.twitch.android.app', RuleOutcome.proxy),
        ruleView(4, RuleKind.app, 'org.videolan.vlc', RuleOutcome.direct),
      ],
    ),
  ],
);

/// Opens split tunnelling from Routing's row, and answers the repository that
/// records what a tick wrote.
Future<RecordingRuleRepository> openTvSplitTunneling(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  CatchAll mode = CatchAll.proxyAll,
  bool sessionUp = false,
  Future<Result<void, ConnectFailure>> Function()? reconnect,
}) async {
  final repository = RecordingRuleRepository(inMemoryStore());
  await pumpTvSettings(
    tester,
    variant: variant,
    mode: mode,
    sessionUp: sessionUp,
    reconnect: reconnect,
    extraOverrides: [
      ruleRepositoryProvider.overrideWithValue(repository),
      routingControllerProvider.overrideWith(
        () => StaticRoutingController(tvSplitTunnelingState()),
      ),
      installedAppsSourceProvider.overrideWithValue(FakeInstalledApps()),
    ],
  );
  await pressKeys(tester, [
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowRight,
  ]);
  await downTo(
    tester,
    AppLocale.en.translations.settings.routing.splitTunneling,
  );
  await pressKeys(tester, [LogicalKeyboardKey.select]);
  await settleTv(tester);
  return repository;
}

/// The apps the screen lists, in order.
List<String> listedApps(WidgetTester tester) => [
  for (final row in tester.widgetList<AppChoiceRow>(find.byType(AppChoiceRow)))
    row.app.label,
];

/// The apps whose checkbox is ticked.
List<String> tickedApps(WidgetTester tester) => [
  for (final row in tester.widgetList<AppChoiceRow>(find.byType(AppChoiceRow)))
    if (row.checked == true) row.app.label,
];

/// The label of the rule type in force.
String? ruleTypeInForce(WidgetTester tester) {
  final picked = [
    for (final row in tester.widgetList<StandardChoiceRow>(
      find.byType(StandardChoiceRow),
    ))
      if (row.selected) row.label,
  ];
  return picked.singleOrNull;
}
