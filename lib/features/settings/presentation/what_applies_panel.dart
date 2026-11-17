// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/server_display_name.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/repositories/active_connection.dart'
    show serverScopeOf, sessionPoolFor;
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import '../application/server_group_choices.dart';
import 'applies_to.dart';
import 'rule_labels.dart';
import '../../../core/ui/route_target_line.dart';
import 'server_pick_body.dart';

/// «See what applies to a server»: read-only. The server is picked as the home
/// picks one, Auto across providers included, and the view lists the groups in
/// force, the DNS and where each part of it comes from, the rules by outcome and
/// the Catch All. It reads the plan a connection to that server would use.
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
          return GlitchPanelContent(
            title: labels.title,
            bodyKey: 'preview',
            focusesField: false,
            body: _PreviewBody(
              pick: pick,
              onChange: () => step.value = const _Providers(),
            ),
          );
        case _Providers():
          return GlitchPanelContent(
            title: panelContext.t.serverSelection.chooseProvider,
            bodyKey: 'providers',
            focusesField: false,
            onBack: () => step.value = const _Preview(),
            body: ProviderPickBody(
              current: pick.value,
              onPicked: (selection) {
                pick.value = selection;
                step.value = const _Preview();
              },
              onOpen: (provider) => step.value = _Servers(provider.id),
            ),
          );
        case _Servers(:final providerId):
          return GlitchPanelContent(
            title: panelContext.t.serverSelection.chooseProvider,
            bodyKey: 'servers:$providerId',
            focusesField: false,
            onBack: () => step.value = const _Providers(),
            body: ServerPickBody(
              providerId: providerId,
              current: pick.value,
              onPicked: (selection) {
                pick.value = selection;
                step.value = const _Preview();
              },
            ),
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
    case SelectedBalancer(group: ProviderGroupKey(:final providerId)):
      final provider =
          providers.where((p) => p.provider.id == providerId).firstOrNull;
      if (provider == null) return null;
      return (
        title: t.settings.routing.route.group(provider: provider.provider.name),
        provider: provider.provider.name,
        flag: null,
        auto: true,
      );
    case SelectedBalancer(group: FavouritesGroupKey()):
      final favourites = t.serverSelection.favourites;
      return (
        title: t.settings.routing.route.group(provider: favourites),
        provider: favourites,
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
    final routing = ref.watch(routingControllerProvider).value;
    final preferences = ref.watch(preferencesProvider).value;
    final providers = ref.watch(configGroupsProvider).value;

    if (routing == null || preferences == null || providers == null) {
      return const Center(child: GlitchLoader());
    }

    final selection = pick.value ?? preferences.selection;
    final resolved = _resolve(selection, providers, t);
    final pool =
        selection == null
            ? null
            : sessionPoolFor(
              selection,
              providers,
              available: ref.watch(availableEnginesProvider).value ?? const {},
              mode: preferences.engineMode,
            );
    final plan =
        resolved == null || pool == null
            ? null
            : planRouting(
              groups: [for (final group in routing.groups) group.source],
              scope: serverScopeOf(selection!, pool),
              depth: routingDepthOf(preferences),
              preferences: preferences,
              engine: engineFor(preferences.engineMode) ?? VpnEngine.xray,
            );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        SelectServerButton(
          mode: context.shellMode,
          title: resolved?.title ?? t.settings.routing.route.chooseServer,
          provider: resolved?.provider,
          countryCode: resolved?.flag,
          autoPicked: resolved?.auto ?? false,
          balancing: selection?.choosesEveryProvider ?? false,
          showsPing: false,
          plate: true,
          onPressed: onChange,
        ),
        if (plan != null)
          ..._sections(context, plan, ref.watch(serverGroupChoicesProvider)),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    RoutingPlan plan,
    List<ServerGroupChoice> choices,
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

    return [
      section(preview.groups, [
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
                width: 16 * tokens.metrics.scale,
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
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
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
                style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
              ),
            ],
          ),
      ]),
      section(labels.dns.title, [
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
      for (final outcome in [
        RuleOutcome.reject,
        RuleOutcome.direct,
        RuleOutcome.route,
        RuleOutcome.proxy,
      ])
        if ((plan.rules[outcome] ?? const []).isNotEmpty)
          section(
            switch (outcome) {
              RuleOutcome.reject => preview.block,
              RuleOutcome.direct => preview.direct,
              RuleOutcome.route => labels.route.title,
              RuleOutcome.proxy => preview.proxy,
            },
            [
              for (final planned in plan.rules[outcome]!)
                Column(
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
                            ruleKindLabel(t, planned.rule.kind),
                            style: tokens.typography.codeS.copyWith(
                              color: colors.mutedFg,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            planned.rule.value,
                            style: tokens.typography.codeS.copyWith(
                              color: colors.fg,
                            ),
                          ),
                        ),
                        Text(
                          fromOf(planned.from) ?? '',
                          style: tokens.typography.bodyS.copyWith(
                            color: colors.mutedFg,
                          ),
                        ),
                      ],
                    ),
                    if (planned.from.targets[planned.rule.id]
                        case final target?)
                      Padding(
                        padding: EdgeInsets.only(
                          left:
                              96 * tokens.metrics.scale +
                              tokens.metrics.spacingSm,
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
                  ],
                ),
            ],
          ),
      Row(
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
            plan.catchAll == CatchAll.proxyAll ? preview.proxy : preview.direct,
            style: tokens.typography.codeS.copyWith(
              color:
                  plan.catchAll == CatchAll.proxyAll
                      ? colors.accentGreenFg
                      : colors.accentBlueFg,
            ),
          ),
        ],
      ),
    ];
  }
}
