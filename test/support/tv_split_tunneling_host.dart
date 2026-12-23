// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart' show RoutingRule;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart' show RemovedRule;
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/vpn_service.dart' show ConnectFailure;
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart'
    show StandardProjection;
import 'package:glitch/features/settings/presentation/app_choice_row.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show GlitchVpnCore;
import 'package:mocktail/mocktail.dart';

import 'advanced_routing_host.dart';
import 'home_harness.dart' show inMemoryStore;
import 'fixtures.dart' show routingRule, ruleGroupWithRules;
import 'tv_harness.dart';
import 'tv_settings_harness.dart';

class _UnusedCore extends Mock implements GlitchVpnCore {}

/// The launchable apps of a TV and the system packages Hide system apps
/// leaves out, in the order the device lists them. Nothing here reaches a
/// device.
class FakeInstalledApps extends InstalledAppsSource {
  FakeInstalledApps({this.listed, List<PickableApp>? launchableApps})
    : launchableApps = launchableApps ?? defaultLaunchable,
      super(core: _UnusedCore(), platform: RoutingPlatform.android);

  /// Holds each listing until it completes, as a slow first read does.
  final Future<void>? listed;

  /// What a device with the system apps hidden lists.
  final List<PickableApp> launchableApps;

  static PickableApp app(String label, String package) => PickableApp(
    value: package,
    label: label,
    subtitle: package,
    iconKey: package,
  );

  static final defaultLaunchable = [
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
  }) async {
    await listed;
    return Ok([...system.where((_) => !hideSystemApps), ...launchableApps]);
  }

  @override
  Future<Map<String, Uint8List>> icons(List<String> keys) async => const {};
}

/// A rule repository whose writes land in a routing state the screen reads
/// back, as the store's stream gives it: a tick that re-sorted the list or lost
/// the row's place would show.
class LiveRuleRepository extends RecordingRuleRepository {
  LiveRuleRepository(super.db);

  final _changes = StreamController<void>.broadcast();
  var _nextId = 10;

  /// Holds each write until it completes.
  Future<void>? landing;

  /// Kodi, Plex and VLC bypass the VPN and Twitch goes through it.
  var rules = [
    routingRule(
      1,
      RuleKind.app,
      'org.xbmc.kodi',
      RuleOutcome.direct,
      groupId: 1,
    ),
    routingRule(
      2,
      RuleKind.app,
      'com.plexapp.android',
      RuleOutcome.direct,
      groupId: 1,
    ),
    routingRule(
      3,
      RuleKind.app,
      'tv.twitch.android.app',
      RuleOutcome.proxy,
      groupId: 1,
    ),
    routingRule(
      4,
      RuleKind.app,
      'org.videolan.vlc',
      RuleOutcome.direct,
      groupId: 1,
    ),
  ];

  RoutingState get routingState => RoutingState(
    groups: [
      routingGroup(
        id: 1,
        position: 0,
        isDefault: true,
        rules: [
          for (final rule in rules)
            ruleView(rule.id, rule.kind, rule.value, rule.outcome),
        ],
      ),
    ],
  );

  StandardProjection standardProjection(CatchAll mode) =>
      StandardProjection.read(
        mode: mode,
        appKind: RuleKind.app,
        groups: [ruleGroupWithRules(rules: rules)],
      );

  Stream<T> watching<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Future<Result<void, RepositoryFailure>> addRule({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    RouteTarget? target,
  }) async {
    await landing;
    await super.addRule(
      groupId: groupId,
      kind: kind,
      value: value,
      outcome: outcome,
      target: target,
    );
    rules = [
      ...rules,
      routingRule(_nextId++, kind, value, outcome, groupId: groupId),
    ];
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<RemovedRule, RepositoryFailure>> deleteRule(int ruleId) async {
    await landing;
    final removed = await super.deleteRule(ruleId);
    rules = [
      for (final rule in rules)
        if (rule.id != ruleId) rule,
    ];
    _changes.add(null);
    return removed;
  }

  @override
  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    RouteTarget? target,
  }) async {
    await landing;
    await super.updateRule(
      ruleId,
      kind: kind,
      value: value,
      outcome: outcome,
      target: target,
    );
    rules = [
      for (final rule in rules)
        if (rule.id == ruleId)
          rule.copyWith(outcome: outcome ?? rule.outcome)
        else
          rule,
    ];
    _changes.add(null);
    return const Ok(null);
  }
}

class _LiveRouting extends RoutingController {
  _LiveRouting(this._repository);

  final LiveRuleRepository _repository;

  @override
  Stream<RoutingState> build() =>
      _repository.watching(() => _repository.routingState);
}

/// Opens split tunnelling from Routing's row, and answers the repository that
/// records what a tick wrote.
Future<LiveRuleRepository> openTvSplitTunneling(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  CatchAll mode = CatchAll.proxyAll,
  bool sessionUp = false,
  Future<Result<void, ConnectFailure>> Function()? reconnect,
  FakeInstalledApps? installedApps,
  List<RoutingRule>? rules,
}) async {
  final repository = LiveRuleRepository(inMemoryStore());
  if (rules != null) repository.rules = rules;
  await pumpTvSettings(
    tester,
    variant: variant,
    mode: mode,
    routingProjection:
        () => repository.watching(() => repository.standardProjection(mode)),
    sessionUp: sessionUp,
    reconnect: reconnect,
    extraOverrides: [
      ruleRepositoryProvider.overrideWithValue(repository),
      routingControllerProvider.overrideWith(() => _LiveRouting(repository)),
      installedAppsSourceProvider.overrideWithValue(
        installedApps ?? FakeInstalledApps(),
      ),
    ],
  );
  await pressKeys(tester, [
    LogicalKeyboardKey.arrowDown,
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
