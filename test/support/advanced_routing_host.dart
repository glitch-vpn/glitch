// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/geo/geo_rule_validation.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/profile_files.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/server_group_choices.dart';
import 'package:glitch/features/settings/presentation/routing_settings_body.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart' hide preferences;
import 'home_harness.dart';
import 'geo_settings_host.dart';
import 'pump_screen.dart';
import 'routing_fixtures.dart';

/// The files the user would save or pick, as a test hands them over.
class FakeProfileFiles implements ProfileFiles {
  FakeProfileFiles({this.picked = const NothingPicked()});

  final PickedTextFile picked;
  final saved = <(String, String)>[];

  @override
  Future<void> save(String name, String text) async => saved.add((name, text));

  @override
  Future<PickedTextFile> pick() async => picked;
}

/// A rule repository that writes nothing and remembers what it was asked, so a
/// test sees the call a tap made without a store whose streams would outlive
/// the tree.
class RecordingRuleRepository extends RuleRepository {
  RecordingRuleRepository(super.db);

  final reordered = <List<int>>[];
  final added = <(int, RuleKind, String, RuleOutcome)>[];
  final addedTargets = <RouteTarget?>[];
  final updated = <(int, RuleOutcome?)>[];
  final edited = <(int, RuleKind?, String?, RuleOutcome?)>[];
  final deleted = <int>[];
  final restored = <List<RemovedRule>>[];
  final deletedGroups = <int>[];

  /// The state whose rules a delete hands back, as the page shows them.
  RoutingState served = sampleRoutingState();

  RemovedRule removedRuleOf(int ruleId) {
    final view = served.groups
        .expand((group) => group.rules)
        .firstWhere(
          (view) => view.rule.id == ruleId,
          orElse:
              () => ruleView(ruleId, RuleKind.domain, '', RuleOutcome.direct),
        );
    final target = view.target;
    return RemovedRule(
      rule: view.rule,
      target:
          target == null
              ? null
              : RuleTarget(
                ruleId: ruleId,
                kind: target.kind,
                serverId: target.serverId,
                providerId: target.providerId,
                name: target.name,
              ),
      hops: [
        for (final (position, hop) in (target?.hops ?? <RouteHop>[]).indexed)
          RuleTargetHop(
            ruleId: ruleId,
            position: position,
            serverId: hop.serverId,
            label: hop.label,
          ),
      ],
    );
  }

  @override
  Future<Result<void, RepositoryFailure>> deleteGroup(int groupId) async {
    deletedGroups.add(groupId);
    return const Ok(null);
  }

  /// Makes every delete fail, as a store that refuses the write does.
  bool failDeletes = false;
  final exported = <int>[];
  final created = <(String, int)>[];
  final copied = <(int, String)>[];
  final scopedToAll = <int>[];
  final dnsServersWritten = <(int, String?)>[];
  final dnsDirectServersWritten = <(int, String?)>[];
  final dnsRecordsWritten = <(int, String?)>[];
  final domainStrategiesWritten = <(int, String?)>[];

  /// Each set is kept as its ids in order, comma separated, since a collection
  /// compares by identity.
  final scopedToServerGroups = <(int, String)>[];
  final toggledServerGroups = <(int, int)>[];
  final replaced = <(int, List<RuleSpec>)>[];

  @override
  Future<Result<void, RepositoryFailure>> reorderGroups(List<int> ids) async {
    reordered.add(ids);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> replaceGroupRules(
    int groupId,
    List<RuleSpec> rules,
  ) async {
    replaced.add((groupId, rules));
    return const Ok(null);
  }

  /// What the next export says of the rules that go to a server, and whether
  /// the group holds anything else.
  int rulesToServers = 0;
  bool exportsNothing = false;

  @override
  Future<Result<ExportedGroup, RepositoryFailure>> exportGroup(
    int groupId,
  ) async {
    exported.add(groupId);
    return Ok((
      document: exportsNothing ? null : '{"export":$groupId}',
      rulesToServers: rulesToServers,
    ));
  }

  /// Where the last group made from a file applies.
  Set<int>? createdScope;

  @override
  Future<Result<int, RepositoryFailure>> createEmptyGroup(
    String name, {
    required String defaultGroupTitle,
  }) async {
    created.add((name, 0));
    return const Ok(9);
  }

  @override
  Future<Result<int, RepositoryFailure>> createGroupFromRoutingLink(
    RoutingLinkImport link,
    String name, {
    required String defaultGroupTitle,
    Set<int>? serverGroupIds,
  }) async {
    created.add((name, link.rules.length));
    createdScope = serverGroupIds;
    return const Ok(9);
  }

  @override
  Future<Result<int, RepositoryFailure>> createGroupCopyingRules({
    required int sourceGroupId,
    required String name,
    required String defaultGroupTitle,
  }) async {
    copied.add((sourceGroupId, name));
    return const Ok(9);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupDnsServers(
    int groupId,
    String? json,
  ) async {
    dnsServersWritten.add((groupId, json));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupDnsDirectServers(
    int groupId,
    String? json,
  ) async {
    dnsDirectServersWritten.add((groupId, json));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupDnsHosts(
    int groupId,
    String? json,
  ) async {
    dnsRecordsWritten.add((groupId, json));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupDomainStrategy(
    int groupId,
    String? strategy,
  ) async {
    domainStrategiesWritten.add((groupId, strategy));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupAppliesToAllServers(
    int groupId,
  ) async {
    scopedToAll.add(groupId);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setGroupAppliesToServerGroups(
    int groupId,
    Set<int> providerIds,
  ) async {
    scopedToServerGroups.add((
      groupId,
      (providerIds.toList()..sort()).join(','),
    ));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> toggleGroupServerGroup(
    int groupId,
    int providerId,
  ) async {
    toggledServerGroups.add((groupId, providerId));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    RouteTarget? target,
  }) async {
    edited.add((ruleId, kind, value, outcome));
    return const Ok(null);
  }

  @override
  Future<Result<RemovedRule, RepositoryFailure>> deleteRule(int ruleId) async {
    deleted.add(ruleId);
    if (failDeletes) return const Err(StoreUnavailable(StoreUnwritable()));
    return Ok(removedRuleOf(ruleId));
  }

  @override
  Future<Result<void, RepositoryFailure>> restoreRules(
    List<RemovedRule> removed,
  ) async {
    restored.add(removed);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> addRule({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    RouteTarget? target,
  }) async {
    added.add((groupId, kind, value, outcome));
    addedTargets.add(target);
    return const Ok(null);
  }
}

RoutingRuleView ruleView(
  int id,
  RuleKind kind,
  String value,
  RuleOutcome outcome, {
  int groupId = 1,
  GeoRuleStatus? geoStatus,
  bool geoFileHeld = true,
  bool isMalformed = false,
  RouteTarget? target,
}) => RoutingRuleView(
  target: target,
  rule: RoutingRule(
    id: id,
    groupId: groupId,
    kind: kind,
    value: value,
    outcome: outcome,
    sortIndex: id,
    geoTagPresent:
        geoFileHeld && (kind == RuleKind.geoip || kind == RuleKind.geosite)
            ? true
            : null,
    fromAppList: false,
  ),
  geoStatus: geoStatus,
  isMalformed: isMalformed,
);

RoutingGroupView routingGroup({
  required int id,
  required int position,
  required List<RoutingRuleView> rules,
  int? providerId,
  String? label,
  String? providerName,
  bool enabled = true,
  bool isDefault = false,
  int droppedEntries = 0,
  Set<int>? serverGroupIds,
  String? dnsServers,
  String? dnsDirectServers,
  String? dnsHosts,
  String? domainStrategy,
}) {
  // A provider's group given no [providerName] is labelled by its provider; one
  // given it is labelled by its profile's name.
  final namedByProfile = providerName != null;
  final isOwn = providerId == null && !isDefault;
  return RoutingGroupView(
    providerName: providerName ?? (providerId == null ? null : label),
    serverGroupIds: serverGroupIds,
    group: RuleGroup(
      providerContentEdited: false,
      droppedEntryCount: droppedEntries,
      dnsServers: dnsServers,
      dnsDirectServers: dnsDirectServers,
      dnsHosts: dnsHosts,
      domainStrategy: domainStrategy,
      scopedToServerGroups: serverGroupIds != null,
      position: position,
      id: id,
      providerId: providerId,
      isDefault: isDefault,
      enabled: enabled,
      name: isOwn || namedByProfile ? label : null,
    ),
    label: label,
    rules: rules,
  );
}

/// The server groups a group of the user's own can be applied to: the user's
/// own servers, then the two providers.
const ownServersId = 41;
List<ServerGroupChoice> sampleServerGroupChoices({
  String ownServersName = manualProviderDefaultName,
}) => [
  ServerGroupChoice(
    manualProvider.copyWith(id: ownServersId, name: ownServersName),
  ),
  ServerGroupChoice(subscriptionProvider(42, 'Example VPN')),
  ServerGroupChoice(subscriptionProvider(43, 'NotAVPN')),
];

/// The default group on every server, one of the user's own on the user's own
/// servers and Example VPN's, a provider's on its own servers with entries left
/// out, and a switched-off provider's. [withDns] gives the default group and
/// Example VPN's the resolvers their DNS rows show; What applies reads them too,
/// so a frame that does not draw them leaves them out.
RoutingState sampleRoutingState({bool withDns = false}) => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      dnsServers:
          withDns ? '["https://cloudflare-dns.com/dns-query","1.1.1.1"]' : null,
      rules: [
        ruleView(1, RuleKind.domain, '.ru', RuleOutcome.direct),
        ruleView(2, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        ruleView(
          3,
          RuleKind.geosite,
          'category-tr',
          RuleOutcome.reject,
          geoStatus: GeoRuleStatus.tagMissing,
        ),
        ruleView(
          4,
          RuleKind.geoip,
          'ru',
          RuleOutcome.proxy,
          geoStatus: GeoRuleStatus.ok,
        ),
        ruleView(5, RuleKind.app, 'org.telegram.messenger', RuleOutcome.proxy),
      ],
    ),
    routingGroup(
      id: 2,
      position: 1,
      label: 'Work',
      serverGroupIds: {ownServersId, 42},
      rules: [
        ruleView(
          6,
          RuleKind.domain,
          'corp.example.com',
          RuleOutcome.proxy,
          groupId: 2,
        ),
      ],
    ),
    routingGroup(
      id: 3,
      position: 2,
      providerId: 42,
      label: 'Example VPN',
      droppedEntries: 3,
      dnsServers: withDns ? '["10.8.0.1"]' : null,
      rules: [
        ruleView(
          7,
          RuleKind.domain,
          'example.com',
          RuleOutcome.proxy,
          groupId: 3,
        ),
        ruleView(
          8,
          RuleKind.geosite,
          'cn',
          RuleOutcome.direct,
          groupId: 3,
          geoStatus: GeoRuleStatus.ok,
        ),
      ],
    ),
    routingGroup(
      id: 4,
      position: 3,
      providerId: 43,
      label: 'NotAVPN',
      enabled: false,
      rules: const [],
    ),
  ],
);

/// The sample groups and one of the user's own whose set of server groups is
/// empty, so it applies nowhere.
RoutingState emptiedRoutingState() => RoutingState(
  groups: [
    ...sampleRoutingState().groups,
    routingGroup(
      id: 5,
      position: 4,
      label: 'Streaming',
      serverGroupIds: const {},
      rules: const [],
    ),
  ],
);

/// The servers the route rules below name, carried by xray so no row is dimmed.
List<ProviderWithServers> routeProviders() => [
  ProviderWithServers(
    provider: subscriptionProvider(42, 'Example VPN'),
    servers: [
      savedServer(
        101,
        'Amsterdam',
        providerId: 42,
      ).copyWith(countryCode: const Value('nl'), lastPingMs: const Value(87)),
      savedServer(
        102,
        'Frankfurt',
        providerId: 42,
      ).copyWith(countryCode: const Value('de'), lastPingMs: const Value(120)),
    ],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(43, 'NotAVPN'),
    servers: [
      savedServer(
        103,
        'Warsaw',
        providerId: 43,
      ).copyWith(countryCode: const Value('pl'), lastPingMs: const Value(210)),
    ],
  ),
];

/// My rules with the three ways a rule can route: to a server, down a chain, and
/// to a server that is gone.
RoutingState routeRoutingState() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.domain, '.ru', RuleOutcome.direct),
        ruleView(
          2,
          RuleKind.domain,
          'netflix.com',
          RuleOutcome.route,
          target: const RouteTarget.server(serverId: 101, name: 'Amsterdam'),
        ),
        ruleView(
          3,
          RuleKind.domain,
          'work.example.com',
          RuleOutcome.route,
          target: const RouteTarget.chain([
            RouteHop(serverId: 101, label: 'Amsterdam'),
            RouteHop(serverId: 102, label: 'Frankfurt'),
          ]),
        ),
        ruleView(
          4,
          RuleKind.domain,
          'old.example.com',
          RuleOutcome.route,
          target: const RouteTarget.server(serverId: null, name: 'Oslo'),
        ),
        ruleView(
          5,
          RuleKind.domain,
          'tv.example.com',
          RuleOutcome.route,
          target: const RouteTarget.group(providerId: 42, name: 'Example VPN'),
        ),
      ],
    ),
  ],
);

/// Two providers with servers, so the picker in What applies has something to
/// choose from.
List<ProviderWithServers> sampleProviders() => [
  ProviderWithServers(
    provider: subscriptionProvider(42, 'Example VPN'),
    servers: [
      savedServer(
        101,
        'Amsterdam',
        countryCode: 'nl',
        providerId: 42,
      ).copyWith(lastPingMs: const Value(87)),
      savedServer(
        102,
        'Frankfurt',
        countryCode: 'de',
        providerId: 42,
      ).copyWith(lastPingMs: const Value(120)),
    ],
  ),
  ProviderWithServers(
    provider: subscriptionProvider(43, 'NotAVPN'),
    servers: [
      savedServer(
        103,
        'Warsaw',
        countryCode: 'pl',
        providerId: 43,
      ).copyWith(lastPingMs: const Value(210)),
    ],
  ),
];

/// The default group's geo files in the states K17 draws: the built-in address
/// as a placeholder with [geoipDownload] running, and an address of the user's
/// own whose last download failed. Work's are read-only, one fetched and one the
/// app carries. The dates and sizes are fixed, so that renewing the carried files
/// moves no golden.
GeoSettingsState _geoState(int groupId, {GeoTransfer? geoipDownload}) =>
    switch (groupId) {
      1 => GeoSettingsState(
        geoip: GeoSourceView(
          url: builtInGeoip.url,
          inherited: true,
          fetchedAt: DateTime.utc(2026, 7, 5, 3, 37),
          bytes: 22765206,
          refusedTooLarge: false,
          download: GeoDownloadState(transfer: geoipDownload),
        ),
        geosite: const GeoSourceView(
          url: 'https://cdn.example.com/geosite.dat',
          fetchedAt: null,
          bytes: null,
          refusedTooLarge: false,
          download: GeoDownloadState(failure: GeoRefreshUnreachable()),
        ),
      ),
      _ => GeoSettingsState(
        geoip: GeoSourceView(
          url: builtInGeoip.url,
          fetchedAt: DateTime(2026, 8, 2, 14, 1),
          bytes: 32 * 1024 * 1024,
          refusedTooLarge: false,
        ),
        geosite: GeoSourceView(
          url: builtInGeosite.url,
          fetchedAt: DateTime.utc(2026, 7, 11, 10, 34, 57),
          bytes: 2250217,
          refusedTooLarge: false,
        ),
      ),
    };

/// Everything the Routing page reads, as plain values: the groups, the
/// preferences, each group's geo cards and the recording repository.
List<Override> advancedRoutingOverrides({
  required RecordingRuleRepository repository,
  RoutingState? state,
  ThemeVariant variant = ThemeVariant.dark,
  FakeVpnService? vpn,
  ServerSelection? selection,
  ProfileFiles? files,
  List<ProviderWithServers>? providers,
  EngineMode engineMode = EngineMode.auto,
  CatchAll catchAll = CatchAll.proxyAll,
  bool fakeIp = true,

  /// A download of the default group's geoip file.
  GeoTransfer? geoipDownload,
}) => [
  profileFilesProvider.overrideWithValue(files ?? FakeProfileFiles()),
  ruleRepositoryProvider.overrideWithValue(repository),
  vpnServiceProvider.overrideWithValue(vpn ?? FakeVpnService()),
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(state ?? sampleRoutingState()),
  ),
  for (final id in [1, 2, 3, 4, 5])
    geoSettingsControllerProvider(
      groupId: id,
      geoipUrl: null,
      geositeUrl: null,
    ).overrideWith(
      () => StaticGeoSettingsController(
        (_, _) => _geoState(id, geoipDownload: geoipDownload),
      ),
    ),
  serverGroupChoicesProvider.overrideWithValue(sampleServerGroupChoices()),
  configGroupsProvider.overrideWith(
    (ref) => Stream.value(providers ?? sampleProviders()),
  ),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      AppPreferences(
        themeMode: variant.mode,
        lightPalette: LightPalette.neutral,
        interfaceScale: 1,
        engineMode: engineMode,
        catchAll: catchAll,
        shareHwid: false,
        hwid: sampleHwid,
        disableIpv6: false,
        disableUdp: false,
        fakeIp: fakeIp,
        standardDns: StandardDns.automatic,
        updateRoute: UpdateRouteChoice.directly,
        backgroundWifiOnly: false,
        desktopAdvanced: true,
        selection: selection,
      ),
    ),
  ),
];

/// The store holding [groups], as everything that plans a session reads them.
Override routingGroupsOverride(List<RuleGroupWithRules> groups) =>
    routingControllerProvider.overrideWith(
      () => StaticRoutingController(
        RoutingState(
          groups: [
            for (final group in groups)
              RoutingGroupView(
                group: group.group,
                label: group.label,
                providerName: group.providerName,
                subscriptionOrigin: group.subscriptionOrigin,
                serverGroupIds: group.serverGroupIds,
                rules: [
                  for (final rule in group.rules) RoutingRuleView(rule: rule),
                ],
              ),
          ],
        ),
      ),
    );

/// The page as the desktop's Routing tab and the phone's Routing screen draw
/// it; the phone's page keeps its 16 side padding.
Widget advancedRoutingPage() => Builder(
  builder:
      (context) => Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.shellMode.isDesktopScope ? 0 : 16,
          ),
          child: RoutingSettingsBody(onOpenMode: () {}),
        ),
      ),
);

RecordingRuleRepository recordingRuleRepository() =>
    RecordingRuleRepository(inMemoryStore());

/// The Routing page in [mode], on [state] (the groups that route to servers
/// unless given), offering [kinds] of rule and [providers], with [overrides]
/// after the page's own. Returns the repository it records into.
Future<RecordingRuleRepository> pumpRouteFixturePage(
  WidgetTester tester,
  ShellMode mode, {
  RoutingState? state,
  List<RuleKind> kinds = const [RuleKind.domain],
  List<ProviderWithServers>? providers,
  List<Override> overrides = const [],
}) async {
  final repository = recordingRuleRepository();
  await pumpScreen(
    tester,
    framed(advancedRoutingPage()),
    mode: mode,
    size: mode == ShellMode.mobile ? const Size(390, 2600) : null,
    overrides: [
      ...advancedRoutingOverrides(
        repository: repository,
        state: state ?? routeRoutingState(),
        providers: providers ?? routeProviders(),
      ),
      offerableKindsProvider.overrideWithValue(kinds),
      ...overrides,
    ],
    // The routing page has indefinite animations, so pump bounded frames.
    settle: false,
    // Riverpod needs tickers to deliver the routing providers' rebuilds.
    tickersEnabled: true,
  );
  await pumpFrames(tester, frames: 12);
  return repository;
}

/// Taps the first widget showing [text] and lets what it opens settle.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await pumpFrames(tester, frames: 12);
}

/// Taps «Add rule» and waits for the form's drawer or sheet to open.
Future<void> openRuleForm(WidgetTester tester) async {
  await tester.tap(
    find.widgetWithText(
      GlitchButton,
      AppLocale.en.translations.settings.routing.addRule,
    ),
  );
  await pumpFrames(tester, frames: 12);
}
