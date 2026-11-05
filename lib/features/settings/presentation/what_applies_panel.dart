// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/sources/link_syntax.dart';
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
            title: _serverName(server),
            provider: provider.provider.name,
            flag: server.countryCode,
            auto: false,
          );
        }
      }
      return null;
  }
}

String _serverName(SavedServer server) {
  final name = displayedText(server.name);
  return name.isEmpty
      ? displayedText(hostAndPort(server.host, server.port))
      : name;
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

/// K10 without its search and ping: Auto across providers, then the providers.
class _ProviderChoice extends ConsumerWidget {
  const _ProviderChoice({required this.onPicked, required this.onOpen});

  final ValueChanged<ServerSelection> onPicked;
  final ValueChanged<ConfigProvider> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final providers = ref.watch(configGroupsProvider).value;
    if (providers == null) return const Center(child: GlitchLoader());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.listGap,
      children: [
        _PickRow(
          title: context.t.serverSelection.auto.title,
          lead: GlyphSlot(
            icon: tokens.icons.vpnLock,
            size: 16,
            box: 24,
            color: tokens.colors.fg,
          ),
          onTap: () => onPicked(const SelectedAllProviders()),
        ),
        for (final entry in providers)
          _PickRow(
            title: entry.provider.name,
            trailing: tokens.icons.expand,
            onTap: () => onOpen(entry.provider),
          ),
      ],
    );
  }
}

/// A provider's servers, its Auto first.
class _ServerChoice extends ConsumerWidget {
  const _ServerChoice({required this.providerId, required this.onPicked});

  final int providerId;
  final ValueChanged<ServerSelection> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final providers = ref.watch(configGroupsProvider).value;
    final entry =
        providers?.where((p) => p.provider.id == providerId).firstOrNull;
    if (entry == null) return const Center(child: GlitchLoader());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.listGap,
      children: [
        _PickRow(
          title: context.t.settings.routing.route.group(
            provider: entry.provider.name,
          ),
          lead: GlyphSlot(
            icon: tokens.icons.vpnLock,
            size: 16,
            box: 24,
            color: tokens.colors.fg,
          ),
          onTap: () => onPicked(SelectedBalancer(providerId)),
        ),
        for (final server in entry.servers)
          _PickRow(
            title: _serverName(server),
            lead: CountryFlag.row(countryCode: server.countryCode),
            onTap: () => onPicked(SelectedServer(server.id)),
          ),
      ],
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.title,
    required this.onTap,
    this.lead,
    this.trailing,
  });

  final String title;
  final Widget? lead;
  final IconData? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return GlitchSurface(
      calm: colors.surface,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: SizedBox(
        height: tokens.metrics.listRow,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Row(
            spacing: tokens.metrics.spacingSm,
            children: [
              if (lead case final lead?) lead,
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                ),
              ),
              if (trailing case final glyph?)
                GlyphSlot(
                  icon: glyph,
                  size: 12,
                  box: 32,
                  color: colors.mutedFg,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
