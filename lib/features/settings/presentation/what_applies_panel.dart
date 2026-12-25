// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../data/db/tables.dart';
import '../../../data/geo/geo_file_waits.dart' show GeoFileWaits;
import '../../../data/server_display_name.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/routing_rules_service.dart' show RuleSupportState;
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/rule_support.dart';
import '../application/server_group_choices.dart';
import 'applies_to.dart';
import 'geo_file_wait_line.dart';
import 'group_out_of_force.dart';
import 'rule_labels.dart';
import '../../../core/ui/route_target_line.dart';
import 'server_pick_body.dart';

/// «See what applies to a server»: read-only. The server is picked as the home
/// picks one, Auto across providers included, and the view lists the groups in
/// force, the DNS and where each part of it comes from, the rules by outcome and
/// the Catch All. It reads the plan a connection to that server would use, and
/// says of a group switched on that this plan leaves out why.
Future<void> showWhatApplies(BuildContext context) {
  final pick = ValueNotifier<ServerSelection?>(null);
  final step = ValueNotifier<_Step>(const _Preview());
  final labels = context.t.settings.routing.preview;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([pick, step]),
    builder: (panelContext) {
      switch (step.value) {
        case _Preview():
          return GlitchPanelContent.slivers(
            title: labels.title,
            bodyKey: 'preview',
            focusesField: false,
            slivers: [
              _PreviewBody(
                pick: pick,
                onChange: () => step.value = const _Providers(),
              ),
            ],
          );
        case _Providers():
          return GlitchPanelContent.slivers(
            title: panelContext.t.serverSelection.chooseProvider,
            bodyKey: 'providers',
            focusesField: false,
            onBack: () => step.value = const _Preview(),
            holdsChoice: false,
            slivers: [
              ProviderPickBody(
                current: pick.value,
                onPicked: (selection) {
                  pick.value = selection;
                  step.value = const _Preview();
                },
                onOpen: (provider) => step.value = _Servers(provider.id),
              ),
            ],
          );
        case _Servers(:final providerId):
          return GlitchPanelContent.slivers(
            title: panelContext.t.serverSelection.chooseProvider,
            bodyKey: 'servers:$providerId',
            focusesField: false,
            onBack: () => step.value = const _Providers(),
            holdsChoice: false,
            slivers: [
              ServerPickBody(
                providerId: providerId,
                current: pick.value,
                onPicked: (selection) {
                  pick.value = selection;
                  step.value = const _Preview();
                },
              ),
            ],
          );
      }
    },
  ).whenComplete(() {
    pick.dispose();
    step.dispose();
  });
}

sealed class _Step {
  const _Step();
}

final class _Preview extends _Step {
  const _Preview();
}

final class _Providers extends _Step {
  const _Providers();
}

final class _Servers extends _Step {
  const _Servers(this.providerId);

  final int providerId;
}

/// How the button of a selection is drawn.
({String title, String? provider, String? flag, bool auto})? _resolve(
  ServerSelection? selection,
  List<ProviderWithServers> providers,
  Translations t,
) {
  switch (selection) {
    case null:
      return null;
    case SelectedAllProviders():
      return (
        title: t.serverSelection.auto.title,
        provider: null,
        flag: null,
        auto: true,
      );
    case SelectedBalancer(:final group):
      final named = serverGroupFor(group, providers);
      if (named == null) return null;
      final name = serverGroupTitle(t, named);
      return (
        title: t.settings.routing.route.group(provider: name),
        provider: name,
        flag: null,
        auto: true,
      );
    case SelectedServer(:final serverId):
      for (final provider in providers) {
        final server =
            provider.servers.where((s) => s.id == serverId).firstOrNull;
        if (server != null) {
          return (
            title: serverDisplayName(server),
            provider: provider.provider.name,
            flag: server.countryCode,
            auto: false,
          );
        }
      }
      return null;
  }
}

class _PreviewBody extends ConsumerWidget {
  const _PreviewBody({required this.pick, required this.onChange});

  final ValueNotifier<ServerSelection?> pick;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t;
    final routingReady = ref.watch(
      routingControllerProvider.select((state) => state.hasValue),
    );
    final (preferencesReady, storedSelection) = ref.watch(
      preferencesProvider.select(
        (state) => (state.hasValue, state.value?.selection),
      ),
    );
    final selection = pick.value ?? storedSelection;
    final (providersReady, resolved) = ref.watch(
      configGroupsProvider.select(
        (state) => (
          state.hasValue,
          _resolve(selection, state.value ?? const [], t),
        ),
      ),
    );

    if (!routingReady || !preferencesReady || !providersReady) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    final plan =
        resolved == null ? null : ref.watch(whatAppliesPlanProvider(selection));

    final button = SelectServerButton(
      mode: context.shellMode,
      title: resolved?.title ?? t.settings.routing.route.chooseServer,
      provider: resolved?.provider,
      countryCode: resolved?.flag,
      autoPicked: resolved?.auto ?? false,
      balancing: selection?.choosesEveryProvider ?? false,
      showsPing: false,
      plate: true,
      onPressed: onChange,
    );
    final gap = tokens.metrics.spacingLg;
    final sections =
        plan == null
            ? const <Widget>[]
            : _sections(
              context,
              plan,
              ref.watch(serverGroupChoicesProvider),
              ref.watch(ruleSupportProvider),
              ref.watch(routingControllerProvider).value!.groups,
              ref.watch(selectionReachProvider(selection)),
              ref.watch(geoFileWaitsProvider).value,
            );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: button),
        for (final section in sections) ...[
          SliverToBoxAdapter(child: SizedBox(height: gap)),
          section,
        ],
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    RoutingPlan plan,
    List<ServerGroupChoice> choices,
    RuleSupportReport support,
    List<RoutingGroupView> groups,
    GroupReach? reach,
    GeoFileWaits? waits,
  ) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final labels = t.settings.routing;
    final preview = labels.preview;

    Widget section(String title, List<Widget> rows, {String? from}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Row(
          children: [
            Expanded(child: GlitchSectionTitle(title)),
            if (from != null)
              Text(
                from,
                style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
              ),
          ],
        ),
        ...rows,
      ],
    );

    Widget line(String label, String value, {String? from}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacingSm,
      children: [
        SizedBox(
          width: 120 * tokens.metrics.scale,
          child: Text(
            label,
            style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: tokens.typography.codeS.copyWith(color: colors.fg),
          ),
        ),
        if (from != null)
          Text(
            preview.from(group: from),
            style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
          ),
      ],
    );

    String? fromOf(RuleGroupWithRules? group) =>
        group == null
            ? null
            : (group.group.isDefault ? labels.userRules : group.label ?? '');

    final dns = plan.dns;

    Widget rules(
      String title,
      List<PlannedRule> planned,
    ) => SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Row(children: [Expanded(child: GlitchSectionTitle(title))]),
        ),
        SliverToBoxAdapter(child: SizedBox(height: tokens.metrics.spacingSm)),
        GlitchLazySliver(
          itemCount: planned.length,
          gap: tokens.metrics.spacingSm,
          itemKey: (index) => ValueKey(planned[index].rule.id),
          itemBuilder: (context, index) {
            final plannedRule = planned[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.metrics.spacing2xs,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: tokens.metrics.spacingSm,
                  children: [
                    SizedBox(
                      width: 96 * tokens.metrics.scale,
                      child: Text(
                        ruleKindLabel(t, plannedRule.rule.kind),
                        style: tokens.typography.codeS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        plannedRule.rule.value,
                        style: tokens.typography.codeS.copyWith(
                          color: colors.fg,
                        ),
                      ),
                    ),
                    Text(
                      fromOf(plannedRule.from) ?? '',
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ],
                ),
                if (plannedRule.from.targets[plannedRule.rule.id]
                    case final target?)
                  Padding(
                    padding: EdgeInsets.only(
                      left:
                          96 * tokens.metrics.scale + tokens.metrics.spacingSm,
                    ),
                    child: Row(
                      spacing: tokens.metrics.spacingXs,
                      children: [
                        GlyphSlot(
                          icon: tokens.icons.moveAddress,
                          size: 12,
                          color: colors.mutedFg,
                        ),
                        Expanded(child: RouteTargetLine(target: target)),
                      ],
                    ),
                  ),
                if (waits?.ofRules({plannedRule.rule.id}) case final wait?)
                  GeoFileWaitLine(wait: wait),
                if (plannedRule.rule.kind == RuleKind.app &&
                    support.states[plannedRule.rule.id] ==
                        RuleSupportState.requiresTunnel)
                  Text(
                    t.settings.routing.entryLeftOut.proxy,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );

    final numberWidth = 16 * tokens.metrics.scale;
    return [
      SliverToBoxAdapter(
        child: section(preview.groups, [
          if (plan.groups.isEmpty)
            Text(
              labels.noRules,
              style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
            ),
          for (final (index, group) in plan.groups.indexed)
            Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                SizedBox(
                  width: numberWidth,
                  child: Text(
                    '${index + 1}',
                    style: tokens.typography.codeS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    fromOf(group) ?? '',
                    style: tokens.typography.rowTitle.copyWith(
                      color: colors.fg,
                    ),
                  ),
                ),
                Text(
                  groupScopeLabel(
                    context.t,
                    providerName: group.providerName,
                    isProvider: group.group.providerId != null,
                    serverGroupIds: group.serverGroupIds,
                    choices: choices,
                  ),
                  style: tokens.typography.bodyS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ],
            ),
          for (final RoutingGroupView(source: group) in groups)
            if (reach != null && reach.leavesOut(group))
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: numberWidth + tokens.metrics.spacingSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fromOf(group) ?? '',
                      style: tokens.typography.rowTitle.copyWith(
                        color: colors.fg,
                      ),
                    ),
                    GroupOutOfForce(
                      group: group,
                      reach: reach,
                      // The pick is the home's own, so the view follows it.
                      onPicked: () => pick.value = null,
                    ),
                  ],
                ),
              ),
        ]),
      ),
      SliverToBoxAdapter(
        child: section(labels.dns.title, [
          line(
            preview.throughVpn,
            dns.servers.join(', '),
            from: fromOf(dns.serversFrom),
          ),
          line(
            preview.bypassVpn,
            dns.directServers.join(', '),
            from: fromOf(dns.directServersFrom),
          ),
          line(
            labels.domainStrategy.label,
            dns.domainStrategy,
            from: fromOf(dns.domainStrategyFrom),
          ),
        ]),
      ),
      for (final outcome in [
        RuleOutcome.reject,
        RuleOutcome.direct,
        RuleOutcome.route,
        RuleOutcome.proxy,
      ])
        if (plan.rules[outcome] case final planned? when planned.isNotEmpty)
          rules(switch (outcome) {
            RuleOutcome.reject => preview.block,
            RuleOutcome.direct => preview.direct,
            RuleOutcome.route => labels.route.title,
            RuleOutcome.proxy => preview.proxy,
          }, planned),
      SliverToBoxAdapter(
        child: Row(
          spacing: tokens.metrics.spacingXs,
          children: [
            Text(
              preview.everythingElse,
              style: tokens.typography.rowTitle.copyWith(color: colors.fg),
            ),
            GlyphSlot(
              icon: tokens.icons.moveAddress,
              size: 12,
              color: colors.mutedFg,
            ),
            Text(
              plan.catchAll == CatchAll.proxyAll
                  ? preview.proxy
                  : preview.direct,
              style: tokens.typography.codeS.copyWith(
                color:
                    plan.catchAll == CatchAll.proxyAll
                        ? colors.accentGreenFg
                        : colors.accentBlueFg,
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
