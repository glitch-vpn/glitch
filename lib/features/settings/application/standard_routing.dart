// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io' show InternetAddress;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/geo/country_rules.dart';
import '../../../data/geo/geo_file_waits.dart' show waitsForGeoFile;
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../data/sources/rule_values.dart';
import 'routing_notifier.dart';

part 'standard_routing.g.dart';

/// What Standard calls the four things a user adds. Each is one or more rules of
/// the default group; no matcher is ever picked by hand.
enum StandardEntryKind { site, app, country, address }

/// The list Standard's mode points at: «Bypass VPN» in All through VPN,
/// «Through VPN» in Selected only.
RuleOutcome listedOutcomeOf(CatchAll mode) => switch (mode) {
  CatchAll.proxyAll => RuleOutcome.direct,
  CatchAll.directAll => RuleOutcome.proxy,
};

/// The geosite tag the «Ads and trackers» preset blocks.
const adsGeositeTag = 'category-ads-all';

/// One row of a Standard list: the rules behind it, and what the geo files say
/// about it.
class StandardEntry {
  const StandardEntry({
    required this.kind,
    required this.value,
    required this.outcome,
    required this.rules,
    this.ipOnly = false,
    this.geoFileMissing = false,
    this.awaitingGeoFile = false,
  });

  final StandardEntryKind kind;

  /// A domain, a package or executable name, an address range, or a country's
  /// lower-case ISO code.
  final String value;
  final RuleOutcome outcome;
  final List<RoutingRule> rules;

  /// A country none of whose rules by name can match, so its addresses alone
  /// do.
  final bool ipOnly;

  /// A country the geo file has no addresses for and whose rules by name do
  /// not run either: the entry is left out of the connection.
  final bool geoFileMissing;

  /// A country one of whose tags no geo file held carries yet.
  final bool awaitingGeoFile;

  String get key => '${kind.name}:$value';

  List<int> get ruleIds => [for (final rule in rules) rule.id];

  List<(RuleKind, String)> get _matchers => [
    for (final rule in rules) (rule.kind, rule.value),
  ];
}

enum StandardPriority { mine, provider }

/// Standard's reading of the rule groups. It shows the default group's entries
/// of the four kinds, the block list's preset and the provider groups, and
/// counts what it leaves to Advanced; it never writes a rule it did not make.
class StandardProjection {
  const StandardProjection({
    required this.mode,
    required this.listed,
    required this.allTrafficDirect,
    required this.blocked,
    required this.adsRuleIds,
    required this.adsAwaitGeoFile,
    required this.adsMissingInGeoFile,
    required this.hiddenRuleCount,
    required this.appCount,
    required this.defaultGroupId,
    required this.providers,
    required this.priority,
    required this.overrides,
    required this.providerSetsDns,
    required this.customDnsServers,
    required this.appKind,
    required this.defaultRules,
    required this.geoipUrl,
    required this.geositeUrl,
  });

  final CatchAll mode;
  final List<StandardEntry> listed;

  /// Selected only with no rule in force, the user's or a provider's, that
  /// sends anything through the VPN.
  final bool allTrafficDirect;
  final List<StandardEntry> blocked;

  /// The ids of the rules making the ads preset; empty when it is off.
  final List<int> adsRuleIds;

  /// The preset is on and no geo file held carries its tag yet.
  final bool adsAwaitGeoFile;

  /// The preset is on and the geo file held has no such category, so nothing is
  /// blocked.
  final bool adsMissingInGeoFile;
  final int hiddenRuleCount;

  /// The apps the default group names, whichever list they are in: what Split
  /// tunneling holds.
  final int appCount;
  final int defaultGroupId;
  final List<RuleGroupWithRules> providers;
  final StandardPriority priority;

  /// The provider an entry overrides, keyed by [overrideKeyOf]. Built with the
  /// projection, so a row reads its entry.
  final Map<String, String> overrides;

  /// What a row asks with: the entry's outcome and its kind and value.
  static String overrideKeyOf(StandardEntry entry) =>
      '${entry.outcome.name}:${entry.key}';

  /// Whether some provider's group carries resolvers, which is what «Provider»
  /// chooses.
  final bool providerSetsDns;

  /// What the default group holds as its resolvers, which «Custom» shows.
  final String? customDnsServers;

  /// The rule kind an App entry is on this platform.
  final RuleKind appKind;

  /// The default group's rules, whether Standard draws them or not.
  final List<RoutingRule> defaultRules;

  /// The default group's own geo addresses, null for the defaults.
  final String? geoipUrl;
  final String? geositeUrl;

  bool get adsBlocked => adsRuleIds.isNotEmpty;
  RuleOutcome get listedOutcome => listedOutcomeOf(mode);

  /// The list an addition of [value] to [outcome] would take a rule out of,
  /// null when it takes none.
  RuleOutcome? movesFrom(
    StandardEntryKind kind,
    String value,
    RuleOutcome outcome,
  ) => _additionOf(defaultRules, kind, value, outcome, appKind).from;

  /// The entries of Standard's four kinds among [rules], whatever their list. A
  /// rule that routes to a server or a chain is none: Standard only counts it.
  static List<StandardEntry> entriesOf(
    List<RoutingRule> rules,
    RuleKind appKind,
  ) => _entries(rules, appKind);

  static StandardProjection read({
    required List<RuleGroupWithRules> groups,
    required CatchAll mode,
    required RuleKind appKind,
  }) {
    final mine = groups.firstWhere((group) => group.group.isDefault);
    final providers = [
      for (final group in groups)
        if (group.group.providerId != null) group,
    ];
    final listedOutcome = listedOutcomeOf(mode);

    final entries = _entries(mine.rules, appKind);
    final adsRuleIds = <int>[];
    var adsAwaitGeoFile = false;
    var adsMissingInGeoFile = false;
    for (final rule in mine.rules) {
      if (rule.kind == RuleKind.geosite &&
          rule.outcome == RuleOutcome.reject &&
          rule.value.trim().toLowerCase() == adsGeositeTag) {
        adsRuleIds.add(rule.id);
        adsAwaitGeoFile = adsAwaitGeoFile || waitsForGeoFile(rule);
        adsMissingInGeoFile =
            adsMissingInGeoFile || rule.geoTagPresent == false;
      }
    }
    // Entries in the list this mode does not draw are not shown either, so
    // their rules count as hidden.
    final shown = <int>{
      for (final entry in entries)
        if (entry.outcome == listedOutcome ||
            entry.outcome == RuleOutcome.reject)
          ...entry.ruleIds,
      ...adsRuleIds,
    };
    final others = [
      for (final group in groups)
        if (group.group.providerId == null && !group.group.isDefault) group,
    ];
    final hidden =
        mine.rules.where((rule) => !shown.contains(rule.id)).length +
        others.fold<int>(0, (sum, group) => sum + group.rules.length) +
        providers.fold<int>(
          0,
          (sum, group) =>
              sum +
              group.rules
                  .where((rule) => rule.outcome == RuleOutcome.route)
                  .length,
        );

    final firstProviderIndex =
        providers.isEmpty ? null : groups.indexOf(providers.first);
    final priority =
        firstProviderIndex != null && groups.indexOf(mine) > firstProviderIndex
            ? StandardPriority.provider
            : StandardPriority.mine;

    final listed = [
      for (final entry in entries)
        if (entry.outcome == listedOutcome) entry,
    ];
    final blocked = [
      for (final entry in entries)
        if (entry.outcome == RuleOutcome.reject) entry,
    ];
    return StandardProjection(
      mode: mode,
      listed: listed,
      allTrafficDirect:
          mode == CatchAll.directAll &&
          !groups.any(
            (group) =>
                group.group.enabled &&
                group.rules.any(
                  (rule) =>
                      rule.outcome == RuleOutcome.proxy ||
                      rule.outcome == RuleOutcome.route,
                ),
          ),
      blocked: blocked,
      overrides: _overridesOf(
        priority: priority,
        entries: [...listed, ...blocked],
        providers: providers,
        appKind: appKind,
      ),
      adsRuleIds: adsRuleIds,
      adsAwaitGeoFile: adsAwaitGeoFile,
      adsMissingInGeoFile: adsMissingInGeoFile,
      hiddenRuleCount: hidden,
      appCount:
          entries.where((entry) => entry.kind == StandardEntryKind.app).length,
      defaultGroupId: mine.group.id,
      providers: providers,
      priority: priority,
      providerSetsDns: providers.any(
        (group) => dnsResolvers(group.group.dnsServers).isNotEmpty,
      ),
      customDnsServers: mine.group.dnsServers,
      appKind: appKind,
      defaultRules: mine.rules,
      geoipUrl: mine.group.geoipUrl,
      geositeUrl: mine.group.geositeUrl,
    );
  }

  static List<StandardEntry> _entries(
    List<RoutingRule> rules,
    RuleKind appKind,
  ) {
    final siteRulesOf = _countrySiteRulesHeld(rules);
    final inCountries = {
      for (final siteRules in siteRulesOf.values)
        for (final rule in siteRules) rule.id,
    };

    final entries = <StandardEntry>[];
    for (final rule in rules) {
      if (rule.outcome == RuleOutcome.route || inCountries.contains(rule.id)) {
        continue;
      }
      final value = rule.value.trim();
      switch (rule.kind) {
        case RuleKind.domain:
          entries.add(
            StandardEntry(
              kind: StandardEntryKind.site,
              value: value,
              outcome: rule.outcome,
              rules: [rule],
            ),
          );
        case RuleKind.app || RuleKind.process when rule.kind == appKind:
          entries.add(
            StandardEntry(
              kind: StandardEntryKind.app,
              value: value,
              outcome: rule.outcome,
              rules: [rule],
            ),
          );
        case RuleKind.ip:
          entries.add(
            StandardEntry(
              kind: StandardEntryKind.address,
              value: value,
              outcome: rule.outcome,
              rules: [rule],
            ),
          );
        case RuleKind.geoip when siteRulesOf.containsKey(rule.id):
          final siteRules = siteRulesOf[rule.id]!;
          entries.add(
            StandardEntry(
              kind: StandardEntryKind.country,
              value: value.toLowerCase(),
              outcome: rule.outcome,
              rules: [rule, ...siteRules],
              geoFileMissing:
                  rule.geoTagPresent == false && _noneCanMatch(siteRules),
              awaitingGeoFile:
                  waitsForGeoFile(rule) || siteRules.any(waitsForGeoFile),
              ipOnly: _noneCanMatch(siteRules),
            ),
          );
        default:
          continue;
      }
    }
    return entries;
  }
}

/// Whether no rule of [siteRules] can match, now or once its file is there.
bool _noneCanMatch(List<RoutingRule> siteRules) =>
    siteRules.every((rule) => rule.geoTagPresent == false);

/// What an addition touches among a group's rules: the list it takes rules out
/// of, the matchers the lists know the value by, and the keys of those the
/// added-to list holds afterwards.
typedef _Addition =
    ({RuleOutcome? from, List<(RuleKind, String)> known, Set<String> wanted});

_Addition _additionOf(
  List<RoutingRule> rules,
  StandardEntryKind kind,
  String value,
  RuleOutcome outcome,
  RuleKind appKind,
) {
  final entries = [
    for (final entry in StandardProjection.entriesOf(rules, appKind))
      if (entry.kind == kind && entry.value == value) entry,
  ];
  final usual = rulesOfEntry(kind, value, appKind);
  final known = [for (final entry in entries) ...entry._matchers, ...usual];
  final knownKeys = {
    for (final (ruleKind, ruleValue) in known) matcherKey(ruleKind, ruleValue),
  };
  final listsHolding = {
    for (final rule in rules)
      if (knownKeys.contains(matcherKey(rule.kind, rule.value))) rule.outcome,
  };
  // One list is named and taken from, the one that would beat the addition
  // where several hold the value.
  final from =
      const [
            RuleOutcome.reject,
            RuleOutcome.direct,
            RuleOutcome.proxy,
            RuleOutcome.route,
          ]
          .where((list) => list != outcome && listsHolding.contains(list))
          .firstOrNull;

  StandardEntry? entryIn(RuleOutcome? list) =>
      entries.where((entry) => entry.outcome == list).firstOrNull;
  final target = entryIn(outcome);
  final source = entryIn(from);
  // What is held whole moves as it is: a file of the user's own can name a
  // country by another category than the one written here.
  final held = target ?? source;
  return (
    from: from,
    known: known,
    wanted: {
      for (final (ruleKind, ruleValue) in [
        ...?target?._matchers,
        ...?source?._matchers,
        if (held == null || held.ipOnly) ...usual,
      ])
        matcherKey(ruleKind, ruleValue),
    },
  );
}

/// The rules by name that make one entry with each country's `geoip:` rule of
/// [rules], by the id of the latter: those of the same outcome that say what
/// [countrySiteRules] does, and the category a file of the user's own can have
/// by the bare code.
Map<int, List<RoutingRule>> _countrySiteRulesHeld(List<RoutingRule> rules) {
  final countries = [
    for (final rule in rules)
      if (rule.kind == RuleKind.geoip &&
          rule.outcome != RuleOutcome.route &&
          countryCodePattern.hasMatch(rule.value.trim().toLowerCase()))
        rule,
  ];
  if (countries.isEmpty) return const {};

  final byMatcher = {
    for (final rule in rules)
      if (rule.kind == RuleKind.geosite || rule.kind == RuleKind.domain)
        (rule.outcome, matcherKey(rule.kind, rule.value)): rule,
  };
  return {
    for (final country in countries)
      country.id: [
        for (final matcher in {
          for (final (kind, value) in [
            ...?countrySiteRules[country.value.trim().toLowerCase()],
            (RuleKind.geosite, country.value),
          ])
            matcherKey(kind, value),
        })
          if (byMatcher[(country.outcome, matcher)] case final rule?) rule,
      ],
  };
}

/// One provider rule that can override an entry, in the order the groups are read.
typedef _ProviderHit = ({int order, String? label, RuleOutcome outcome});

/// Provider labels keyed by [StandardProjection.overrideKeyOf]. A disabled
/// provider is left out. The first opposite outcome, in group order, wins;
/// a match whose provider has no label is no label, and a later provider
/// does not replace it.
Map<String, String> _overridesOf({
  required StandardPriority priority,
  required List<StandardEntry> entries,
  required List<RuleGroupWithRules> providers,
  required RuleKind appKind,
}) {
  if (priority != StandardPriority.mine || entries.isEmpty) return const {};
  final hits = <String, List<_ProviderHit>>{};
  var order = 0;
  for (final provider in providers) {
    if (!provider.group.enabled) continue;
    for (final rule in provider.rules) {
      (hits[matcherKey(rule.kind, rule.value)] ??= []).add((
        order: order,
        label: provider.label,
        outcome: rule.outcome,
      ));
      order++;
    }
  }

  final labels = <String, String>{};
  for (final entry in entries) {
    final label = _firstOverride(entry, hits, appKind);
    if (label != null) labels[StandardProjection.overrideKeyOf(entry)] = label;
  }
  return labels;
}

String? _firstOverride(
  StandardEntry entry,
  Map<String, List<_ProviderHit>> hits,
  RuleKind appKind,
) {
  int? bestOrder;
  String? bestLabel;
  var found = false;
  for (final (kind, value) in rulesOfEntry(entry.kind, entry.value, appKind)) {
    final matched = hits[matcherKey(kind, value)];
    if (matched == null) continue;
    for (final hit in matched) {
      if (bestOrder != null && hit.order >= bestOrder) break;
      if (hit.outcome == entry.outcome) continue;
      bestOrder = hit.order;
      bestLabel = hit.label;
      found = true;
      break;
    }
  }
  return found ? bestLabel : null;
}

/// The rules one addition writes into the default group, one per matcher.
List<(RuleKind, String)> rulesOfEntry(
  StandardEntryKind kind,
  String value,
  RuleKind appKind,
) => switch (kind) {
  StandardEntryKind.site => [(RuleKind.domain, value)],
  StandardEntryKind.app => [(appKind, value)],
  StandardEntryKind.address => [(RuleKind.ip, value)],
  StandardEntryKind.country => [
    (RuleKind.geoip, value.toLowerCase()),
    ...?countrySiteRules[value.toLowerCase()],
  ],
};

/// A domain as the wizard takes it: the host of what was typed or pasted, with
/// no scheme, path or port, and at least one dot.
String? readSite(String text) {
  var host = text.trim().toLowerCase();
  host = host.replaceFirst(RegExp(r'^[a-z][a-z0-9+.-]*://'), '');
  host = host.split(RegExp(r'[/?#]')).first;
  if (host.startsWith('www.')) host = host.substring(4);
  host = host.replaceAll(RegExp(r'^\.+|\.+$'), '');
  final labels = host.split('.');
  final valid =
      labels.length >= 2 &&
      labels.every(
        (label) =>
            label.isNotEmpty &&
            RegExp(
              r'^[a-z0-9\u0080-￿]([a-z0-9\u0080-￿-]*[a-z0-9\u0080-￿])?$',
            ).hasMatch(label),
      );
  return valid && isWellFormedMatcher(RuleKind.domain, host) ? host : null;
}

/// An address or range as the wizard takes it, or null.
String? readAddress(String text) {
  final value = text.trim();
  return isWellFormedMatcher(RuleKind.ip, value) ? value : null;
}

/// One resolver per entry: an address with an optional port, or a URL of a
/// scheme the cores speak.
bool isDnsServerAddress(String entry) {
  final value = entry.trim();
  if (value.isEmpty) return false;
  final url = RegExp(r'^(https|quic|tls|tcp|h3)://[^\s/]+(/\S*)?$');
  if (url.hasMatch(value)) return true;
  final bracketed = RegExp(
    r'^\[([0-9a-fA-F:.]+)\](:\d{1,5})?$',
  ).firstMatch(value);
  if (bracketed != null) {
    return InternetAddress.tryParse(bracketed.group(1)!) != null;
  }
  if (InternetAddress.tryParse(value) != null) return true;
  final withPort = RegExp(r'^([0-9.]+):(\d{1,5})$').firstMatch(value);
  return withPort != null &&
      InternetAddress.tryParse(withPort.group(1)!) != null;
}

/// The entries of a custom resolver field that do not read, or none.
bool dnsServersRead(String text) => [
  for (final line in text.split(RegExp(r'[,\n]')))
    if (line.trim().isNotEmpty) line,
].every(isDnsServerAddress);

/// The resolver field's text, one resolver a line.
String dnsServersText(String? stored) => dnsResolvers(stored).join('\n');

/// The stored form of the field's text.
String? dnsServersStored(String text) =>
    encodeDnsResolvers(text.replaceAll('\n', ','));

/// Standard, read from the groups and the preferences.
@riverpod
Stream<StandardProjection> standardRouting(Ref ref) async* {
  final preferences = await ref.watch(preferencesProvider.future);
  final appKind =
      ref.watch(offerableKindsProvider).contains(RuleKind.app)
          ? RuleKind.app
          : RuleKind.process;
  await for (final groups in ref.watch(ruleRepositoryProvider).watchGroups()) {
    yield StandardProjection.read(
      groups: groups,
      mode: preferences.catchAll,
      appKind: appKind,
    );
  }
}

/// Standard's writes. Each lands in the default group, and an addition whose
/// matcher another list of the group already holds moves that rule rather than
/// doubling it.
@riverpod
StandardRoutingEditor standardRoutingEditor(Ref ref) => StandardRoutingEditor(
  ref.watch(ruleRepositoryProvider),
  appKind:
      ref.watch(offerableKindsProvider).contains(RuleKind.app)
          ? RuleKind.app
          : RuleKind.process,
);

class StandardRoutingEditor {
  StandardRoutingEditor(this._rules, {required this.appKind});

  final RuleRepository _rules;
  final RuleKind appKind;

  Future<Result<void, RepositoryFailure>> add({
    required StandardEntryKind kind,
    required String value,
    required RuleOutcome outcome,
  }) async {
    final groupId = await _rules.defaultGroupId();
    final existing =
        (await _rules.loadGroups())
            .firstWhere((group) => group.group.id == groupId)
            .rules;
    final addition = _additionOf(existing, kind, value, outcome, appKind);
    final visited = <String>{};
    for (final (ruleKind, ruleValue) in addition.known) {
      final key = matcherKey(ruleKind, ruleValue);
      if (!visited.add(key)) continue;
      final sameMatcher = [
        for (final rule in existing)
          if (matcherKey(rule.kind, rule.value) == key) rule,
      ];
      var listed = sameMatcher.any((rule) => rule.outcome == outcome);
      for (final rule in sameMatcher.where(
        (rule) => rule.outcome == addition.from,
      )) {
        final Result<Object?, RepositoryFailure> taken =
            listed
                ? await _rules.deleteRule(rule.id)
                : await _rules.updateRule(rule.id, outcome: outcome);
        if (taken case Err(:final failure)) return Err(failure);
        listed = true;
      }
      if (listed || !addition.wanted.contains(key)) continue;
      final added = await _rules.addRule(
        groupId: groupId,
        kind: ruleKind,
        value: ruleValue,
        outcome: outcome,
      );
      if (added case Err()) return added;
    }
    return const Ok(null);
  }

  /// Takes an entry's rules out and hands them back for [restore].
  Future<Result<List<RemovedRule>, RepositoryFailure>> remove(
    StandardEntry entry,
  ) async {
    final removed = <RemovedRule>[];
    for (final id in entry.ruleIds) {
      switch (await _rules.deleteRule(id)) {
        case Ok(:final value):
          removed.add(value);
        case Err(:final failure):
          return Err(failure);
      }
    }
    return Ok(removed);
  }

  /// Puts the rules [remove] took out back where they were.
  Future<Result<void, RepositoryFailure>> restore(List<RemovedRule> removed) =>
      _rules.restoreRules(removed);

  Future<Result<void, RepositoryFailure>> setAdsBlocked(
    StandardProjection standard, {
    required bool blocked,
  }) async {
    if (blocked) {
      final groupId = await _rules.defaultGroupId();
      return _rules.addRule(
        groupId: groupId,
        kind: RuleKind.geosite,
        value: adsGeositeTag,
        outcome: RuleOutcome.reject,
      );
    }
    for (final id in standard.adsRuleIds) {
      final deleted = await _rules.deleteRule(id);
      if (deleted case Err()) return deleted;
    }
    return const Ok(null);
  }

  Future<Result<void, RepositoryFailure>> setPriority(
    StandardProjection standard,
    StandardPriority priority,
  ) async {
    final groups = await _rules.loadGroups();
    final mine = standard.defaultGroupId;
    final others = [
      for (final group in groups)
        if (group.group.id != mine) group.group.id,
    ];
    return _rules.reorderGroups(switch (priority) {
      StandardPriority.mine => [mine, ...others],
      StandardPriority.provider => [...others, mine],
    });
  }

  Future<Result<void, RepositoryFailure>> setProviderEnabled(
    int groupId, {
    required bool enabled,
  }) => _rules.setGroupEnabled(groupId, enabled);

  Future<Result<void, RepositoryFailure>> setCustomDnsServers(
    int groupId,
    String text,
  ) => _rules.setGroupDnsServers(groupId, dnsServersStored(text));
}
