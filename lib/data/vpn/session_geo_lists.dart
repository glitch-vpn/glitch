// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data_providers.dart';
import '../db/tables.dart' show GeoTagKind, RuleKind;
import '../geo/geo_defaults.dart';
import '../geo/geo_downloads.dart';
import '../geo/geo_file_tags.dart';
import '../geo/geo_file_waits.dart' show geoReadOf, readsGeoFile;
import '../geo/geo_wanted_tags.dart' show geoAddresses;
import 'routing_plan.dart' show groupsInForce;
import 'routing_rules_service.dart' show resolveGeoInputs;
import 'session_routing.dart' show SessionRouting;

part 'session_geo_lists.g.dart';

/// Follows the geo lists the running session goes without since its engine
/// cannot read them. The core names them with every session, and again when the
/// app opens over one; [SessionRouting.geoLists] says which rules read them there.
/// [GeoDownloads.unread] has those for every screen, until a session says
/// otherwise, another file comes or the app is closed. Of a file no engine has
/// read yet nothing is said, though its rules are in force only from the next
/// session on; one an engine has refused as well ([GeoDownloads.isRefused]) is
/// told of like the one before it.
///
/// The state names the other files a new session would be given for them, though
/// its `routingDigest` stays the same, and is null where there are none.
@Riverpod(keepAlive: true)
class SessionGeoLists extends _$SessionGeoLists {
  var _looks = 0;

  /// What the last session went without: what a rule reads, and the list it was
  /// given.
  Map<String, String> _out = const {};

  @override
  String? build() {
    final vpn = ref.watch(vpnServiceProvider);
    final downloads = ref.watch(geoPipelineProvider).downloads;
    void follow(_) => unawaited(_follow());
    final subscriptions = [
      vpn.onUnreadGeoListsChanged.listen(follow),
      vpn.onStatusChanged.listen(follow),
      ref.watch(activeConnectionProvider).changes.listen(follow),
      downloads.changes
          .where((url) => !downloads.of(url).coming)
          .listen(follow),
      downloads.unreadChanges.listen(follow),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    scheduleMicrotask(() {
      if (ref.mounted) follow(null);
    });
    return null;
  }

  Future<void> _follow() async {
    final look = ++_looks;
    bool superseded() => !ref.mounted || look != _looks;
    final active = ref.read(activeConnectionProvider);
    await active.restored;
    if (superseded()) return;
    final names = ref.read(vpnServiceProvider).unreadGeoLists;
    // While another session is on its way the names are of the one before it.
    final session = active.routing;
    if (names == null) {
      state = null;
      if (_out.isEmpty) return;
    } else if (session == null || !active.confirmed) {
      return;
    } else {
      _out = {
        for (final MapEntry(key: read, value: name)
            in (session.geoLists ?? const {}).entries)
          if (names.contains(name)) read: name,
      };
    }
    final lacked = _out;

    final pipeline = ref.read(geoPipelineProvider);
    final downloads = pipeline.downloads;
    try {
      final groups = await ref.read(ruleRepositoryProvider).loadGroups();
      if (superseded()) return;
      final included =
          names == null
              ? groups
              : groupsInForce(groups: groups, scope: session!.scope);
      final addressOf = geoAddresses(groups.map((entry) => entry.group));
      final out = [
        for (final entry in included)
          for (final rule in entry.rules)
            if (readsGeoFile(rule))
              if (geoReadOf(entry.group, rule) case final read)
                if (lacked[read] case final name?)
                  (
                    read: read,
                    name: name,
                    kind: rule.kind,
                    url: addressOf(entry.group, rule.kind),
                    namespace: name
                        .substring(name.indexOf(':') + 1)
                        .substring(0, geoNamespaceLength),
                  ),
      ];

      final inputs = resolveGeoInputs(included, allGroups: groups);
      final others = <String>{};
      final unread = <String, String>{};
      for (final (:read, :name, :url, :kind, :namespace) in out) {
        String? carried;
        if (builtInGeoFileAt(url) case final file?) {
          carried = geoNamespaceOf(file.sha256);
          if (namespace != carried) downloads.passOver(namespace, url: url);
        }
        final (half, files) =
            kind == RuleKind.geoip
                ? (GeoTagKind.ip, inputs.geoip)
                : (GeoTagKind.site, inputs.geosite);
        final file = files.firstWhere((file) => file.url == url);
        final served = await pipeline.namespaceServed(file, half);
        final another = served != null && served != namespace;
        if (another) others.add(served);
        // The carried release stands in for a download that is still bad.
        if (!another ||
            served == carried ||
            downloads.isRefused(name.replaceFirst(namespace, served))) {
          unread[read] = url;
        }
      }
      if (superseded()) return;
      downloads.setUnread(unread);
      if (names == null) return;
      state = others.isEmpty ? null : (others.toList()..sort()).join(' ');
    } on Object {
      // A store that will not answer. The next event looks again.
    }
  }
}
