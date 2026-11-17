// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../data/server_display_name.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/provider_fact_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/utils/open_url.dart';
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
import '../../../data/server_choice.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/server_row_actions.dart';
import 'every_provider_actions.dart';
import 'left_out_line.dart';
import 'held_server_order.dart';
import 'server_actions.dart';
import 'share_server.dart';
import 'subscription_details_body.dart';
import 'server_list_head.dart';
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
  final favouritesOpen = ValueNotifier<bool>(false);
  final moment = now ?? DateTime.now();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([chosen, sharing, detailed, favouritesOpen]),
    builder: (panelContext) {
      final provider = chosen.value;
      Future<void> refresh() => refreshEverySubscription(
        panelContext,
        ProviderScope.containerOf(
          panelContext,
        ).read(homeControllerProvider.notifier),
      );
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
      if (favouritesOpen.value) {
        return GlitchPanelContent(
          title: panelContext.t.serverSelection.favourites,
          bodyKey: 'favourites',
          focusesField: false,
          onRefresh: refresh,
          onBack: () => favouritesOpen.value = false,
          body: FavouritesChoiceBody(
            onShare: (server) => sharing.value = server,
            onPicked: () => closeGlitchPanel(panelContext),
          ),
        );
      }
      return GlitchPanelContent(
        title: provider?.name ?? title,
        bodyKey: provider?.id,
        focusesField: false,
        actions: provider == null ? providerChoiceActions(panelContext) : null,
        onRefresh: refresh,
        onBack: provider == null ? null : () => chosen.value = null,
        body:
            provider == null
                ? ProviderChoiceBody(
                  now: moment,
                  onOpen: (opened) => chosen.value = opened,
                  onDetails: (opened) => detailed.value = opened,
                  onOpenFavourites: () => favouritesOpen.value = true,
                  onShare: (server) => sharing.value = server,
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
    favouritesOpen.dispose();
  });
}

/// The provider choice's buttons over every provider, in the container's
/// header; on the phone they stand far enough apart that their hit areas meet.
Widget providerChoiceActions(BuildContext context) {
  final metrics = context.tokens.metrics;
  return EveryProviderActions(
    spacing:
        context.shellMode.isDesktop ? metrics.spacingXs : metrics.spacingMd,
  );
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
    required this.onOpenFavourites,
    required this.onShare,
    required this.onPicked,
    super.key,
  });

  final DateTime now;
  final ValueChanged<ChosenProvider> onOpen;
  final ValueChanged<ChosenProvider> onDetails;
  final VoidCallback onOpenFavourites;
  final ValueChanged<SavedServer> onShare;
  final VoidCallback onPicked;

  @override
  ConsumerState<ProviderChoiceBody> createState() => _ProviderChoiceBodyState();
}

class _ProviderChoiceBodyState extends ConsumerState<ProviderChoiceBody>
    with HeldServerOrder<ProviderChoiceBody> {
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
    final favourites = ref.watch(favouriteServersProvider).servers;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: translations.serverSelection.search.all,
          onChanged:
              (query) => setState(() {
                _query = query;
                releaseHeldOrder();
              }),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (searching)
              for (final group in loaded)
                for (final server in rankedByPing(group.provider.id, [
                  for (final server in group.servers)
                    if (serverMatchesQuery(server, _query)) server,
                ]))
                  ServerChoiceTile(
                    key: ValueKey(server.id),
                    server: server,
                    own: group.provider.kind == ProviderKind.manual,
                    onShare: widget.onShare,
                    onPicked: widget.onPicked,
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
              FavouritesChoiceRow(
                title: translations.serverSelection.favourites,
                caption:
                    favourites.isEmpty
                        ? translations.serverSelection.noFavourites
                        : translations.serverSelection.serverCount(
                          n: favourites.length,
                        ),
                pingMilliseconds: bestPingOf(favourites),
                onTap: favourites.isEmpty ? null : widget.onOpenFavourites,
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
    final fact = providerFactText(
      translations,
      group: group,
      subscription: subscription,
      now: now,
    );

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
}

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

class _ServerChoiceBodyState extends ConsumerState<ServerChoiceBody>
    with HeldServerOrder<ServerChoiceBody> {
  String _query = '';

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
    final servers = rankedByPing(provider.id, [
      for (final server in group.servers)
        if (serverMatchesQuery(server, _query)) server,
    ]);
    final mine = provider.kind == ProviderKind.manual;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        if (mine)
          ServerListHead(
            serverCount: group.servers.length,
            measuring: home.pinging.contains(provider.id),
            onMeasurePings:
                () => measureProviderPings(context, ref, provider.id),
          )
        else if (subscription != null)
          SubscriptionSummary(
            subscription: subscription,
            now: widget.now,
            serverCount: group.servers.length,
            measuring: home.pinging.contains(provider.id),
            onMeasurePings:
                () => measureProviderPings(context, ref, provider.id),
            refreshing: home.refreshing.contains(provider.id),
            onRefresh: () => refreshProvider(context, ref, provider.id),
            onOpenAccount: _opener(subscription.webPageUrl),
            onOpenSupport: _opener(subscription.supportUrl),
          ),
        GlitchSearchField(
          placeholder: translations.serverSelection.search.inProvider(
            provider: name,
          ),
          onChanged:
              (query) => setState(() {
                _query = query;
                releaseHeldOrder();
              }),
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
                trailingWidth:
                    context.shellMode.isDesktop
                        ? ServerRowActions.width(tokens.metrics, dense: false)
                        : null,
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
              ServerChoiceTile(
                key: ValueKey(server.id),
                server: server,
                own: mine,
                onShare: widget.onShare,
                onPicked: widget.onPicked,
              ),
          ],
        ),
      ],
    );
  }

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => openExternalUrl(url);
}

/// K11's Favourites: the favourites of every provider by ping, each with its
/// provider in the protocol line's place. A star removed here leaves the row in
/// its place, outlined, until the list is left, so the rows under a finger do
/// not jump and the same star puts the mark back.
class FavouritesChoiceBody extends ConsumerStatefulWidget {
  const FavouritesChoiceBody({
    required this.onShare,
    required this.onPicked,
    super.key,
  });

  final ValueChanged<SavedServer> onShare;
  final VoidCallback onPicked;

  @override
  ConsumerState<FavouritesChoiceBody> createState() =>
      _FavouritesChoiceBodyState();
}

class _FavouritesChoiceBodyState extends ConsumerState<FavouritesChoiceBody>
    with
        FavouritesPing<FavouritesChoiceBody>,
        HeldServerOrder<FavouritesChoiceBody> {
  String _query = '';
  final _keptFavouriteIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups = ref.watch(configGroupsProvider);

    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final loaded = groups.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final home = ref.watch(homeControllerProvider);
    final entries = [
      for (final group in loaded)
        for (final server in group.servers)
          if (server.favourite || _keptFavouriteIds.contains(server.id))
            (server: server, group: group),
    ];
    final shown = rankedByPing(null, [
      for (final entry in entries)
        if (serverMatchesQuery(entry.server, _query)) entry.server,
    ]);
    final groupOf = {for (final entry in entries) entry.server.id: entry.group};
    final servers = [for (final entry in entries) entry.server];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        ServerListHead(
          serverCount: entries.length,
          pingLabel: translations.serverSelection.pingAll,
          measuring: measuringFavourites(home, servers),
          onMeasurePings: () => pingFavourites(servers),
        ),
        GlitchSearchField(
          placeholder: translations.serverSelection.search.inProvider(
            provider: translations.serverSelection.favourites,
          ),
          onChanged:
              (query) => setState(() {
                _query = query;
                releaseHeldOrder();
              }),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            for (final server in shown)
              ServerChoiceTile(
                key: ValueKey(server.id),
                server: server,
                own: groupOf[server.id]!.provider.kind == ProviderKind.manual,
                providerName: providerDisplayName(
                  translations,
                  groupOf[server.id]!.provider,
                ),
                onShare: widget.onShare,
                onPicked: widget.onPicked,
                onUnmarking:
                    () => setState(() => _keptFavouriteIds.add(server.id)),
              ),
          ],
        ),
      ],
    );
  }
}

/// A server of Home's choice with what a phone row carries: the star, and the
/// options a long press opens, which add Rename, Share and Delete for a server
/// the user pasted. [providerName] stands in the protocol's place in Favourites;
/// [onUnmarking] runs before a favourite's star is pressed.
class ServerChoiceTile extends ConsumerStatefulWidget {
  const ServerChoiceTile({
    required this.server,
    required this.own,
    required this.onShare,
    required this.onPicked,
    this.providerName,
    this.onUnmarking,
    super.key,
  });

  final SavedServer server;
  final bool own;
  final String? providerName;
  final ValueChanged<SavedServer> onShare;
  final VoidCallback onPicked;
  final VoidCallback? onUnmarking;

  @override
  ConsumerState<ServerChoiceTile> createState() => _ServerChoiceTileState();
}

class _ServerChoiceTileState extends ConsumerState<ServerChoiceTile> {
  bool _renaming = false;

  void _rename(bool renaming) => setState(() => _renaming = renaming);

  @override
  Widget build(BuildContext context) {
    final server = widget.server;
    final own = widget.own;
    void toggleFavourite() => toggleServerFavourite(
      context,
      ref,
      server,
      onUnmarking: widget.onUnmarking,
    );

    return ServerChoiceRow(
      name: serverDisplayName(server),
      protocol: server.protocol,
      rawLink: server.rawLink,
      transport: server.transport,
      countryCode: server.countryCode,
      provider: widget.providerName,
      pingMilliseconds: server.lastPingMs,
      pinging: ref.watch(
        homeControllerProvider.select(
          (home) => home.pingingServers.contains(server.id),
        ),
      ),
      selected: ref.watch(
        homeControllerProvider.select(
          (home) => home.selectedServerId == server.id,
        ),
      ),
      favourite: (on: server.favourite, onToggle: toggleFavourite),
      desktop: context.shellMode.isDesktop,
      menuItems: serverMenu(
        context,
        favourite: server.favourite,
        onToggleFavourite: toggleFavourite,
        onCheckPing: () => measureServerPing(context, ref, server),
        onRename: own ? () => _rename(true) : null,
        onShare: own ? () => widget.onShare(server) : null,
        onDelete: own ? () => deleteServer(context, ref, server) : null,
      ),
      renaming: _renaming,
      onRenamed: (renamed) {
        _rename(false);
        renameServer(context, ref, server.id, renamed);
      },
      onRenameCancelled: () => _rename(false),
      onTap:
          () => _pick(
            context,
            ref,
            widget.onPicked,
            (controller) => controller.selectServer(server.id),
          ),
    );
  }
}
