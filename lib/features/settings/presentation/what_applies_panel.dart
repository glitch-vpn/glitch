// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/server_choice.dart';
import '../../../data/server_display_name.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/routing_plan.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import 'rule_labels.dart';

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
            body: _ProviderChoice(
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
            body: _ServerChoice(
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

/// The scope a selection stands for, and how its button is drawn.
({ServerScope scope, String title, String? provider, String? flag, bool auto})?
_resolve(
  ServerSelection? selection,
  List<ProviderWithServers> providers,
  Translations t,
) {
  switch (selection) {
    case null:
      return null;
    case SelectedAllProviders():
      return (
        scope: const EveryProviderServers(),
        title: t.serverSelection.auto.title,
        provider: null,
        flag: null,
        auto: true,
      );
    case SelectedBalancer(:final providerId):
      final provider =
          providers.where((p) => p.provider.id == providerId).firstOrNull;
      if (provider == null) return null;
      return (
        scope: ProviderServers(providerId),
        title: t.settings.routing.route.group(provider: provider.provider.name),
        provider: provider.provider.name,
        flag: null,
        auto: true,
      );
    case SelectedServer(:final serverId):
      for (final provider in providers) {
        final server =
            provider.servers.where((s) => s.id == serverId).firstOrNull;
        if (server != null) {
          return (
            scope: ProviderServers(provider.provider.id),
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
    final plan =
        resolved == null
            ? null
            : planRouting(
              groups: [for (final group in routing.groups) group.source],
              scope: resolved.scope,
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
          balancing: resolved?.scope is EveryProviderServers,
          showsPing: false,
          plate: true,
          onPressed: onChange,
        ),
        if (plan != null) ..._sections(context, plan),
      ],
    );
  }

  List<Widget> _sections(BuildContext context, RoutingPlan plan) {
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
                group.group.providerId != null &&
                        !group.group.appliesToAllServers
                    ? labels.scope.provider(provider: group.label ?? '')
                    : labels.scope.all,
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
        RuleOutcome.proxy,
      ])
        if ((plan.rules[outcome] ?? const []).isNotEmpty)
          section(
            switch (outcome) {
              RuleOutcome.reject => preview.block,
              RuleOutcome.direct => preview.direct,
              RuleOutcome.proxy => preview.proxy,
            },
            [
              for (final planned in plan.rules[outcome]!)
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
                      ? colors.accentGreen
                      : colors.accentBlue,
            ),
          ),
        ],
      ),
    ];
  }
}

/// K10 as the home draws it, without what the home does with a pick: the search
/// across every server, Auto across providers, then the providers. A pick only
/// says which server the view reads.
class _ProviderChoice extends ConsumerStatefulWidget {
  const _ProviderChoice({
    required this.current,
    required this.onPicked,
    required this.onOpen,
  });

  final ServerSelection? current;
  final ValueChanged<ServerSelection> onPicked;
  final ValueChanged<ConfigProvider> onOpen;

  @override
  ConsumerState<_ProviderChoice> createState() => _ProviderChoiceState();
}

class _ProviderChoiceState extends ConsumerState<_ProviderChoice> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final providers = ref.watch(configGroupsProvider).value;
    if (providers == null) return const Center(child: GlitchLoader());

    final preferences = ref.watch(preferencesProvider).value;
    final available =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final servers = [for (final entry in providers) ...entry.servers];
    final current = widget.current;
    final searching = _query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: t.serverSelection.search.all,
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (searching)
              for (final server in serversByPing([
                for (final server in servers)
                  if (serverMatchesQuery(server, _query)) server,
              ]))
                _serverRow(server, current, widget.onPicked)
            else ...[
              if (servers.length > 1)
                AutoChoiceRow(
                  title: t.serverSelection.auto.title,
                  caption: t.serverSelection.auto.strategyAllProviders(
                    strategy: autoStrategyText(
                      t,
                      preferences,
                      autoPoolEngine(
                        servers,
                        preferences?.engineMode ?? EngineMode.auto,
                        available: available,
                      ),
                    ),
                  ),
                  pingMilliseconds: bestPingOf(servers),
                  leadWidth: ChoiceRow.trailingSlot,
                  selected: current is SelectedAllProviders,
                  onTap: () => widget.onPicked(const SelectedAllProviders()),
                ),
              for (final entry in providers)
                ProviderChoiceRow(
                  name: providerDisplayName(t, entry.provider),
                  fact: t.serverSelection.serverCount(n: entry.servers.length),
                  pingMilliseconds: bestPingOf(entry.servers),
                  menuItems: const [],
                  selected: switch (current) {
                    SelectedBalancer(:final providerId) =>
                      providerId == entry.provider.id,
                    SelectedServer(:final serverId) => entry.servers.any(
                      (server) => server.id == serverId,
                    ),
                    _ => false,
                  },
                  onOpen: () => widget.onOpen(entry.provider),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

Widget _serverRow(
  SavedServer server,
  ServerSelection? current,
  ValueChanged<ServerSelection> onPicked,
) => ServerChoiceRow(
  name: serverDisplayName(server),
  protocol: server.protocol,
  rawLink: server.rawLink,
  transport: server.transport,
  countryCode: server.countryCode,
  pingMilliseconds: server.lastPingMs,
  selected: current is SelectedServer && current.serverId == server.id,
  onTap: () => onPicked(SelectedServer(server.id)),
);

/// K11 as the home draws it: the search inside the provider, its Auto, then its
/// servers by ping.
class _ServerChoice extends ConsumerStatefulWidget {
  const _ServerChoice({
    required this.providerId,
    required this.current,
    required this.onPicked,
  });

  final int providerId;
  final ServerSelection? current;
  final ValueChanged<ServerSelection> onPicked;

  @override
  ConsumerState<_ServerChoice> createState() => _ServerChoiceState();
}

class _ServerChoiceState extends ConsumerState<_ServerChoice> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final providers = ref.watch(configGroupsProvider).value;
    final entry =
        providers
            ?.where((entry) => entry.provider.id == widget.providerId)
            .firstOrNull;
    if (entry == null) return const Center(child: GlitchLoader());

    final preferences = ref.watch(preferencesProvider).value;
    final available =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final name = providerDisplayName(t, entry.provider);
    final current = widget.current;
    final searching = _query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: t.serverSelection.search.inProvider(provider: name),
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (!searching && entry.servers.length > 1)
              AutoChoiceRow(
                title: t.serverSelection.auto.title,
                caption: t.serverSelection.auto.strategyInProvider(
                  strategy: autoStrategyText(
                    t,
                    preferences,
                    autoPoolEngine(
                      entry.servers,
                      preferences?.engineMode ?? EngineMode.auto,
                      available: available,
                    ),
                  ),
                  provider: name,
                ),
                pingMilliseconds: bestPingOf(entry.servers),
                selected:
                    current is SelectedBalancer &&
                    current.providerId == entry.provider.id,
                onTap:
                    () => widget.onPicked(SelectedBalancer(entry.provider.id)),
              ),
            for (final server in serversByPing([
              for (final server in entry.servers)
                if (!searching || serverMatchesQuery(server, _query)) server,
            ]))
              _serverRow(server, current, widget.onPicked),
          ],
        ),
      ],
    );
  }
}
