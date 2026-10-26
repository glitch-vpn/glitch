// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import '../application/server_choice.dart';
import 'choice_rows.dart';
import 'server_actions.dart';
import 'subscription_summary.dart';

/// A provider whose servers the panel is showing.
typedef ChosenProvider = ({int id, String name});

/// Opens the provider choice: a drawer on the desktop, a sheet on the phone.
/// A provider's row opens its servers in the same container, and a pick of a
/// server closes it. [now] is what the dates are counted from, the moment of
/// the call when left out.
Future<void> showServerSelection(BuildContext context, {DateTime? now}) {
  final chosen = ValueNotifier<ChosenProvider?>(null);
  final moment = now ?? DateTime.now();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: chosen,
    builder: (panelContext) {
      final provider = chosen.value;
      return GlitchPanelContent(
        title: provider?.name ?? title,
        bodyKey: provider?.id,
        onBack: provider == null ? null : () => chosen.value = null,
        body:
            provider == null
                ? ProviderChoiceBody(
                  now: moment,
                  onOpen: (opened) => chosen.value = opened,
                  onPicked: () => closeGlitchPanel(panelContext),
                )
                : ServerChoiceBody(
                  providerId: provider.id,
                  now: moment,
                  onPicked: () => closeGlitchPanel(panelContext),
                ),
      );
    },
  ).whenComplete(chosen.dispose);
}

/// Closes the panel on a pick and lets the selection go on behind it: a
/// failure is toasted from the shell, which outlives the panel.
Future<void> _pick(
  BuildContext context,
  WidgetRef ref,
  VoidCallback onPicked,
  Future<Result<void, ConnectFailure>> Function(HomeController controller)
  select,
) async {
  final report = connectFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  onPicked();
  report(await select(controller));
}

/// K10: the search across every server, then the providers, the one the user
/// picked from last on top.
class ProviderChoiceBody extends ConsumerStatefulWidget {
  const ProviderChoiceBody({
    required this.now,
    required this.onOpen,
    required this.onPicked,
    super.key,
  });

  final DateTime now;
  final ValueChanged<ChosenProvider> onOpen;
  final VoidCallback onPicked;

  @override
  ConsumerState<ProviderChoiceBody> createState() => _ProviderChoiceBodyState();
}

class _ProviderChoiceBodyState extends ConsumerState<ProviderChoiceBody> {
  String _query = '';
  int? _renamingProviderId;

  void _rename(int? providerId) =>
      setState(() => _renamingProviderId = providerId);

  Future<void> _commitRename(int providerId, String name) {
    _rename(null);
    return renameProvider(context, ref, providerId, name);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups = ref.watch(providersByLastUseProvider);

    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final loaded = groups.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final available = ref.watch(availableEnginesProvider).value ?? const {};
    final preferences = ref.watch(preferencesProvider).value;
    final serverCount = loaded.fold(
      0,
      (sum, group) => sum + group.servers.length,
    );
    final searching = _query.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        GlitchSearchField(
          placeholder: translations.serverSelection.search.all(n: serverCount),
          onChanged: (query) => setState(() => _query = query),
        ),
        if (searching)
          for (final group in loaded)
            for (final server in serversByPing([
              for (final server in group.servers)
                if (serverMatchesQuery(server, _query)) server,
            ]))
              ServerChoiceRow(
                name: server.name,
                protocol: server.protocol,
                transport: server.transport,
                countryCode: server.countryCode,
                pingMilliseconds: server.lastPingMs,
                selected: home.selectedServerId == server.id,
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectServer(server.id),
                    ),
              )
        else ...[
          if (serverCount > 1)
            AutoChoiceRow(
              title: translations.serverSelection.auto.title,
              caption: translations.serverSelection.auto.allServers,
              pingMilliseconds: bestPingOf(allServers(loaded)),
              leadWidth: ChoiceRow.trailingSlot,
              menuItems: balancerStrategyMenu(
                context,
                engine: strategyEngine(
                  const SelectedAllProviders(),
                  loaded,
                  available: available,
                  mode: preferences?.engineMode ?? EngineMode.auto,
                ),
                current: preferences?.allProvidersBalancerStrategy,
                onChosen:
                    (strategy) => ref
                        .read(settingsRepositoryProvider)
                        .setAllProvidersBalancerStrategy(strategy),
              ),
              selected: home.selectedAllProviders,
              onTap:
                  () => _pick(
                    context,
                    ref,
                    widget.onPicked,
                    (controller) => controller.selectAllProviders(),
                  ),
            ),
          for (final group in loaded)
            _ProviderRow(
              group: group,
              subscription: subscriptions[group.provider.id],
              now: widget.now,
              selected:
                  home.selectedBalancerProviderId == group.provider.id ||
                  group.servers.any(
                    (server) => server.id == home.selectedServerId,
                  ),
              renaming: _renamingProviderId == group.provider.id,
              onOpen: widget.onOpen,
              onRename: () => _rename(group.provider.id),
              onRenamed: (name) => _commitRename(group.provider.id, name),
              onRenameCancelled: () => _rename(null),
              onDelete:
                  (name) => deleteProvider(context, ref, group.provider, name),
            ),
        ],
      ],
    );
  }
}

/// The engine a connect of [selection] runs on, null when nothing of it parses
/// or no engine carries it.
VpnEngine? strategyEngine(
  ServerSelection selection,
  List<ProviderWithServers> groups, {
  required Set<VpnEngine> available,
  required EngineMode mode,
}) {
  final pool = connectPoolFor(selection, groups);
  if (pool == null) return null;
  return poolEngine(
    [for (final pooled in pool.servers) pooled.parsed],
    available,
    mode,
  );
}

/// The strategies of an Auto row: the engine's own, then what [engine] accepts,
/// since the core reports a different set per engine and rejects a name it does
/// not know. [current] is the strategy in force; [onChosen] writes the pick.
List<GlitchMenuItem> balancerStrategyMenu(
  BuildContext context, {
  required VpnEngine? engine,
  required String? current,
  required Future<Result<void, RepositoryFailure>> Function(String? strategy)
  onChosen,
}) {
  final translations = context.t;
  final strategies = <String?>[
    null,
    if (engine != null) ...balancerStrategiesFor(engine),
  ];

  return [
    for (final strategy in strategies)
      GlitchMenuItem(
        label: balancerStrategyText(strategy, translations),
        checked: current == strategy,
        onSelected: () async {
          final report = repositoryFailureReporter(context);
          report(await onChosen(strategy));
        },
      ),
  ];
}

/// K10's provider row: its menu, its name over the one fact worth knowing and
/// the best ping of its servers.
class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.group,
    required this.subscription,
    required this.now,
    required this.selected,
    required this.renaming,
    required this.onOpen,
    required this.onRename,
    required this.onRenamed,
    required this.onRenameCancelled,
    required this.onDelete,
  });

  final ProviderWithServers group;
  final SubscriptionWithProvider? subscription;
  final DateTime now;
  final bool selected;
  final bool renaming;
  final ValueChanged<ChosenProvider> onOpen;
  final VoidCallback onRename;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final fact = _fact(translations);

    final menu = providerMenu(
      context,
      provider: provider,
      subscription: subscription,
      name: name,
      onRename: onRename,
      onDelete: () => onDelete(name),
    );

    return ProviderChoiceRow(
      name: name,
      fact: fact.text,
      factColor: deadlineToneColor(tokens.colors, fact.tone),
      pingMilliseconds: bestPingOf(group.servers),
      menuItems: menu,
      selected: selected,
      renaming: renaming,
      onRenamed: onRenamed,
      onRenameCancelled: onRenameCancelled,
      onOpen: () => onOpen((id: provider.id, name: name)),
    );
  }

  /// K10's one fact, in the words and the tone of its rung.
  ({String text, DeadlineTone tone}) _fact(Translations translations) {
    final labels = translations.serverSelection;

    return switch (providerFact(
      expiresAt: subscription?.expiresAt,
      now: now,
      usage: usageOf(subscription),
    )) {
      ProviderTrafficEnded() => (
        text: labels.meta.trafficEnded,
        tone: DeadlineTone.danger,
      ),
      ProviderExpiry(:final deadline) => (
        text: translations.subscription.expiresIn(n: deadline.days),
        tone: deadline.tone,
      ),
      ProviderTraffic(:final usage, :final tone) => (
        text: _traffic(translations, usage),
        tone: switch (tone) {
          UsageTone.nearlySpent => DeadlineTone.warning,
          UsageTone.calm || UsageTone.spent => DeadlineTone.calm,
        },
      ),
      ProviderServerCount() => (
        text: labels.serverCount(n: group.servers.length),
        tone: DeadlineTone.calm,
      ),
    };
  }

  String _traffic(Translations translations, SubscriptionUsage usage) {
    final figures = formatBytesAgainst(
      usage.used,
      usage.total!,
      translations.notification.units,
    );
    return translations.serverSelection.meta.traffic(
      used: figures.used,
      limit: figures.limit,
      unit: figures.unit,
    );
  }
}

/// The name a provider is shown under: the manual group's default name is the
/// words the design draws, and a name the user chose stays theirs.
String providerDisplayName(
  Translations translations,
  ConfigProvider provider,
) =>
    provider.kind == ProviderKind.manual &&
            provider.name == manualProviderDefaultName
        ? translations.serverSelection.myOwnServers
        : provider.name;

/// K11: a provider's subscription summary, the search inside it, then Auto and
/// the servers by ping.
class ServerChoiceBody extends ConsumerStatefulWidget {
  const ServerChoiceBody({
    required this.providerId,
    required this.now,
    required this.onPicked,
    super.key,
  });

  final int providerId;
  final DateTime now;
  final VoidCallback onPicked;

  @override
  ConsumerState<ServerChoiceBody> createState() => _ServerChoiceBodyState();
}

class _ServerChoiceBodyState extends ConsumerState<ServerChoiceBody> {
  String _query = '';
  int? _renamingServerId;

  void _rename(int? serverId) => setState(() => _renamingServerId = serverId);

  Future<void> _commitRename(int serverId, String name) {
    _rename(null);
    return renameServer(context, ref, serverId, name);
  }

  Future<void> _measure(int providerId) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(homeControllerProvider.notifier);
    report(await controller.measurePings(providerId));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups = ref.watch(configGroupsProvider);

    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final group =
        groups.value
            ?.where((candidate) => candidate.provider.id == widget.providerId)
            .firstOrNull;
    if (group == null) return const Center(child: GlitchLoader());

    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final subscription = ref.watch(subscriptionsProvider).value?[provider.id];
    final home = ref.watch(homeControllerProvider);
    final available = ref.watch(availableEnginesProvider).value ?? const {};
    final preferences = ref.watch(preferencesProvider).value;
    final searching = _query.trim().isNotEmpty;
    final servers = serversByPing([
      for (final server in group.servers)
        if (serverMatchesQuery(server, _query)) server,
    ]);
    final mine = provider.kind == ProviderKind.manual;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        if (!mine && subscription != null)
          SubscriptionSummary(
            subscription: subscription,
            now: widget.now,
            refreshing: home.refreshing.contains(provider.id),
            measuring: home.pinging.contains(provider.id),
            onRefresh: () => refreshProvider(context, ref, provider.id),
            onMeasurePings: () => _measure(provider.id),
            onOpenAccount: _opener(subscription.webPageUrl),
            onOpenSupport: _opener(subscription.supportUrl),
          ),
        GlitchSearchField(
          placeholder: translations.serverSelection.search.inProvider(
            provider: name,
          ),
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.spacingXs,
          children: [
            if (!searching && group.servers.length > 1)
              AutoChoiceRow(
                title: translations.serverSelection.auto.title,
                caption: translations.serverSelection.auto.inProvider(
                  provider: name,
                ),
                pingMilliseconds: bestPingOf(group.servers),
                menuItems: balancerStrategyMenu(
                  context,
                  engine: strategyEngine(
                    SelectedBalancer(provider.id),
                    [group],
                    available: available,
                    mode: preferences?.engineMode ?? EngineMode.auto,
                  ),
                  current: provider.balancerStrategy,
                  onChosen:
                      (strategy) => ref
                          .read(configRepositoryProvider)
                          .setBalancerStrategy(provider.id, strategy),
                ),
                selected: home.selectedBalancerProviderId == provider.id,
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectBalancer(provider.id),
                    ),
              ),
            for (final server in servers)
              ServerChoiceRow(
                name: server.name,
                protocol: server.protocol,
                transport: server.transport,
                countryCode: server.countryCode,
                pingMilliseconds: server.lastPingMs,
                selected: home.selectedServerId == server.id,
                menuItems:
                    mine
                        ? ownServerMenu(
                          context,
                          onRename: () => _rename(server.id),
                          onDelete: () => deleteServer(context, ref, server),
                        )
                        : const [],
                renaming: _renamingServerId == server.id,
                onRenamed: (renamed) => _commitRename(server.id, renamed),
                onRenameCancelled: () => _rename(null),
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectServer(server.id),
                    ),
              ),
          ],
        ),
      ],
    );
  }

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => openExternalUrl(url);
}
