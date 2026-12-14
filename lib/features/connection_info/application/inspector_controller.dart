// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/off_ui_thread.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';
import 'inspector_recording.dart';

part 'inspector_controller.g.dart';

/// K24's outcome tabs. A route falls under the tab of where it went:
/// block and a rejected one under reject, direct under direct, and whatever
/// leaves through a server (the pool, a named server, group or chain) under
/// proxy. The core's own plumbing falls under none, so only All shows it.
enum InspectorFilter {
  all,
  direct,
  proxy,
  reject;

  bool admits(RouteOutcome outcome) => switch (outcome) {
    ProxyOutcome() || NamedTargetOutcome() => this == all || this == proxy,
    DirectOutcome() => this == all || this == direct,
    BlockOutcome() => this == all || this == reject,
    InternalOutcome() => this == all,
  };
}

/// What the screen shows: the recording's routes, narrowed by the tab and the
/// search, which live as long as the screen does.
class InspectorState {
  InspectorState({
    required this.recording,
    this.query = '',
    this.filter = InspectorFilter.all,
  }) : visible = _matching(recording.records, query, filter),
       reportsRule = recording.records.any(
         (record) => record.event.engine == 'mihomo',
       );

  final InspectorRecordingState recording;
  final String query;
  final InspectorFilter filter;

  RecordingPhase get phase => recording.phase;

  /// When a running recording stops; null unless one runs.
  DateTime? get endsAt => recording.endsAt;

  int get count => recording.count;

  /// Before the first recording and after Clear: nothing on the screen has
  /// anything to act on.
  bool get isIdle => !recording.isRecording && count == 0;

  /// Oldest first, as the core reported them.
  List<InspectorRecord> get records => recording.records;

  /// The rows the tab and the search leave. An empty search on All is
  /// [records] itself, so a second read does not walk the hosts again.
  final List<InspectorRecord> visible;

  /// The RULE column exists only while the engine reports a rule: mihomo.
  final bool reportsRule;

  static List<InspectorRecord> _matching(
    List<InspectorRecord> records,
    String query,
    InspectorFilter filter,
  ) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty && filter == InspectorFilter.all) return records;
    return [
      for (final record in records)
        if (filter.admits(record.outcome) &&
            (needle.isEmpty ||
                record.event.host.toLowerCase().contains(needle)))
          record,
    ];
  }
}

/// K24's list of routes: the session's [InspectorRecording] under the tab and
/// the search of the screen showing it.
@riverpod
class InspectorController extends _$InspectorController {
  var _query = '';
  var _filter = InspectorFilter.all;

  @override
  InspectorState build() => _viewOf(ref.watch(inspectorRecordingProvider));

  // The query and the tab live in the fields, which a new recording state
  // rebuilds the view around.
  InspectorState _viewOf(InspectorRecordingState recording) =>
      InspectorState(recording: recording, query: _query, filter: _filter);

  void search(String query) {
    _query = query;
    state = _viewOf(state.recording);
  }

  void setFilter(InspectorFilter filter) {
    _filter = filter;
    state = _viewOf(state.recording);
  }

  /// The rows the tab and the search show, through the redactor, one string
  /// per row. The joined text is built when it leaves.
  List<String> shareLines({required bool hideAppNames}) =>
      _redactConnectionLines(
        [for (final record in state.visible) record.event],
        hideAppNames: hideAppNames,
        redactor: ref.read(vpnServiceProvider).recordRedactor,
      );

  /// [shareLines] as one string.
  String textToShare({required bool hideAppNames}) =>
      shareLines(hideAppNames: hideAppNames).join('\n');

  /// Snapshots the rows shown now and returns a loader that redacts them on a
  /// worker isolate for either position of «Hide app names».
  Future<List<String>> Function({required bool hideAppNames})
  shareLinesLoader() {
    final events = [for (final record in state.visible) record.event];
    final redactor = ref.read(vpnServiceProvider).recordRedactor.detached();
    final offUiThread = ref.read(offUiThreadProvider);
    return ({required hideAppNames}) => offUiThread(
      () => _redactConnectionLines(
        events,
        hideAppNames: hideAppNames,
        redactor: redactor,
      ),
    );
  }

  /// [textToShare] over the rows shown now, redacted on a worker isolate. The
  /// rows and the redactor are the ones from this call: a television send runs
  /// the closure later, after this controller can be gone.
  Future<String> Function({required bool hideAppNames}) shareSnapshot() {
    final events = [for (final record in state.visible) record.event];
    final redactor = ref.read(vpnServiceProvider).recordRedactor.detached();
    final offUiThread = ref.read(offUiThreadProvider);
    return ({required hideAppNames}) => offUiThread(
      () => _redactConnectionLines(
        events,
        hideAppNames: hideAppNames,
        redactor: redactor,
      ).join('\n'),
    );
  }
}

List<String> _redactConnectionLines(
  List<VpnConnEvent> events, {
  required bool hideAppNames,
  required RecordRedactor redactor,
}) => [
  for (final event in events)
    routesShareText([redactor.connection(event, hideAppNames: hideAppNames)]),
];

/// What the stored servers and rules say a core id (`s12`, `g3`, `n7`, `c9`) is,
/// so a route a rule sent to a named server, group or chain is written by
/// its name.
class InspectorTargets {
  InspectorTargets({
    required List<ProviderWithServers> providers,
    required List<RuleGroupWithRules> ruleGroups,
  }) : _servers = _serversOf(providers),
       _groups = {for (final entry in providers) entry.provider.id},
       _providerNames = _targetsOf(ruleGroups, RuleTargetKind.providerName),
       _chains = _targetsOf(ruleGroups, RuleTargetKind.chain);

  final Map<int, RouteTarget> _servers;
  final Set<int> _groups;
  final Map<int, RouteTarget> _providerNames;
  final Map<int, RouteTarget> _chains;

  /// Null when nothing stored answers to [coreId]; the id then reads as a
  /// target that is gone.
  RouteTarget? of(String coreId) {
    if (coreId.length < 2) return null;
    final number = int.tryParse(coreId.substring(1));
    return switch (coreId[0]) {
      's' =>
        (number == null ? null : _servers[number]) ??
            RouteTarget.server(serverId: null, name: coreId),
      'g' => RouteTarget.group(
        providerId: number != null && _groups.contains(number) ? number : null,
        name: coreId,
      ),
      'n' => number == null ? null : _providerNames[number],
      'c' => number == null ? null : _chains[number],
      _ => null,
    };
  }

  static Map<int, RouteTarget> _serversOf(List<ProviderWithServers> providers) {
    final servers = <int, RouteTarget>{};
    for (final server in providers.expand((entry) => entry.servers)) {
      servers.putIfAbsent(
        server.id,
        () => RouteTarget.server(serverId: server.id, name: server.name),
      );
    }
    return servers;
  }

  static Map<int, RouteTarget> _targetsOf(
    List<RuleGroupWithRules> groups,
    RuleTargetKind kind,
  ) {
    final targets = <int, RouteTarget>{};
    for (final group in groups) {
      for (final entry in group.targets.entries) {
        if (entry.value.kind == kind) {
          targets.putIfAbsent(entry.key, () => entry.value);
        }
      }
    }
    return targets;
  }
}

/// The rule groups, which hold the targets a chain or a profile's name stands for.
@riverpod
Stream<List<RuleGroupWithRules>> inspectorRuleGroups(Ref ref) =>
    ref.watch(ruleRepositoryProvider).watchGroups();

@riverpod
InspectorTargets inspectorTargets(Ref ref) => InspectorTargets(
  providers:
      ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[],
  ruleGroups: ref.watch(inspectorRuleGroupsProvider).value ?? const [],
);
