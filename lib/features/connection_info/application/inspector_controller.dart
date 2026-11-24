// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';

part 'inspector_controller.g.dart';

/// One connection as the list draws it: the core's event, untouched, and where
/// it went in the app's terms.
class InspectorRecord {
  const InspectorRecord({required this.event, required this.outcome});

  final VpnConnEvent event;
  final RouteOutcome outcome;
}

/// K24's outcome tabs. A connection falls under the tab of where it went:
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

class InspectorState {
  const InspectorState({
    this.records = const [],
    this.paused = false,
    this.query = '',
    this.filter = InspectorFilter.all,
  });

  /// Oldest first, as the core reported them.
  final List<InspectorRecord> records;

  /// While held, [records] stays as it was; what arrives is kept and shown on
  /// resume.
  final bool paused;
  final String query;
  final InspectorFilter filter;

  /// The rows the tab and the search leave.
  List<InspectorRecord> get visible {
    final needle = query.trim().toLowerCase();
    return [
      for (final record in records)
        if (filter.admits(record.outcome) &&
            record.event.host.toLowerCase().contains(needle))
          record,
    ];
  }

  /// The RULE column exists only while the engine reports a rule: mihomo.
  bool get reportsRule =>
      records.any((record) => record.event.engine == 'mihomo');

  InspectorState copyWith({
    List<InspectorRecord>? records,
    bool? paused,
    String? query,
    InspectorFilter? filter,
  }) => InspectorState(
    records: records ?? this.records,
    paused: paused ?? this.paused,
    query: query ?? this.query,
    filter: filter ?? this.filter,
  );
}

/// K24's list of routed connections. The core's inspector runs while something
/// listens to this: it is switched on when the first listener arrives and off
/// when the last one leaves — the tab changed, the screen popped, the shell
/// switched to simple — and while the app is in the background.
@riverpod
class InspectorController extends _$InspectorController {
  var _held = <InspectorRecord>[];
  var _closed = false;
  var _hidden = false;

  @override
  InspectorState build() {
    final service = ref.watch(vpnServiceProvider);
    _closed = false;
    _hidden = false;
    _held = [];

    final subscription = service.onConnection.listen(_hear);
    final lifecycle = AppLifecycleListener(
      // The inspector cannot be left running in the background.
      onHide: () {
        _hidden = true;
        unawaited(service.setInspector(on: false));
      },
      onShow: () {
        _hidden = false;
        unawaited(service.setInspector(on: true));
      },
    );
    ref.onDispose(() {
      _closed = true;
      subscription.cancel();
      lifecycle.dispose();
      unawaited(service.setInspector(on: false));
    });

    // Nothing is switched on before the core has loaded, nor while hidden: a
    // hide before the load left the core's switch untouched, and the next show
    // switches it on.
    ref.read(vpnInitializationProvider.future).then<void>((_) {
      if (!_closed && !_hidden) unawaited(service.setInspector(on: true));
    }, onError: (Object _) {});

    return const InspectorState();
  }

  void _hear(VpnConnEvent event) {
    final service = ref.read(vpnServiceProvider);
    final record = InspectorRecord(
      event: event,
      outcome: routeOutcomeOf(event, poolNames: service.sessionPoolNames),
    );
    _held = [..._held, record];
    if (_held.length > inspectorCapacity) {
      _held = _held.sublist(_held.length - inspectorCapacity);
    }
    if (!state.paused) state = state.copyWith(records: _held);
  }

  void search(String query) => state = state.copyWith(query: query);

  void setFilter(InspectorFilter filter) =>
      state = state.copyWith(filter: filter);

  void togglePause() {
    final paused = !state.paused;
    state = state.copyWith(paused: paused, records: paused ? null : _held);
  }

  void clear() {
    _held = [];
    state = state.copyWith(records: const []);
  }

  /// What Share would hand the system: the rows the tab and the search show,
  /// through the redactor.
  String textToShare({required bool hideAppNames}) =>
      shareSnapshot()(hideAppNames: hideAppNames);

  /// [textToShare] over the rows shown now: rows that arrive or leave
  /// afterwards do not change what it writes.
  String Function({required bool hideAppNames}) shareSnapshot() {
    final redactor = ref.read(vpnServiceProvider).recordRedactor;
    final records = List.of(state.visible);
    return ({required hideAppNames}) => connectionsShareText([
      for (final record in records)
        redactor.connection(record.event, hideAppNames: hideAppNames),
    ]);
  }
}

/// What the stored servers and rules say a core id (`s12`, `g3`, `n7`, `c9`) is,
/// so a connection a rule sent to a named server, group or chain is written by
/// its name.
class InspectorTargets {
  const InspectorTargets({required this.providers, required this.ruleGroups});

  final List<ProviderWithServers> providers;
  final List<RuleGroupWithRules> ruleGroups;

  /// Null when nothing stored answers to [coreId]; the id then reads as a
  /// target that is gone.
  RouteTarget? of(String coreId) {
    if (coreId.length < 2) return null;
    final number = int.tryParse(coreId.substring(1));
    switch (coreId[0]) {
      case 's':
        final saved =
            providers
                .expand((entry) => entry.servers)
                .where((server) => server.id == number)
                .firstOrNull;
        return RouteTarget.server(
          serverId: saved?.id,
          name: saved?.name ?? coreId,
        );
      case 'g':
        final provider =
            providers.where((entry) => entry.provider.id == number).firstOrNull;
        return RouteTarget.group(
          providerId: provider?.provider.id,
          name: coreId,
        );
      case 'n':
        return _ofRule(number, RuleTargetKind.providerName);
      case 'c':
        return _ofRule(number, RuleTargetKind.chain);
    }
    return null;
  }

  RouteTarget? _ofRule(int? ruleId, RuleTargetKind kind) {
    for (final group in ruleGroups) {
      final target = group.targets[ruleId];
      if (target != null && target.kind == kind) return target;
    }
    return null;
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
