// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../../core/ui/own_route.dart';
import '../../../data/server_display_name.dart';
import '../../../core/l10n/provider_fact_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/subscription_details.dart';
import 'connect_press.dart';
import '../application/live_node.dart';
import '../application/send_to_tv_flow.dart' show SendChoice;
import '../application/send_to_tv_from_options.dart';
import '../../../data/server_choice.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/server_row_actions.dart';
import 'edit_config_panel.dart';
import 'every_provider_actions.dart';
import 'group_focus.dart';
import 'held_server_order.dart';
import 'no_servers_notice.dart';
import 'ping_all_button.dart';
import 'server_actions.dart';
import 'send_to_tv_from_options.dart';
import 'send_to_tv_step.dart' show serverSendChoice, subscriptionSendChoice;
import 'share_server.dart';
import 'subscription_details_body.dart';
import 'server_list_head.dart';
import 'subscription_summary.dart';

/// A group whose servers the panel is showing.
typedef ChosenGroup = ({GroupKey key, String name, ServerGroupKind kind});

/// A provider whose subscription details the panel is showing.
typedef ChosenProvider = ({int id, String name});

/// Opens the provider choice: a drawer on the desktop, a sheet on the phone.
/// A group's row opens its servers in the same container, and a pick of a
/// server closes it.
Future<void> showServerSelection(BuildContext context) {
  final chosen = ValueNotifier<ChosenGroup?>(null);
  ProviderSubscription<SubscriptionWithProvider?>? subscription;
  final allSearch = ServerChoiceSearch();
  var groupSearch = ServerChoiceSearch();
  final sharing = ValueNotifier<SavedServer?>(null);
  final editing = OpenEditConfig();
  final detailed = ValueNotifier<ChosenProvider?>(null);
  final sendingToTv = _OpenSendToTv();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([
      chosen,
      sharing,
      editing,
      detailed,
      sendingToTv,
    ]),
    builder: (panelContext) {
      final group = chosen.value;
      Future<void> refresh() async {
        final container = ProviderScope.containerOf(
          panelContext,
          listen: false,
        );
        if (group == null) {
          await refreshEverySubscription(
            panelContext,
            container.read(homeControllerProvider.notifier),
          );
          return;
        }
        final groups =
            container.read(serverGroupsProvider(open: group.key)).value;
        final listed = groupIn(groups ?? const [], group.key);
        if (listed == null || !listed.kind.hasSubscription) return;
        await refreshProvider(
          panelContext,
          listed.provider!.id,
          toastsFetchFailure: !isEmptySubscription(listed),
        );
      }

      if (detailed.value case final opened?) {
        return GlitchPanelContent(
          title: panelContext.t.subscriptionDetails.title,
          bodyKey: 'details',
          focusesField: false,
          onBack: () => detailed.value = null,
          holdsChoice: false,
          body: SubscriptionDetailsBody(providerId: opened.id),
        );
      }
      if (sendingToTv.options case final options?) {
        return sendToTvFromOptionsContent(
          panelContext,
          options,
          onClose: () => closeOwnRoute(panelContext),
          onBack: sendingToTv.leave,
        );
      }
      if (editing.session case final session?) {
        return editConfigPanelContent(
          panelContext,
          session,
          onBack: editing.leave,
        );
      }
      if (sharing.value case final server?) {
        return GlitchPanelContent(
          title: panelContext.t.serverSelection.share,
          bodyKey: 'share',
          focusesField: false,
          onBack: () => sharing.value = null,
          holdsChoice: false,
          body: ShareServerBody(server: server),
        );
      }
      return GlitchPanelContent.slivers(
        title: group?.name ?? title,
        bodyKey: group?.key,
        focusesField: false,
        actions: group == null ? providerChoiceActions(panelContext) : null,
        onRefresh: group == null || group.kind.hasSubscription ? refresh : null,
        onBack:
            group == null
                ? null
                : () {
                  subscription?.close();
                  chosen.value = null;
                },
        holdsChoice: false,
        slivers: [
          group == null
              ? ProviderChoiceBody(
                search: allSearch,
                onOpen: (opened) {
                  groupSearch = ServerChoiceSearch();
                  chosen.value = opened;
                  if (!opened.kind.hasSubscription) return;
                  final key = opened.key as ProviderGroupKey;
                  subscription = ProviderScope.containerOf(
                    panelContext,
                    listen: false,
                  ).listen(openSubscriptionProvider(key.providerId), (_, row) {
                    if (row == null) return;
                    chosen.value = (
                      key: ProviderGroupKey(row.providerId),
                      kind: opened.kind,
                      name: displayedText(row.providerName),
                    );
                  });
                },
                onDetails: (opened) => detailed.value = opened,
                onShare: (server) => sharing.value = server,
                onEditConfig: editing.open,
                onSendToTv:
                    (choice) => sendingToTv.open(
                      newSendToTvFromOptions(panelContext, choice),
                    ),
                onPicked: () => closeOwnRoute(panelContext),
              )
              : ServerChoiceBody(
                group: group.key,
                search: groupSearch,
                onShare: (server) => sharing.value = server,
                onEditConfig: editing.open,
                onSendToTv:
                    (choice) => sendingToTv.open(
                      newSendToTvFromOptions(panelContext, choice),
                    ),
                onPicked: () => closeOwnRoute(panelContext),
              ),
        ],
      );
    },
    onClosed: sendingToTv.close,
    onGone: () {
      subscription?.close();
      chosen.dispose();
      sharing.dispose();
      editing.dispose();
      detailed.dispose();
      sendingToTv.dispose();
    },
  );
}

/// The Send to TV step the panel shows in place of its list, opened from a
/// config's options. A step that was left stays alive until the panel is gone,
/// since its fields are on screen while the panel changes back.
class _OpenSendToTv extends ChangeNotifier {
  SendToTvFromOptions? _options;
  final List<SendToTvFromOptions> _retired = [];

  SendToTvFromOptions? get options => _options;

  void open(SendToTvFromOptions options) {
    _options = options..addListener(notifyListeners);
    notifyListeners();
  }

  /// The picker is closing: the link ends now, and what the fading content
  /// shows stays as it is, so it does not swap back to the list.
  void close() {
    if (_options case final options?) unawaited(options.leave());
  }

  /// ← to the list: the link closes.
  void leave() {
    final options = _options;
    if (options == null) return;
    _options = null;
    options.removeListener(notifyListeners);
    unawaited(options.leave());
    _retired.add(options);
    notifyListeners();
  }

  @override
  void dispose() {
    _options?.dispose();
    for (final retired in _retired) {
      retired.dispose();
    }
    super.dispose();
  }
}

/// The provider choice's buttons over every provider, in the container's
/// header; on the phone they stand far enough apart that their hit areas meet.
Widget providerChoiceActions(BuildContext context) {
  final metrics = context.tokens.metrics;
  return EveryProviderActions(
    spacing:
        context.shellMode.isDesktopScope
            ? metrics.spacingXs
            : metrics.spacingMd,
  );
}

bool _searchMatchedNothing(String query, List<Object> matches) =>
    queryWords(query).isNotEmpty && matches.isEmpty;

/// The panel keeps each list's search while another step replaces its body.
class ServerChoiceSearch {
  String query = '';

  Widget field({
    required String placeholder,
    required VoidCallback onChanged,
    GlitchSearchController? controller,
  }) => GlitchSearchField(
    initialText: query,
    controller: controller,
    placeholder: placeholder,
    onChanged: (text) {
      query = text;
      onChanged();
    },
  );
}

/// K10: the search across every server, then Auto across all of them, Favourites
/// and the providers, the one the user picked from last on top.
class ProviderChoiceBody extends ConsumerStatefulWidget {
  const ProviderChoiceBody({
    this.search,
    required this.onOpen,
    required this.onDetails,
    required this.onShare,
    required this.onSendToTv,
    required this.onPicked,
    this.onEditConfig,
    super.key,
  });

  final ServerChoiceSearch? search;
  final ValueChanged<ChosenGroup> onOpen;
  final ValueChanged<ChosenProvider> onDetails;
  final ValueChanged<SavedServer> onShare;
  final ValueChanged<SendChoice> onSendToTv;
  final VoidCallback onPicked;
  final ValueChanged<SavedServer>? onEditConfig;

  @override
  ConsumerState<ProviderChoiceBody> createState() => _ProviderChoiceBodyState();
}

class _ProviderChoiceBodyState extends ConsumerState<ProviderChoiceBody>
    with HeldServerOrder<ProviderChoiceBody>, GroupFocus<ProviderChoiceBody> {
  late final _search = widget.search ?? ServerChoiceSearch();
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
    final stored = ref.watch(serverGroupsProvider(byLastUse: true));
    final loaded = stored.value;

    if (stored case AsyncValue(:final error?)) {
      return SliverToBoxAdapter(child: StoreFailureCard(error: error));
    }
    if (loaded == null) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    final hasServers = anyServers(loaded);
    if (!hasServers && _search.query.isNotEmpty) {
      _search.query = '';
      rankAnew();
    }
    final providerGroups = [
      for (final group in loaded)
        if (group.provider != null) group,
    ];
    final searching = queryWords(_search.query).isNotEmpty;
    final (ranked: found, :groupOf) =
        searching
            ? serversMatchingEverywhere(loaded, _search.query, rankedByPing)
            : (
              ranked: const <SavedServer>[],
              groupOf: const <int, ServerGroup>{},
            );
    // The provider rows, their pings and what Auto leaves out are discarded
    // while a search is showing, so a keystroke does not build them.
    final providers =
        searching ? null : _providerList(context, ref, loaded, providerGroups);

    return SliverMainAxisGroup(
      slivers: [
        if (hasServers)
          SliverToBoxAdapter(
            child: _search.field(
              controller: groupSearch,
              placeholder: translations.serverSelection.search.all,
              onChanged: () => setState(rankAnew),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver:
              searching && found.isEmpty
                  ? const SliverToBoxAdapter(child: NoSearchMatches())
                  : providers ??
                      GlitchLazySliver(
                        itemCount: found.length,
                        gap: tokens.metrics.listGap,
                        itemExtent: serverRowExtent(context),
                        itemKey: (index) => ValueKey(found[index].id),
                        ground: tokens.colors.surface,
                        isChosen:
                            (index) => ref
                                .read(homeControllerProvider)
                                .choosesServerIn(
                                  groupOf[found[index].id]!.key,
                                  found[index].id,
                                ),
                        itemBuilder: (context, index) {
                          final server = found[index];
                          final group = groupOf[server.id]!;
                          return ServerChoiceTile(
                            key: ValueKey(server.id),
                            server: server,
                            groupKey: group.key,
                            own: group.provider!.kind == ProviderKind.manual,
                            onShare: widget.onShare,
                            onEditConfig: widget.onEditConfig,
                            onSendToTv: widget.onSendToTv,
                            onPicked: widget.onPicked,
                          );
                        },
                      ),
        ),
      ],
    );
  }

  Widget _providerList(
    BuildContext context,
    WidgetRef ref,
    List<ServerGroup> loaded,
    List<ServerGroup> providerGroups,
  ) {
    final tokens = context.tokens;
    final translations = context.t;
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    lostGroup(loaded.map((group) => group.key));
    final favourites = groupIn(loaded, GroupKey.favourites);
    final servers = allServers(loaded);

    final showAuto = servers.length > 1;
    return SliverMainAxisGroup(
      slivers: [
        if (showAuto)
          SliverToBoxAdapter(
            child: autoRow(
              _AutoRow(
                pingMilliseconds: bestPingOf(
                  ref.watch(autoChoicePoolProvider(null)).value?.savedServers ??
                      const [],
                ),
                leadWidth: ChoiceRow.trailingSlot,
                selected: home.selectedAllProviders,
                onTap:
                    () => pickThroughDisclosure(
                      context,
                      ref,
                      const SelectedAllProviders(),
                      onPicked: widget.onPicked,
                    ),
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.only(top: showAuto ? tokens.metrics.listGap : 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.listGap,
              children: [
                if (favourites != null)
                  groupRow(
                    favourites.key,
                    FavouritesChoiceRow(
                      title: translations.serverSelection.favourites,
                      caption: translations.serverSelection.serverCount(
                        n: favourites.members.length,
                      ),
                      pingMilliseconds: bestPingOf(favourites.servers),
                      selected: home.choiceIsIn(favourites),
                      onTap:
                          favourites.members.isEmpty
                              ? null
                              : () => widget.onOpen((
                                key: favourites.key,
                                kind: favourites.kind,
                                name: serverGroupTitle(
                                  translations,
                                  favourites,
                                ),
                              )),
                    ),
                  ),
                for (final group in providerGroups)
                  if (group.provider case final provider?)
                    groupRow(
                      group.key,
                      _ProviderRow(
                        group: group,
                        provider: provider,
                        subscription: subscriptions[provider.id],
                        selected: home.choiceIsIn(group),
                        renaming: _renamingProviderId == provider.id,
                        onOpen: widget.onOpen,
                        onDetails: widget.onDetails,
                        onSendToTv:
                            (name) => widget.onSendToTv(
                              subscriptionSendChoice(
                                ref.read(subscriptionRepositoryProvider),
                                provider.id,
                                name,
                              ),
                            ),
                        onRename: () => _rename(provider.id),
                        onRenamed: (name) => _commitRename(provider.id, name),
                        onRenameCancelled: () => _rename(null),
                        onDelete:
                            (name) =>
                                deleteProvider(context, ref, provider, name),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NoSearchMatches extends StatelessWidget {
  const NoSearchMatches({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingLg),
      child: Center(
        child: EmptyState(
          title: context.t.serverSelection.noResults,
          mode: context.shellMode,
        ),
      ),
    );
  }
}

/// K10 and K11's Auto row of a pool. The servers its engine leaves out follow
/// it as their own sliver.
class _AutoRow extends StatelessWidget {
  const _AutoRow({
    required this.pingMilliseconds,
    required this.selected,
    required this.onTap,
    this.leadWidth = CountryFlag.rowWidth,
    this.trailingWidth,
  });

  final int? pingMilliseconds;
  final bool selected;
  final VoidCallback onTap;
  final double leadWidth;
  final double? trailingWidth;

  @override
  Widget build(BuildContext context) => AutoChoiceRow(
    title: context.t.serverSelection.auto.title,
    pingMilliseconds: pingMilliseconds,
    leadWidth: leadWidth,
    trailingWidth: trailingWidth,
    selected: selected,
    onTap: onTap,
  );
}

/// K10's provider row: its menu, its name over the one fact worth knowing and
/// the best ping of its servers.
class _ProviderRow extends ConsumerWidget {
  const _ProviderRow({
    required this.group,
    required this.provider,
    required this.subscription,
    required this.selected,
    required this.renaming,
    required this.onOpen,
    required this.onDetails,
    required this.onSendToTv,
    required this.onRename,
    required this.onRenamed,
    required this.onRenameCancelled,
    required this.onDelete,
  });

  final ServerGroup group;
  final ConfigProvider provider;
  final SubscriptionWithProvider? subscription;
  final bool selected;
  final bool renaming;
  final ValueChanged<ChosenGroup> onOpen;
  final ValueChanged<ChosenProvider> onDetails;
  final ValueChanged<String> onSendToTv;
  final VoidCallback onRename;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final name = providerDisplayName(translations, provider);
    final fact = watchDated(
      ref,
      deadlineMoments(subscription),
      (now) => providerFactText(
        translations,
        group: ProviderWithServers(provider: provider, servers: group.servers),
        subscription: subscription,
        now: now,
      ),
    );

    final menu = providerMenu(
      context,
      provider: provider,
      subscription: subscription,
      onRename: onRename,
      onDelete: () => onDelete(name),
      onDetails: () => onDetails((id: provider.id, name: name)),
      onSendToTv: () => onSendToTv(name),
    );

    return ProviderChoiceRow(
      name: name,
      fact: ProviderFactCaption(fact: fact),
      pingMilliseconds: bestPingOf(group.servers),
      menuItems: menu,
      selected: selected,
      renaming: renaming,
      onRenamed: onRenamed,
      onRenameCancelled: onRenameCancelled,
      onOpen: () => onOpen((key: group.key, name: name, kind: group.kind)),
    );
  }
}

/// K11: a group's head, the search inside it, then its Auto and its servers by
/// ping. The group's kind
/// says whether it has a subscription's summary, whose pool is narrowed to an
/// engine, and whose rows name their provider.
class ServerChoiceBody extends ConsumerStatefulWidget {
  const ServerChoiceBody({
    required this.group,
    this.search,
    required this.onShare,
    required this.onSendToTv,
    required this.onPicked,
    this.onEditConfig,
    super.key,
  });

  final GroupKey group;
  final ServerChoiceSearch? search;
  final ValueChanged<SavedServer> onShare;
  final ValueChanged<SendChoice> onSendToTv;
  final VoidCallback onPicked;
  final ValueChanged<SavedServer>? onEditConfig;

  @override
  ConsumerState<ServerChoiceBody> createState() => _ServerChoiceBodyState();
}

class _ServerChoiceBodyState extends ConsumerState<ServerChoiceBody>
    with HeldServerOrder<ServerChoiceBody> {
  late final _search = widget.search ?? ServerChoiceSearch();

  /// Servers whose star was removed here, kept by [membersKeepingUnmarked].
  final _unmarkedIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final stored = ref.watch(serverGroupsProvider(open: widget.group));

    if (stored case AsyncValue(:final error?)) {
      return SliverToBoxAdapter(child: StoreFailureCard(error: error));
    }
    final loaded = stored.value;
    final group = loaded == null ? null : groupIn(loaded, widget.group);
    if (loaded == null || group == null) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    if (isEmptySubscription(group)) {
      // The field goes with the servers it searches, and comes back empty.
      _search.query = '';
      return SliverToBoxAdapter(
        child: _EmptySubscriptionBody(providerId: group.provider!.id),
      );
    }
    final title = serverGroupTitle(translations, group);
    final provider = group.provider;
    final subscription =
        provider == null
            ? null
            : ref.watch(subscriptionsProvider).value?[provider.id];
    final providerId = provider?.id;
    final (:autoSelected, :refreshing) = ref.watch(
      homeControllerProvider.select(
        (home) => (
          autoSelected: home.selectedGroupAuto == widget.group,
          refreshing:
              providerId != null && home.refreshing.contains(providerId),
        ),
      ),
    );
    final searching = _search.query.trim().isNotEmpty;
    final members = membersKeepingUnmarked(group, loaded, _unmarkedIds);
    final ranked = rankedMembers(group.key, members, _search.query);
    final showAuto = !searching && group.offersAuto;
    final head =
        !group.kind.hasSubscription
            ? ServerListHead(
              group: group.key,
              serverCount: members.length,
              pingLabel:
                  group.kind.labelsPingAll
                      ? translations.serverSelection.pingAll
                      : null,
              onMeasurePings:
                  offersGroupPing(ref, group)
                      ? () => measureGroupPings(context, ref, group.key)
                      : null,
            )
            : subscription != null && provider != null
            ? SubscriptionSummary(
              group: group.key,
              subscription: subscription,
              serverCount: group.servers.length,
              onMeasurePings: () => measureGroupPings(context, ref, group.key),
              refreshing: refreshing,
              onRefresh: () => refreshProvider(context, provider.id),
              onOpenAccount: _opener(subscription.webPageUrl),
              onOpenSupport: _opener(subscription.supportUrl),
            )
            : null;

    return SliverMainAxisGroup(
      slivers: [
        if (head != null) SliverToBoxAdapter(child: head),
        SliverPadding(
          padding: EdgeInsets.only(
            top: head == null ? 0 : tokens.metrics.spacingSm,
          ),
          sliver: SliverToBoxAdapter(
            child: _search.field(
              placeholder: translations.serverSelection.search.inProvider(
                provider: title,
              ),
              onChanged: () => setState(rankAnew),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (showAuto) ...[
                SliverToBoxAdapter(
                  child: _AutoRow(
                    pingMilliseconds: bestPingOf(
                      ref
                              .watch(autoChoicePoolProvider(group.key))
                              .value
                              ?.savedServers ??
                          const [],
                    ),
                    trailingWidth:
                        context.shellMode.isDesktopScope
                            ? ServerRowActions.width(
                              tokens.metrics,
                              dense: false,
                            )
                            : null,
                    selected: autoSelected,
                    onTap:
                        () => pickThroughDisclosure(
                          context,
                          ref,
                          SelectedBalancer(group.key),
                          onPicked: widget.onPicked,
                        ),
                  ),
                ),
              ],
              SliverPadding(
                padding: EdgeInsets.only(
                  top: showAuto ? tokens.metrics.listGap : 0,
                ),
                sliver:
                    _searchMatchedNothing(_search.query, ranked)
                        ? const SliverToBoxAdapter(child: NoSearchMatches())
                        : GlitchLazySliver(
                          itemCount: ranked.length,
                          gap: tokens.metrics.listGap,
                          itemExtent: serverRowExtent(context),
                          itemKey: (index) => ValueKey(ranked[index].server.id),
                          ground: tokens.colors.surface,
                          isChosen:
                              (index) => ref
                                  .read(homeControllerProvider)
                                  .choosesServerIn(
                                    group.key,
                                    ranked[index].server.id,
                                  ),
                          itemBuilder: (context, index) {
                            final member = ranked[index];
                            return ServerChoiceTile(
                              key: ValueKey(member.server.id),
                              server: member.server,
                              groupKey: group.key,
                              own: member.owner.kind == ProviderKind.manual,
                              providerName:
                                  group.kind.namesOwnerOnRows
                                      ? providerDisplayName(
                                        translations,
                                        member.owner,
                                      )
                                      : null,
                              onShare: widget.onShare,
                              onEditConfig: widget.onEditConfig,
                              onSendToTv: widget.onSendToTv,
                              onPicked: widget.onPicked,
                              onUnmarking:
                                  () => setState(
                                    () => _unmarkedIds.add(member.server.id),
                                  ),
                              heldUnstarred: member.heldUnstarred,
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => openExternalUrl(url);
}

/// A subscription with no servers, opened in the choice (SM86): when it was
/// last tried, and why in its list's place. The servers take that place by
/// themselves once they are in.
class _EmptySubscriptionBody extends ConsumerWidget {
  const _EmptySubscriptionBody({required this.providerId});

  final int providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final tried = watchEmptySubscription(ref, providerId)?.triedText(context.t);

    return Padding(
      padding: EdgeInsets.only(bottom: tokens.metrics.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingXl,
        children: [
          if (tried != null)
            Text(
              tried,
              style: tokens.typography.bodyS.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
          Center(child: NoServersNotice(providerId: providerId, onPanel: true)),
        ],
      ),
    );
  }
}

/// A server of Home's choice with what a phone row carries: the star, and the
/// options a long press opens, which add Rename, Edit config, Share and Delete
/// for a server the user pasted. [providerName] stands in the protocol's place
/// in a group that names the owner on its rows; [onUnmarking] runs before a
/// favourite's star is pressed. [groupKey] is the list the row stands in: the
/// choice remembers it, and only that list marks the server chosen.
class ServerChoiceTile extends ConsumerStatefulWidget {
  const ServerChoiceTile({
    required this.server,
    required this.groupKey,
    required this.own,
    required this.onPicked,
    this.onShare,
    this.onEditConfig,
    this.onSendToTv,
    this.providerName,
    this.onUnmarking,
    this.heldUnstarred = false,
    super.key,
  });

  final SavedServer server;
  final GroupKey groupKey;
  final bool own;
  final String? providerName;

  /// What Share, Edit config and Send to TV do for an own server; null leaves
  /// them out of its menu, for a list that is a place to choose from.
  final ValueChanged<SavedServer>? onShare;
  final ValueChanged<SavedServer>? onEditConfig;
  final ValueChanged<SendChoice>? onSendToTv;
  final VoidCallback onPicked;
  final VoidCallback? onUnmarking;
  final bool heldUnstarred;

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
      serverId: server.id,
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
      heldUnstarred: widget.heldUnstarred,
      end:
          context.shellMode.isDesktopScope
              ? ServerRowEnd.actions
              : ServerRowEnd.touch,
      menuItems: serverMenu(
        context,
        favourite: server.favourite,
        onToggleFavourite: toggleFavourite,
        onCheckPing: () => measureServerPing(context, ref, server),
        onRename: own ? () => _rename(true) : null,
        onEditConfig:
            own && widget.onEditConfig != null
                ? () => widget.onEditConfig!(server)
                : null,
        onShare:
            own && widget.onShare != null
                ? () => widget.onShare!(server)
                : null,
        onSendToTv:
            own && widget.onSendToTv != null
                ? () => widget.onSendToTv!(serverSendChoice(server))
                : null,
        onDelete: own ? () => deleteServer(context, ref, server) : null,
      ),
      renaming: _renaming,
      onRenamed: (renamed) {
        _rename(false);
        renameServer(context, ref, server.id, renamed);
      },
      onRenameCancelled: () => _rename(false),
      onTap:
          () => pickThroughDisclosure(
            context,
            ref,
            SelectedServer(
              server.id,
              pickedFrom: pickedFromOf(widget.groupKey),
            ),
            onPicked: widget.onPicked,
          ),
    );
  }
}
