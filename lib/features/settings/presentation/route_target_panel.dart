// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/discard_changes.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/server_display_name.dart';
import '../../../i18n/translations.g.dart';
import 'server_pick_body.dart';

/// K16's «Route to»: where a rule sends traffic, as the steps of a panel. «Server»
/// is the home's choice without Auto across providers, one pick and back to the
/// rule; «Chain» is two or three servers in order, the last of which exits. One
/// sheet or drawer is up at a time, so the rule's form hosts these steps as a
/// step of itself rather than opening a second panel.
class RouteToFlow {
  RouteToFlow({RouteTarget? initial}) {
    reset(initial);
  }

  final _mode = ValueNotifier<RuleTargetKind>(RuleTargetKind.server);
  final _hops = ValueNotifier<List<RouteHop?>>(const [null, null]);
  final _step = ValueNotifier<_Step>(const _Home());

  /// Notifies whenever the shown step or its choices change.
  late final Listenable changes = Listenable.merge([_mode, _hops, _step]);

  /// Starts again from [initial], on the home step.
  void reset(RouteTarget? initial) {
    final chain =
        initial?.kind == RuleTargetKind.chain &&
        initial!.hops.length >= minChainHops;
    _mode.value = chain ? RuleTargetKind.chain : RuleTargetKind.server;
    _hops.value =
        chain
            ? [
              for (final hop in initial.hops) hop.serverId == null ? null : hop,
            ]
            : const [null, null];
    _step.value = const _Home();
    _initialMode = _mode.value;
    _initialHops = _hops.value;
  }

  late RuleTargetKind _initialMode;
  late List<RouteHop?> _initialHops;

  /// The mode or a hop of the chain was picked since [reset], and Done has not
  /// handed it over.
  bool get _holdsChoice =>
      _mode.value != _initialMode || !identical(_hops.value, _initialHops);

  bool get _chainChanged =>
      !const IterableEquality<int>().equals(
        _initialHops.map((hop) => hop?.serverId).nonNulls,
        _hops.value.map((hop) => hop?.serverId).nonNulls,
      );

  Future<void> _back(BuildContext context, VoidCallback onBack) async {
    if (_chainChanged) {
      final discard = await DiscardChanges.chain.confirm(context);
      if (!discard || !context.mounted) return;
    }
    onBack();
  }

  /// The server that stands in the chain's place [hop]; null for an empty place
  /// and for a plain server.
  SelectedServer? _serverAt(int? hop) {
    final serverId = hop == null ? null : _hops.value[hop]?.serverId;
    return serverId == null ? null : SelectedServer(serverId);
  }

  /// The servers of the chain's places other than [hop]; none for a plain server.
  Set<int> _serversInOtherPlaces(int? hop) => {
    if (hop != null)
      for (final (index, other) in _hops.value.indexed)
        if (other?.serverId case final serverId? when index != hop) serverId,
  };

  void dispose() {
    _mode.dispose();
    _hops.dispose();
    _step.dispose();
  }

  /// The panel content of the current step. [onBack] is the home step's back
  /// control; the other steps go back a step. [holdsChoice] says whether the
  /// panel hosting the steps holds a choice of its own.
  GlitchPanelContent content(
    BuildContext panelContext, {
    required ValueChanged<RouteTarget> onChosen,
    VoidCallback? onBack,
    bool holdsChoice = false,
  }) {
    final holds = holdsChoice || _holdsChoice;
    final t = panelContext.t.settings.routing.route;
    final mode = _mode;
    final hops = _hops;
    final step = _step;

    switch (step.value) {
      case _Home():
        return GlitchPanelContent.slivers(
          title: t.title,
          bodyKey: 'home',
          focusesField: false,
          onBack: onBack == null ? null : () => _back(panelContext, onBack),
          holdsChoice: holds,
          slivers: [
            _RouteHome(mode: mode, hops: hops, step: step, onChosen: onChosen),
          ],
          footer:
              mode.value == RuleTargetKind.chain
                  ? _ChainDone(hops: hops, onDone: onChosen)
                  : null,
        );
      case _Providers(:final hop):
        return GlitchPanelContent.slivers(
          title: panelContext.t.serverSelection.chooseProvider,
          bodyKey: 'providers:$hop',
          focusesField: false,
          onBack: () => step.value = const _Home(),
          holdsChoice: holds,
          slivers: [
            ProviderPickBody(
              current: _serverAt(hop),
              allowsAllProviders: false,
              allowsProviderAuto: false,
              serversInOtherPlaces: _serversInOtherPlaces(hop),
              onPicked: (selection) {
                if (selection is SelectedServer) {
                  _picked(selection, hop, hops, step, onChosen, panelContext);
                }
              },
              onOpen: (provider) => step.value = _Servers(provider.id, hop),
            ),
          ],
        );
      case _Servers(:final providerId, :final hop):
        final providers =
            ProviderScope.containerOf(
              panelContext,
            ).read(configGroupsProvider).value ??
            const <ProviderWithServers>[];
        final provider =
            providers
                .where((entry) => entry.provider.id == providerId)
                .firstOrNull;
        return GlitchPanelContent.slivers(
          title:
              provider == null
                  ? panelContext.t.serverSelection.chooseProvider
                  : providerDisplayName(panelContext.t, provider.provider),
          bodyKey: 'servers:$providerId:$hop',
          focusesField: false,
          onBack:
              () => step.value = hop == null ? const _Home() : _Providers(hop),
          holdsChoice: holds,
          slivers: [
            ServerPickBody(
              providerId: providerId,
              current: _serverAt(hop),
              allowsProviderAuto: hop == null,
              serversInOtherPlaces: _serversInOtherPlaces(hop),
              onPicked:
                  (selection) => _picked(
                    selection,
                    hop,
                    hops,
                    step,
                    onChosen,
                    panelContext,
                  ),
            ),
          ],
        );
    }
  }
}

/// A pick of the server step: the whole target for «Server», one hop of the
/// chain otherwise. The server that stands in the hop already stays as it is.
void _picked(
  ServerSelection selection,
  int? hop,
  ValueNotifier<List<RouteHop?>> hops,
  ValueNotifier<_Step> step,
  ValueChanged<RouteTarget> choose,
  BuildContext context,
) {
  final providers =
      ProviderScope.containerOf(context).read(configGroupsProvider).value;
  if (providers == null) return;

  switch (selection) {
    case SelectedServer(:final serverId):
      for (final entry in providers) {
        for (final server in entry.servers) {
          if (server.id != serverId) continue;
          final name = serverDisplayName(server);
          if (hop == null) {
            choose(RouteTarget.server(serverId: serverId, name: name));
            return;
          }
          if (hops.value[hop]?.serverId != serverId) {
            hops.value = [
              for (final (index, other) in hops.value.indexed)
                index == hop
                    ? RouteHop(serverId: serverId, label: name)
                    : other,
            ];
          }
          step.value = const _Home();
          return;
        }
      }
    case SelectedBalancer(group: ProviderGroupKey(:final providerId)):
      for (final entry in providers) {
        if (entry.provider.id != providerId) continue;
        choose(
          RouteTarget.group(
            providerId: providerId,
            name: providerDisplayName(context.t, entry.provider),
          ),
        );
        return;
      }
    case SelectedAllProviders() ||
        SelectedBalancer(group: FavouritesGroupKey()):
      return;
  }
}

sealed class _Step {
  const _Step();
}

final class _Home extends _Step {
  const _Home();
}

final class _Providers extends _Step {
  const _Providers(this.hop);

  /// The chain's hop being chosen.
  final int hop;
}

final class _Servers extends _Step {
  const _Servers(this.providerId, this.hop);

  final int providerId;

  /// The chain's hop being chosen; null for a plain server, whose providers
  /// stand on the home step.
  final int? hop;
}

class _RouteHome extends ConsumerWidget {
  const _RouteHome({
    required this.mode,
    required this.hops,
    required this.step,
    required this.onChosen,
  });

  final ValueNotifier<RuleTargetKind> mode;
  final ValueNotifier<List<RouteHop?>> hops;
  final ValueNotifier<_Step> step;
  final ValueChanged<RouteTarget> onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t.settings.routing.route;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: GlitchSegmented<RuleTargetKind>(
            selected: mode.value,
            onSelected: (kind) => mode.value = kind,
            options: [
              GlitchSegment(value: RuleTargetKind.server, label: t.server),
              GlitchSegment(value: RuleTargetKind.chain, label: t.chain),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver:
              mode.value == RuleTargetKind.chain
                  ? SliverToBoxAdapter(
                    child: _ChainEditor(
                      hops: hops,
                      onPick: (index) => step.value = _Providers(index),
                    ),
                  )
                  : ProviderPickBody(
                    current: null,
                    allowsAllProviders: false,
                    onPicked:
                        (selection) => _picked(
                          selection,
                          null,
                          hops,
                          step,
                          onChosen,
                          context,
                        ),
                    onOpen:
                        (provider) => step.value = _Servers(provider.id, null),
                  ),
        ),
      ],
    );
  }
}

/// The servers of a chain in order, 8 apart: the number, the server as the
/// home's button on a plate, × while more than the least remain, then «Add
/// server» and the note on where traffic leaves.
class _ChainEditor extends ConsumerWidget {
  const _ChainEditor({required this.hops, required this.onPick});

  final ValueNotifier<List<RouteHop?>> hops;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t.settings.routing.route;
    final providers =
        ref.watch(configGroupsProvider).value ?? const <ProviderWithServers>[];
    final current = hops.value;

    ({String title, String? provider, String? flag}) describe(RouteHop? hop) {
      if (hop == null) {
        return (title: t.chooseServer, provider: null, flag: null);
      }
      for (final entry in providers) {
        for (final server in entry.servers) {
          if (server.id == hop.serverId) {
            return (
              title: serverDisplayName(server),
              provider: providerDisplayName(context.t, entry.provider),
              flag: server.countryCode,
            );
          }
        }
      }
      return (title: hop.label, provider: null, flag: null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        for (final (index, hop) in current.indexed)
          Row(
            spacing: tokens.metrics.spacingXs,
            children: [
              SizedBox(
                width: 12 * tokens.metrics.scale,
                child: Text(
                  '${index + 1}',
                  style: tokens.typography.codeS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              Expanded(
                child: SelectServerButton(
                  mode: context.shellMode,
                  title: describe(hop).title,
                  provider: describe(hop).provider,
                  countryCode: describe(hop).flag,
                  showsPing: false,
                  plate: true,
                  onPressed: () => onPick(index),
                ),
              ),
              GlitchButton.icon(
                icon: tokens.icons.close,
                semanticLabel: context.t.common.delete,
                dense: true,
                onPressed:
                    current.length > minChainHops
                        ? () =>
                            hops.value = [
                              for (final (i, other) in current.indexed)
                                if (i != index) other,
                            ]
                        : null,
              ),
            ],
          ),
        if (current.length < maxChainHops)
          Align(
            alignment: Alignment.centerLeft,
            child: GlitchButton.link(
              label: t.addServer,
              icon: tokens.icons.add,
              onPressed: () => hops.value = [...current, null],
            ),
          ),
        Text(
          t.exitNote,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}

class _ChainDone extends StatelessWidget {
  const _ChainDone({required this.hops, required this.onDone});

  final ValueNotifier<List<RouteHop?>> hops;
  final ValueChanged<RouteTarget> onDone;

  @override
  Widget build(BuildContext context) {
    final target = RouteTarget.chain([
      for (final hop in hops.value)
        hop ?? const RouteHop(serverId: null, label: ''),
    ]);

    return GlitchButton.secondary(
      label: context.t.common.done,
      block: true,
      onPressed: target.isWellFormed ? () => onDone(target) : null,
    );
  }
}
