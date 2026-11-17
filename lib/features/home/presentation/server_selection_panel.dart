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
import '../../../data/repositories/server_group.dart';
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

/// A group whose servers the panel is showing.
typedef ChosenGroup = ({GroupKey key, String name});

/// A provider whose subscription details the panel is showing.
typedef ChosenProvider = ({int id, String name});

/// Opens the provider choice: a drawer on the desktop, a sheet on the phone.
/// A group's row opens its servers in the same container, and a pick of a
/// server closes it. [now] is what the dates are counted from, the moment of
/// the call when left out.
Future<void> showServerSelection(BuildContext context, {DateTime? now}) {
  final chosen = ValueNotifier<ChosenGroup?>(null);
  final sharing = ValueNotifier<SavedServer?>(null);
  final detailed = ValueNotifier<ChosenProvider?>(null);
  final moment = now ?? DateTime.now();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([chosen, sharing, detailed]),
    builder: (panelContext) {
      final group = chosen.value;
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
      return GlitchPanelContent(
        title: group?.name ?? title,
        bodyKey: group?.key,
        focusesField: false,
        actions: group == null ? providerChoiceActions(panelContext) : null,
        onRefresh: refresh,
        onBack: group == null ? null : () => chosen.value = null,
        body:
            group == null
                ? ProviderChoiceBody(
                  now: moment,
                  onOpen: (opened) => chosen.value = opened,
                  onDetails: (opened) => detailed.value = opened,
                  onShare: (server) => sharing.value = server,
                  onPicked: () => closeGlitchPanel(panelContext),
                )
                : ServerChoiceBody(
                  group: group.key,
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

/// K10: the search across every server, then Auto across all of them, Favourites
/// and the providers, the one the user picked from last on top.
class ProviderChoiceBody extends ConsumerStatefulWidget {
  const ProviderChoiceBody({
    required this.now,
    required this.onOpen,
    required this.onDetails,
    required this.onShare,
    required this.onPicked,
    super.key,
  });

  final DateTime now;
  final ValueChanged<ChosenGroup> onOpen;
  final ValueChanged<ChosenProvider> onDetails;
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
    final stored = ref.watch(providersByLastUseProvider);

    if (stored case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final loaded = stored.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final groups = {
      for (final group in ref.watch(serverGroupsProvider)) group.key: group,
    };
    final favourites = groups[GroupKey.favourites]!;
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
                    groupKey: ProviderGroupKey(group.provider.id),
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
                    favourites.members.isEmpty
                        ? translations.serverSelection.noFavourites
                        : translations.serverSelection.serverCount(
                          n: favourites.members.length,
                        ),
                pingMilliseconds: bestPingOf(favourites.servers),
                selected: home.choiceIsIn(favourites),
                onTap:
                    favourites.members.isEmpty
                        ? null
                        : () => widget.onOpen((
                          key: favourites.key,
                          name: serverGroupTitle(translations, favourites),
                        )),
              ),
              for (final group in loaded)
                if (groups[ProviderGroupKey(group.provider.id)]
                    case final providerGroup?)
                  _ProviderRow(
                    group: group,
                    subscription: subscriptions[group.provider.id],
                    now: widget.now,
                    selected: home.choiceIsIn(providerGroup),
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
  final ValueChanged<ChosenGroup> onOpen;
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
      onOpen: () => onOpen((key: ProviderGroupKey(provider.id), name: name)),
    );
  }
}

/// K11: a group's head, the search inside it, then its Auto and its servers by
/// ping. A provider's group and Favourites are the same body; the group's kind
/// says whether it has a subscription's summary, whose pool is narrowed to an
/// engine, and whose rows name their provider.
class ServerChoiceBody extends ConsumerStatefulWidget {
  const ServerChoiceBody({
    required this.group,
    required this.now,
    required this.onShare,
    required this.onPicked,
    super.key,
  });

  final GroupKey group;
  final DateTime now;
  final ValueChanged<SavedServer> onShare;
  final VoidCallback onPicked;

  @override
  ConsumerState<ServerChoiceBody> createState() => _ServerChoiceBodyState();
}

class _ServerChoiceBodyState extends ConsumerState<ServerChoiceBody>
    with HeldServerOrder<ServerChoiceBody> {
  String _query = '';

  /// Servers whose star was removed here. A group of references keeps them in
  /// their place, outlined, until the list is left: the rows under a finger do
  /// not jump, and the same star puts the mark back.
  final _unmarkedIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final stored = ref.watch(configGroupsProvider);
    final preferences = ref.watch(preferencesProvider).value;
    final availableEngines =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};

    if (stored case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final group =
        ref
            .watch(serverGroupsProvider)
            .where((candidate) => candidate.key == widget.group)
            .firstOrNull;
    if (stored.value == null || group == null) {
      return const Center(child: GlitchLoader());
    }

    final title = serverGroupTitle(translations, group);
    final provider = group.provider;
    final subscription =
        provider == null
            ? null
            : ref.watch(subscriptionsProvider).value?[provider.id];
    final home = ref.watch(homeControllerProvider);
    final searching = _query.trim().isNotEmpty;
    final members = _membersWithUnmarked(group, stored.value!);
    final memberOf = {for (final member in members) member.server.id: member};
    final servers = rankedByPing(group.key, [
      for (final member in members)
        if (serverMatchesQuery(member.server, _query)) member.server,
    ]);
    final autoSelected = home.selectedGroupAuto == group.key;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        if (!group.kind.hasSubscription)
          ServerListHead(
            serverCount: members.length,
            pingLabel:
                group.kind == ServerGroupKind.favourites
                    ? translations.serverSelection.pingAll
                    : null,
            measuring: groupMeasuring(home, group),
            onMeasurePings: () => measureGroupPings(context, ref, group),
          )
        else if (subscription != null && provider != null)
          SubscriptionSummary(
            subscription: subscription,
            now: widget.now,
            serverCount: group.servers.length,
            measuring: groupMeasuring(home, group),
            onMeasurePings: () => measureGroupPings(context, ref, group),
            refreshing: home.refreshing.contains(provider.id),
            onRefresh: () => refreshProvider(context, ref, provider.id),
            onOpenAccount: _opener(subscription.webPageUrl),
            onOpenSupport: _opener(subscription.supportUrl),
          ),
        GlitchSearchField(
          placeholder: translations.serverSelection.search.inProvider(
            provider: title,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: tokens.metrics.spacing2xs,
                children: [
                  AutoChoiceRow(
                    title: translations.serverSelection.auto.title,
                    caption: translations.serverSelection.auto
                        .strategyInProvider(
                          strategy: autoStrategyText(
                            translations,
                            preferences,
                            autoPoolEngine(
                              group.servers,
                              preferences?.engineMode ?? EngineMode.auto,
                              available: availableEngines,
                            ),
                          ),
                          provider: title,
                        ),
                    pingMilliseconds: bestPingOf(group.servers),
                    trailingWidth:
                        context.shellMode.isDesktop
                            ? ServerRowActions.width(
                              tokens.metrics,
                              dense: false,
                            )
                            : null,
                    selected: autoSelected,
                    onTap:
                        () => _pick(
                          context,
                          ref,
                          widget.onPicked,
                          (controller) => controller.selectGroupAuto(group.key),
                        ),
                  ),
                  if (autoSelected && group.kind.poolsAcrossProviders)
                    LeftOutLine(
                      servers:
                          ref
                              .watch(groupAutoLeftOutProvider(group.key))
                              .servers,
                    ),
                ],
              ),
            for (final server in servers)
              ServerChoiceTile(
                key: ValueKey(server.id),
                server: server,
                groupKey: group.key,
                own: memberOf[server.id]!.owner.kind == ProviderKind.manual,
                providerName:
                    group.kind.namesOwnerOnRows
                        ? providerDisplayName(
                          translations,
                          memberOf[server.id]!.owner,
                        )
                        : null,
                onShare: widget.onShare,
                onPicked: widget.onPicked,
                onUnmarking: () => setState(() => _unmarkedIds.add(server.id)),
              ),
          ],
        ),
      ],
    );
  }

  /// The group's members and the servers unstarred in this list, which a group
  /// of references no longer holds.
  List<GroupMember> _membersWithUnmarked(
    ServerGroup group,
    List<ProviderWithServers> stored,
  ) {
    final held = {for (final member in group.members) member.server.id};
    return [
      ...group.members,
      for (final source in stored)
        for (final server in source.servers)
          if (_unmarkedIds.contains(server.id) && !held.contains(server.id))
            ReferencedMember(server: server, owner: source.provider),
    ];
  }

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => openExternalUrl(url);
}

/// A server of Home's choice with what a phone row carries: the star, and the
/// options a long press opens, which add Rename, Share and Delete for a server
/// the user pasted. [providerName] stands in the protocol's place in a group
/// that names the owner on its rows; [onUnmarking] runs before a favourite's
/// star is pressed. [groupKey] is the list the row stands in: the choice
/// remembers it, and only that list marks the server chosen.
class ServerChoiceTile extends ConsumerStatefulWidget {
  const ServerChoiceTile({
    required this.server,
    required this.groupKey,
    required this.own,
    required this.onShare,
    required this.onPicked,
    this.providerName,
    this.onUnmarking,
    super.key,
  });

  final SavedServer server;
  final GroupKey groupKey;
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
          (home) => home.choosesServerIn(widget.groupKey, server.id),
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
            (controller) => controller.selectServer(
              server.id,
              pickedFrom: pickedFromOf(widget.groupKey),
            ),
          ),
    );
  }
}
