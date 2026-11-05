// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../data/server_display_name.dart';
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
import '../../../core/utils/open_url.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/subscription_tones.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/auto_left_out.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import '../application/server_choice.dart';
import 'choice_rows.dart';
import 'left_out_line.dart';
import 'server_actions.dart';
import 'share_server.dart';
import 'subscription_details_body.dart';
import 'subscription_summary.dart';

/// A provider whose servers the panel is showing.
typedef ChosenProvider = ({int id, String name});

/// Opens the provider choice: a drawer on the desktop, a sheet on the phone.
/// A provider's row opens its servers in the same container, and a pick of a
/// server closes it. [now] is what the dates are counted from, the moment of
/// the call when left out.
Future<void> showServerSelection(BuildContext context, {DateTime? now}) {
  final chosen = ValueNotifier<ChosenProvider?>(null);
  final sharing = ValueNotifier<SavedServer?>(null);
  final detailed = ValueNotifier<ChosenProvider?>(null);
  final moment = now ?? DateTime.now();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([chosen, sharing, detailed]),
    builder: (panelContext) {
      final provider = chosen.value;
      if (detailed.value case final opened?) {
        return GlitchPanelContent(
          title: panelContext.t.subscriptionDetails.title,
          bodyKey: 'details',
          focusesField: false,
          onBack: () => detailed.value = null,
          body: SubscriptionDetailsBody(providerId: opened.id),
        );
      }
      if (sharing.value case final server?) {
        return GlitchPanelContent(
          title: panelContext.t.serverSelection.share,
          bodyKey: 'share',
          focusesField: false,
          onBack: () => sharing.value = null,
          body: ShareServerBody(server: server),
        );
      }
      return GlitchPanelContent(
        title: provider?.name ?? title,
        bodyKey: provider?.id,
        focusesField: false,
        onBack: provider == null ? null : () => chosen.value = null,
        body:
            provider == null
                ? ProviderChoiceBody(
                  now: moment,
                  onOpen: (opened) => chosen.value = opened,
                  onDetails: (opened) => detailed.value = opened,
                  onPicked: () => closeGlitchPanel(panelContext),
                )
                : ServerChoiceBody(
                  providerId: provider.id,
                  now: moment,
                  onShare: (server) => sharing.value = server,
                  onPicked: () => closeGlitchPanel(panelContext),
                ),
      );
    },
  ).whenComplete(() {
    chosen.dispose();
    sharing.dispose();
    detailed.dispose();
  });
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
    required this.onDetails,
    required this.onPicked,
    super.key,
  });

  final DateTime now;
  final ValueChanged<ChosenProvider> onOpen;
  final ValueChanged<ChosenProvider> onDetails;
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
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final serverCount = loaded.fold(
      0,
      (sum, group) => sum + group.servers.length,
    );
    final searching = _query.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: translations.serverSelection.search.all,
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (searching)
              for (final group in loaded)
                for (final server in serversByPing([
                  for (final server in group.servers)
                    if (serverMatchesQuery(server, _query)) server,
                ]))
                  ServerChoiceRow(
                    name: serverDisplayName(server),
                    protocol: server.protocol,
                    rawLink: server.rawLink,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.metrics.spacing2xs,
                  children: [
                    AutoChoiceRow(
                      title: translations.serverSelection.auto.title,
                      caption: translations.serverSelection.auto
                          .strategyAllProviders(
                            strategy: autoStrategyText(
                              translations,
                              preferences,
                              autoPoolEngine(
                                allServers(loaded),
                                preferences?.engineMode ?? EngineMode.auto,
                                available: availableEngines,
                              ),
                            ),
                          ),
                      pingMilliseconds: bestPingOf(allServers(loaded)),
                      leadWidth: ChoiceRow.trailingSlot,
                      selected: home.selectedAllProviders,
                      onTap:
                          () => _pick(
                            context,
                            ref,
                            widget.onPicked,
                            (controller) => controller.selectAllProviders(),
                          ),
                    ),
                    if (home.selectedAllProviders)
                      LeftOutLine(
                        servers: ref.watch(autoLeftOutProvider).servers,
                      ),
                  ],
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
                  onDetails: widget.onDetails,
                  onRename: () => _rename(group.provider.id),
                  onRenamed: (name) => _commitRename(group.provider.id, name),
                  onRenameCancelled: () => _rename(null),
                  onDelete:
                      (name) =>
                          deleteProvider(context, ref, group.provider, name),
                ),
            ],
          ],
        ),
      ],
    );
  }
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
    required this.onDetails,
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
  final ValueChanged<ChosenProvider> onDetails;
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
      onDetails: () => onDetails((id: provider.id, name: name)),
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
        : displayedText(provider.name);

/// K11: a provider's subscription summary, the search inside it, then Auto and
/// the servers by ping.
class ServerChoiceBody extends ConsumerStatefulWidget {
  const ServerChoiceBody({
    required this.providerId,
    required this.now,
    required this.onShare,
    required this.onPicked,
    super.key,
  });

  final int providerId;
  final DateTime now;
  final ValueChanged<SavedServer> onShare;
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
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};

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
            serverCount: group.servers.length,
            measuring: home.pinging.contains(provider.id),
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
          spacing: tokens.metrics.listGap,
          children: [
            if (!searching && group.servers.length > 1)
              AutoChoiceRow(
                title: translations.serverSelection.auto.title,
                caption: translations.serverSelection.auto.strategyInProvider(
                  strategy: autoStrategyText(
                    translations,
                    preferences,
                    autoPoolEngine(
                      group.servers,
                      preferences?.engineMode ?? EngineMode.auto,
                      available: availableEngines,
                    ),
                  ),
                  provider: name,
                ),
                pingMilliseconds: bestPingOf(group.servers),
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
                name: serverDisplayName(server),
                protocol: server.protocol,
                rawLink: server.rawLink,
                transport: server.transport,
                countryCode: server.countryCode,
                pingMilliseconds: server.lastPingMs,
                selected: home.selectedServerId == server.id,
                menuItems:
                    mine
                        ? ownServerMenu(
                          context,
                          onRename: () => _rename(server.id),
                          onShare: () => widget.onShare(server),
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
