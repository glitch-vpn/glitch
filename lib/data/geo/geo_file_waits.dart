// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/rule_repository.dart';
import '../repositories/store_failure.dart';
import 'geo_downloads.dart';
import 'geo_file_tags.dart' show isGeoCodeTag;
import 'geo_refresh_failure.dart';
import 'geo_rule_validation.dart' show geoRuleTag;
import 'geo_wanted_tags.dart';

/// Where the geo file a rule waits for stands.
sealed class GeoFileWait {
  const GeoFileWait();

  /// What rules waiting for several files say together: one that comes speaks
  /// for all with the sizes added up, then a failure, then a file nothing
  /// brings.
  static GeoFileWait? of(Iterable<GeoDownloadState> files) {
    if (files.isEmpty) return null;
    if (files.any((file) => file.coming)) {
      var received = 0;
      int? total = 0;
      for (final file in files) {
        final size = file.transfer?.total;
        received += file.transfer?.received ?? 0;
        total = total == null || size == null ? null : total + size;
      }
      return GeoFileComing(received: received, total: total);
    }
    for (final file in files) {
      if (file.failure case final failure?) return GeoFileFailed(failure);
    }
    return const GeoFileNotDownloaded();
  }
}

/// On its way. [total] is null until the size of every file is known.
final class GeoFileComing extends GeoFileWait {
  const GeoFileComing({required this.received, this.total});

  final int received;
  final int? total;

  @override
  bool operator ==(Object other) =>
      other is GeoFileComing &&
      other.received == received &&
      other.total == total;

  @override
  int get hashCode => Object.hash(received, total);
}

/// The last download gave nothing.
final class GeoFileFailed extends GeoFileWait {
  const GeoFileFailed(this.failure);

  final GeoRefreshFailure failure;

  @override
  bool operator ==(Object other) =>
      other is GeoFileFailed && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;
}

/// Not there, and nothing brings it.
final class GeoFileNotDownloaded extends GeoFileWait {
  const GeoFileNotDownloaded();
}

/// A rule whose geo file lacks its category until a download brings it, and the
/// [url] of that file.
class GeoWaitingRule {
  const GeoWaitingRule({
    required this.rule,
    required this.group,
    required this.url,
  });

  final RoutingRule rule;
  final RuleGroup group;
  final String url;
}

/// The rules of the groups that are on that wait for a geo file, and where the
/// file of each stands. A category the file does not list is not waited for,
/// since no download brings it, nor is a code no engine reads.
class GeoFileWaits {
  GeoFileWaits._(this.rules, this._files);

  factory GeoFileWaits.read(
    List<RuleGroupWithRules> groups,
    GeoDownloads downloads,
  ) {
    final addressOf = geoAddresses(groups.map((entry) => entry.group));
    final rules = [
      for (final entry in groups)
        if (entry.group.enabled)
          for (final rule in entry.rules)
            if (waitsForGeoFile(rule))
              GeoWaitingRule(
                rule: rule,
                group: entry.group,
                url: addressOf(entry.group, rule.kind),
              ),
    ];
    return GeoFileWaits._(rules, {
      for (final waiting in rules) waiting.url: downloads.of(waiting.url),
    });
  }

  final List<GeoWaitingRule> rules;
  final Map<String, GeoDownloadState> _files;

  /// The state of the file at [url]; null when no rule waits for it.
  GeoDownloadState? file(String url) => _files[url];

  /// The addresses the rules of [ruleIds] wait for.
  Set<String> addressesOf(Set<int> ruleIds) => {
    for (final waiting in rules)
      if (ruleIds.contains(waiting.rule.id)) waiting.url,
  };

  /// What the rules of [ruleIds] wait for; null when their files are there.
  GeoFileWait? ofRules(Set<int> ruleIds) => _waitFor(addressesOf(ruleIds));

  /// What the rules of the group [groupId] wait for.
  GeoFileWait? ofGroup(int groupId) => _waitFor({
    for (final waiting in rules)
      if (waiting.group.id == groupId) waiting.url,
  });

  GeoFileWait? _waitFor(Set<String> urls) =>
      GeoFileWait.of([for (final url in urls) _files[url]!]);
}

/// [GeoFileWaits] as the rules change and the downloads move. The rules are read
/// again once a download ends, so the first word after it is of the file it
/// brought.
Stream<GeoFileWaits> watchGeoFileWaits(
  RuleRepository rules,
  GeoDownloads downloads,
) => Stream.multi((controller) {
  List<RuleGroupWithRules>? groups;
  void show(List<RuleGroupWithRules> current) {
    groups = current;
    controller.add(GeoFileWaits.read(current, downloads));
  }

  Future<void> reread() async {
    try {
      final current = await rules.loadGroups();
      if (!controller.isClosed) show(current);
    } on StoreFailure {
      // The watch below brings the rules once the store answers.
    }
  }

  final subscriptions = [
    rules.watchGroups().listen(show, onError: controller.addError),
    downloads.changes.listen((url) {
      final known = groups;
      if (known == null) return;
      downloads.of(url).coming ? show(known) : unawaited(reread());
    }),
  ];
  controller.onCancel = () async {
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
  };
});

/// Whether a connect is refused while [rule] of [group] has no geo file: a
/// `block`, `proxy` or `route` rule of the user's own would leave traffic
/// unguarded.
bool connectNeedsGeoFile(RuleGroup group, RoutingRule rule) =>
    group.providerId == null && rule.outcome != RuleOutcome.direct;

/// Whether no geo file held for [rule] carries its category yet.
bool waitsForGeoFile(RoutingRule rule) =>
    (rule.kind == RuleKind.geoip || rule.kind == RuleKind.geosite) &&
    rule.geoTagPresent == null &&
    isGeoCodeTag(geoRuleTag(rule.kind, rule.value));
