// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/theme/theme_variant.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_content_warning.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../data/data_providers.dart';
import 'ping_all_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart'
    show JoinedSubscription;
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_choice.dart';
import '../../../data/server_display_name.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import 'connect_press.dart';
import 'country_server_list.dart';
import 'held_server_order.dart';
import 'no_servers_notice.dart';
import 'open_provider_tile.dart';
import 'play_status_head.dart' show PlayStatusHead;
import 'pool_pane.dart';
import 'pool_pane_head.dart';
import 'provider_list_place.dart';
import 'edit_config_panel.dart';
import 'send_to_tv_from_options.dart';
import 'send_to_tv_step.dart' show serverSendChoice, subscriptionSendChoice;
import 'server_actions.dart';
import 'share_server.dart';
import 'shelf_tiles.dart';
import 'subscription_details_body.dart';

/// What a Home that lists a provider's servers on its page does with them, and
/// the state it draws over: the tablet's Home and Home with Play are two
/// layouts over this one, and a Home feature added here reaches both. The page
/// holds [model] from the build and draws its parts ([ProviderPaneHead],
/// [ProviderAutoRow], [ProviderServerRows]) from it.
///
/// A tap does what the focus does on the television: a tile opens its servers,
/// a row chooses its server, a country scrolls the list. The search inside the
/// open provider is kept in [listPlace], and a provider opened in its place
/// starts a new one.
mixin ProviderServersState<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, HeldServerOrder<T> {
  final listScroll = ScrollController();
  final countryScroll = ScrollController();

  /// What the page that takes this one's place as the window turns goes on from.
  late final listPlace = ref.read(providerListPlaceProvider);

  @override
  ServerOrderHistory get orderHistory => listPlace.orderHistory;

  /// The country the list shows, which the countries column or strip marks.
  final countryInView = ValueNotifier<String?>(null);

  /// The country a tap chose. The list holds it while the tap's scroll runs
  /// and where that scroll stops short (the last countries cannot reach the
  /// top), until a finger moves the list.
  String? _tappedCountry;

  /// The server whose name is being typed in its row.
  int? renamingServerId;

  String get searchQuery => listPlace.search;

  /// What scrolls away before the list's first head is at the top: nothing where
  /// the list is the whole scroll.
  double get listLeadingExtent => 0;

  /// The scroll that lands a head a pixel short still names its country.
  static const _subpixel = 1.0;

  late final StreamSubscription<JoinedSubscription> _joins;

  ProviderServersModel? model;
  final _shelf = ShelfGroups();

  /// The groups of the last build, which tell a subscription just added.
  Set<GroupKey>? _knownGroups;

  AsyncValue<List<ServerGroup>> watchGroups() {
    final stored = ref.watch(openProviderTileProvider);
    final open = stored ?? model?.openId;
    final groups = _shelf.watch(ref, open);
    final loaded = groups.value;
    if (loaded == null) return groups;
    final known = _knownGroups;
    _knownGroups = {for (final group in loaded) group.key};
    if (emptySubscriptionOfHome(loaded) != null) {
      if (stored != null &&
          emptySubscriptionInPlaceOf(stored, loaded, known: known) != null) {
        _openAfterFrame(null, from: stored);
      }
      return groups;
    }
    final removed = open is GroupKey && groupIn(loaded, open) == null;
    final next =
        removed ? autoTileId : (stored == null ? _shelf.keepOpen : null);
    if (next != null) {
      _openAfterFrame(next, from: stored);
    }
    return groups;
  }

  /// Opens [tile], or follows the choice in force for null, unless another was
  /// opened in place of [from] meanwhile.
  void _openAfterFrame(Object? tile, {required Object? from}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(openProviderTileProvider) == from) {
        ref.read(openProviderTileProvider.notifier).open(tile);
      }
    });
  }

  /// The model last built, and what it was built from. A ping updates
  /// [HomeState] many times before the groups change; the sort and the
  /// country layout stay until the groups, their ranking, the theme, the
  /// interface scale, the text scale or the language change.
  ProviderServersModel? _cachedModel;
  List<ServerGroup>? _cachedGroups;
  int? _cachedRanking;
  Map<int, SubscriptionWithProvider>? _cachedSubscriptions;
  ServerSelection? _cachedSelection;
  Object? _cachedStored;
  ThemeVariant? _cachedVariant;
  double? _cachedScale;
  GlitchDensity? _cachedDensity;
  TextScaler? _cachedTextScaler;
  Locale? _cachedLocale;

  @override
  void initState() {
    super.initState();
    listScroll.addListener(followList);
    // Told before the groups change, so the removed copy never reads as gone.
    _joins = ref.read(configRepositoryProvider).subscriptionJoins.listen((
      change,
    ) {
      final open = ref.read(openProviderTileProvider) ?? model?.openId;
      if (open == ProviderGroupKey(change.removed)) {
        ref
            .read(openProviderTileProvider.notifier)
            .open(ProviderGroupKey(change.kept));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_joins.cancel());
    listScroll.dispose();
    countryScroll.dispose();
    countryInView.dispose();
    super.dispose();
  }

  HomeController get _controller => ref.read(homeControllerProvider.notifier);

  void rename(int? serverId) => setState(() => renamingServerId = serverId);

  void search(String query) => setState(() {
    final searchesAnew = query.trim() != searchQuery.trim();
    listPlace.search = query;
    // Blanks alone find nothing new.
    if (!searchesAnew) return;
    // The list starts over, for what is found and for all of it again.
    _tappedCountry = null;
    countryInView.value = null;
    listPlace.startOver();
    rankAnew();
  });

  /// The country whose head is at the top of the list names the country in view.
  void followList() {
    final layout = model?.layout;
    if (_tappedCountry != null || layout == null || !listScroll.hasClients) {
      return;
    }
    countryInView.value = layout.countryAt(
      listScroll.offset - listLeadingExtent + _subpixel,
    );
  }

  /// Follows a list that changed by itself. The country a tap chose keeps the
  /// mark while the list still stands where that tap brings it.
  void followChangedList() {
    final layout = model?.layout;
    final tapped = _tappedCountry;
    if (tapped != null && layout != null && listScroll.hasClients) {
      final gone = !layout.countries.any((country) => country.code == tapped);
      final onItsWay = listScroll.position.isScrollingNotifier.value;
      if (gone ||
          (!onItsWay &&
              (_offsetOfCountry(tapped, layout) - listScroll.offset).abs() >
                  _subpixel)) {
        _tappedCountry = null;
      }
    }
    followList();
  }

  /// The list tells of a change while it is laid out.
  void _followOnceLaidOut() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) followChangedList();
      });

  /// Where the list stands with [code]'s head at its top, or as near as the
  /// list's end lets it.
  double _offsetOfCountry(String code, CountryListLayout layout) =>
      (listLeadingExtent + layout.offsetOfCountry(code)).clamp(
        0.0,
        listScroll.position.maxScrollExtent,
      );

  void scrollToCountry(String code) {
    final layout = model?.layout;
    if (layout == null || !listScroll.hasClients) return;
    _tappedCountry = code;
    countryInView.value = code;
    final offset = _offsetOfCountry(code, layout);
    if (ref.read(reduceMotionProvider) ||
        MediaQuery.disableAnimationsOf(context)) {
      listScroll.jumpTo(offset);
      return;
    }
    unawaited(
      listScroll
          .animateTo(
            offset,
            duration: TvLayout.focusScroll,
            curve: TvLayout.focusScrollCurve,
          )
          // The list may have changed on the way.
          .then((_) => mounted ? followChangedList() : null),
    );
  }

  /// A finger moving the list hands the mark back to what the list shows.
  bool onUserScroll(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.idle) return false;
    letGoOfTappedCountry();
    return false;
  }

  /// The mark goes back to what the list shows.
  void letGoOfTappedCountry() {
    _tappedCountry = null;
    followList();
  }

  void guardReplacement() =>
      rowOrderClock.begin(moves: false, replacesRows: true);

  Future<void> pickServer(
    SavedServer server,
    Object listed, {
    VoidCallback? onPicked,
  }) async {
    await pickThroughDisclosure(
      context,
      ref,
      SelectedServer(
        server.id,
        pickedFrom: listed is GroupKey ? pickedFromOf(listed) : null,
      ),
      onPicked:
          onPicked == null
              ? null
              : () {
                guardReplacement();
                onPicked();
              },
    );
  }

  Future<void> pickAuto(Object listed) async {
    if (rowOrderClock.replacesRows) {
      rowOrderClock.settle();
      return;
    }
    await pickThroughDisclosure(context, ref, switch (listed) {
      final GroupKey key => SelectedBalancer(key),
      _ => const SelectedAllProviders(),
    });
  }

  Future<void> selectEveryProvider() async {
    await pickThroughDisclosure(context, ref, const SelectedAllProviders());
  }

  Future<void> update(Object listed) async {
    final built = model!;
    final provider = built.groups[listed]?.provider;
    if (listed == autoTileId) {
      await refreshEverySubscription(context, _controller);
      return;
    }
    if (provider == null) return;
    // Where there are no servers the page itself says why.
    final saysWhy = isEmptySubscription(built.groups[listed]!);
    await refreshProvider(context, provider.id, toastsFetchFailure: !saysWhy);
  }

  Future<void> pingAll(Object listed) => switch (listed) {
    final GroupKey key => measureGroupPings(context, ref, key),
    _ => measureEveryProviderPings(context, _controller),
  };

  /// What the page's parts do, handed down so that a part reads nothing of the
  /// page's own state.
  ProviderServersHandlers get handlers => ProviderServersHandlers(
    update: update,
    pingAll: pingAll,
    pickAuto: pickAuto,
    pickServer: pickServer,
    rename: rename,
    renamingServerId: renamingServerId,
    scrollToCountry: scrollToCountry,
    onUserScroll: onUserScroll,
    onListChanged: _followOnceLaidOut,
    listPlace: listPlace,
    letGoOfTappedCountry: letGoOfTappedCountry,
    listScroll: listScroll,
    countryScroll: countryScroll,
    countryInView: countryInView,
  );

  /// Works the page's model out from [ordered] groups by last use, and keeps it
  /// as [model]. The sort and the country layout run again when the groups,
  /// the held order, the theme, the interface scale, the text scale or the
  /// language change, not on every [HomeState] change. The tiles bake the
  /// theme's colours and the locale's words, and the layout bakes the row
  /// height and the locale.
  ProviderServersModel buildModel(
    BuildContext context,
    List<ServerGroup> ordered,
  ) {
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    final requested = ref.watch(openProviderTileProvider);
    final previous = model?.openId;
    final stored =
        requested ??
        _shelf.keepOpen ??
        (previous is GroupKey && groupIn(ordered, previous) == null
            ? autoTileId
            : null);
    final tokens = context.tokens;
    final textScaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.localeOf(context);
    final pings = watchShelfPings(ref, ordered);
    final cached = _cachedModel;
    final sameFacts =
        cached != null &&
        identical(ordered, _cachedGroups) &&
        serverRanking == _cachedRanking &&
        identical(subscriptions, _cachedSubscriptions) &&
        cached.tiles.every((tile) => tile.pingMilliseconds == pings[tile.id]) &&
        tokens.variant == _cachedVariant &&
        tokens.metrics.scale == _cachedScale &&
        tokens.metrics.density == _cachedDensity &&
        textScaler == _cachedTextScaler &&
        locale == _cachedLocale;

    if (sameFacts &&
        home.selection == _cachedSelection &&
        stored == _cachedStored) {
      return model = cached;
    }

    if (sameFacts) {
      final openId = openTileId(ordered, home, cached.tiles, stored: stored);
      final tiles = tilesMarkedChosen(cached.tiles, ordered, home);
      final layout =
          openId == cached.openId
              ? cached.layout
              : _layoutOf(context, _groupOf(ordered, openId));
      final next = ProviderServersModel(
        tiles: tiles,
        openId: openId,
        groups: cached.groups,
        subscriptions: cached.subscriptions,
        allServers: cached.allServers,
        layout: layout,
      );
      _remember(
        next,
        ordered,
        subscriptions,
        home.selection,
        stored,
        tokens,
        textScaler,
        locale,
      );
      return model = next;
    }

    final tiles = shelfTiles(
      context,
      groups: ordered,
      subscriptions: subscriptions,
      home: home,
      pings: pings,
      menuOf: (group, name) => _providerMenu(group, name, subscriptions),
    );
    final openId = openTileId(ordered, home, tiles, stored: stored);
    final next = ProviderServersModel(
      tiles: tiles,
      openId: openId,
      groups: {for (final group in ordered) group.key: group},
      subscriptions: subscriptions,
      allServers: allServers(ordered),
      layout: _layoutOf(context, _groupOf(ordered, openId)),
    );
    _remember(
      next,
      ordered,
      subscriptions,
      home.selection,
      stored,
      tokens,
      textScaler,
      locale,
    );
    return model = next;
  }

  ServerGroup? _groupOf(List<ServerGroup> ordered, Object openId) =>
      openId is GroupKey
          ? ordered.firstWhere((group) => group.key == openId)
          : null;

  void _remember(
    ProviderServersModel built,
    List<ServerGroup> ordered,
    Map<int, SubscriptionWithProvider> subscriptions,
    ServerSelection? selection,
    Object? stored,
    GlitchTokens tokens,
    TextScaler textScaler,
    Locale locale,
  ) {
    if (built.openId != model?.openId) _tappedCountry = null;
    if (!identical(built.layout, model?.layout)) {
      _followOnceLaidOut();
    }
    // The field goes with the servers it searches, and comes back empty.
    final opensAnother = built.openId != listPlace.openId;
    if (opensAnother || built.openServers.isEmpty) listPlace.search = '';
    if (opensAnother) listPlace.startOver();
    listPlace.openId = built.openId;
    _cachedModel = built;
    _cachedGroups = ordered;
    _cachedRanking = serverRanking;
    _cachedSubscriptions = subscriptions;
    _cachedSelection = selection;
    _cachedStored = stored;
    _cachedVariant = tokens.variant;
    _cachedScale = tokens.metrics.scale;
    _cachedDensity = tokens.metrics.density;
    _cachedTextScaler = textScaler;
    _cachedLocale = locale;
  }

  /// Where the open group's heads and rows stand, which the countries column
  /// scrolls the list by; null where the group lists no servers.
  CountryListLayout? _layoutOf(BuildContext context, ServerGroup? group) {
    if (group == null || group.servers.isEmpty) return null;
    final servers = rankedByPing(group.key, group.servers);
    final metrics = context.tokens.metrics;

    return CountryListLayout(
      countries:
          group.kind.poolsAcrossProviders
              ? [CountryServers(code: '', name: '', servers: servers)]
              : countriesOf(servers, Localizations.localeOf(context)),
      scale: metrics.scale,
      rowHeight: serverRowExtent(context),
      headHeight: CountryHead.listHeightIn(context),
    );
  }

  List<GlitchMenuItem> _providerMenu(
    ServerGroup group,
    String name,
    Map<int, SubscriptionWithProvider> subscriptions,
  ) {
    final provider = group.provider!;
    return providerMenu(
      context,
      provider: provider,
      subscription: subscriptions[provider.id],
      onDetails: () => unawaited(showSubscriptionDetails(context, provider.id)),
      onSendToTv:
          () => unawaited(
            showSendToTv(
              context,
              subscriptionSendChoice(
                ref.read(subscriptionRepositoryProvider),
                provider.id,
                name,
              ),
            ),
          ),
      onDelete: () => unawaited(deleteProvider(context, ref, provider, name)),
    );
  }
}

/// The tile a page lists: the one the person opened, else the one the choice in
/// force stands in. With no server anywhere it is a subscription, so that none
/// is left with no way to it.
Object openTileId(
  List<ServerGroup> ordered,
  HomeState home,
  List<ShelfTile> tiles, {
  required Object? stored,
}) =>
    stored == null || emptySubscriptionInPlaceOf(stored, ordered) != null
        ? chosenTileId(ordered, home, tiles)
        : tiles.any((tile) => tile.id == stored)
        ? stored
        : tiles.any((tile) => tile.id == autoTileId)
        ? autoTileId
        : chosenTileId(ordered, home, tiles);

/// [onPicked] runs as the pick takes the old choice's place, without waiting
/// for the switch of server, and not at all where the consent is refused.
typedef PickServer =
    Future<void> Function(
      SavedServer server,
      Object listed, {
      VoidCallback? onPicked,
    });

/// What the page's parts do, and the state they draw over.
class ProviderServersHandlers {
  const ProviderServersHandlers({
    required this.update,
    required this.pingAll,
    required this.pickAuto,
    required this.pickServer,
    required this.rename,
    required this.renamingServerId,
    required this.scrollToCountry,
    required this.onUserScroll,
    required this.onListChanged,
    required this.listPlace,
    required this.letGoOfTappedCountry,
    required this.listScroll,
    required this.countryScroll,
    required this.countryInView,
  });

  final Future<void> Function(Object listed) update;
  final Future<void> Function(Object listed) pingAll;
  final Future<void> Function(Object listed) pickAuto;
  final PickServer pickServer;

  /// Opens the rename of a server's row, or closes it with null.
  final void Function(int? serverId) rename;
  final int? renamingServerId;

  final ValueChanged<String> scrollToCountry;
  final bool Function(UserScrollNotification notification) onUserScroll;

  /// Told during layout that the list, or the room it has, changed.
  final VoidCallback onListChanged;
  final ProviderListPlace listPlace;
  final VoidCallback letGoOfTappedCountry;
  final ScrollController listScroll;
  final ScrollController countryScroll;
  final ValueListenable<String?> countryInView;

  ProviderServersHandlers copyWith({PickServer? pickServer}) =>
      ProviderServersHandlers(
        update: update,
        pingAll: pingAll,
        pickAuto: pickAuto,
        pickServer: pickServer ?? this.pickServer,
        rename: rename,
        renamingServerId: renamingServerId,
        scrollToCountry: scrollToCountry,
        onUserScroll: onUserScroll,
        onListChanged: onListChanged,
        listPlace: listPlace,
        letGoOfTappedCountry: letGoOfTappedCountry,
        listScroll: listScroll,
        countryScroll: countryScroll,
        countryInView: countryInView,
      );
}

/// What the page draws, worked out once per build.
class ProviderServersModel {
  const ProviderServersModel({
    required this.tiles,
    required this.openId,
    required this.groups,
    required this.subscriptions,
    required this.allServers,
    required this.layout,
  });

  final List<ShelfTile> tiles;
  final Object openId;
  final Map<GroupKey, ServerGroup> groups;
  final Map<int, SubscriptionWithProvider> subscriptions;
  final List<SavedServer> allServers;

  /// The open tile's list, or null where it has no server to list.
  final CountryListLayout? layout;

  ShelfTile? get open => tiles.where((tile) => tile.id == openId).firstOrNull;

  ServerGroup? get openGroup =>
      openId is GroupKey ? groups[openId as GroupKey] : null;

  bool get canRefresh =>
      openId == autoTileId || (openGroup?.kind.hasSubscription ?? false);

  /// The open provider, where it is a subscription that brought no servers.
  int? get openEmptySubscription => switch (openGroup) {
    final group? when isEmptySubscription(group) => group.provider!.id,
    _ => null,
  };

  /// The servers the open tile holds: Auto's are every server.
  List<SavedServer> get openServers => openGroup?.servers ?? allServers;
}

/// How the head carries Update and Ping all: as icon buttons beside the name
/// (the phone), as labelled buttons (the tablet), or not at all, where the
/// page puts them beside Auto (the desktop).
enum PaneActions { icons, labelled, aside }

/// The open tile's Update and Ping all, each present only where it applies:
/// Update where the tile has a subscription to refresh, Ping all where it holds
/// servers. [PaneActions.labelled] in [actions] draws them in words; [updating]
/// is the refresh the Update button shows. Ping all shows its own run.
List<Widget> providerActions(
  BuildContext context,
  WidgetRef ref,
  ProviderServersModel model,
  ProviderServersHandlers handlers, {
  required PaneActions actions,
  required bool updating,
}) {
  final tokens = context.tokens;
  final translations = context.t.serverSelection;
  final labelled = actions == PaneActions.labelled;
  final id = model.openId;
  final group = model.openGroup;
  // Update is the button of what stands in the list's place.
  if (model.openEmptySubscription != null) return const [];
  final provider = group?.provider;
  final subscription =
      provider == null ? null : model.subscriptions[provider.id];
  final hasUpdate =
      id == autoTileId
          ? model.subscriptions.isNotEmpty
          : provider != null && subscription != null;
  final updateLabel =
      id == autoTileId ? translations.updateAll : translations.update;

  return [
    if (hasUpdate)
      labelled
          ? GlitchButton.secondary(
            label: updateLabel,
            icon: tokens.icons.refresh,
            loading: updating,
            onPressed: () => unawaited(handlers.update(id)),
          )
          : GlitchButton.icon(
            icon: tokens.icons.refresh,
            semanticLabel: updateLabel,
            loading: updating,
            onPressed: () => unawaited(handlers.update(id)),
          ),
    if (group == null
        ? model.allServers.isNotEmpty
        : offersGroupPing(ref, group))
      PingAllButton(
        group: id is GroupKey ? id : null,
        everyProvider: id == autoTileId,
        labelled: labelled,
        restingName: translations.pingAll,
        onPressed: () => unawaited(handlers.pingAll(id)),
      ),
  ];
}

/// The open tile's head: its name over its facts, Update, Ping all and, where
/// the tile has options, ⋮. A [onPick] makes the name a button with an arrow,
/// the phone's way to another provider.
class ProviderPaneHead extends ConsumerWidget {
  const ProviderPaneHead({
    required this.model,
    required this.handlers,
    this.onPick,
    this.pickOpen = false,
    this.actions = PaneActions.icons,
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// What a tap on the name does; null leaves the name plain.
  final VoidCallback? onPick;

  /// The sheet [onPick] opened is up: the arrow turns up.
  final bool pickOpen;
  final PaneActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final updating = ref.watch(
      homeControllerProvider.select(
        (home) =>
            poolRunsOf(home, id: model.openId, group: model.openGroup).updating,
      ),
    );
    final id = model.openId;
    final group = model.openGroup;
    final provider = group?.provider;
    final subscription =
        provider == null ? null : model.subscriptions[provider.id];
    final emptyId = model.openEmptySubscription;
    final facts =
        emptyId != null
            ? _triedFacts(context, ref, emptyId)
            : watchPoolFacts(
              context,
              ref,
              id: id,
              group: group,
              subscription: subscription,
              everyServerCount: model.allServers.length,
              updating: updating,
              geoFiles: watchHeadGeoFiles(
                ref,
                context,
                subscription: subscription,
                // Auto's Update all is its Refresh, where there is one.
                offersRefresh: id != autoTileId || model.subscriptions.isEmpty,
              ),
            );
    final menu = model.open?.menuItems;
    final labelled = actions == PaneActions.labelled;

    final buttons = [
      if (actions != PaneActions.aside)
        ...providerActions(
          context,
          ref,
          model,
          handlers,
          actions: actions,
          updating: updating,
        ),
      if (menu != null && menu.isNotEmpty)
        GlitchOptionsMenu(items: menu, endAligned: true),
    ];
    final spacing =
        labelled ? tokens.metrics.spacingSm : tokens.metrics.spacingMd;

    // The buttons stand in a `control` slot, the one the name line centres in:
    // a head button is smaller, and left at the top it sits above the name.
    final buttonRow = SizedBox(
      height: tokens.metrics.control,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: buttons,
      ),
    );

    // K42, LM9: the facts run under the buttons, the head's whole width. The
    // desktop and the landscape tablet keep them in the name's column.
    if (onPick != null) {
      return PoolPaneHead(
        name: model.open?.name ?? '',
        facts: facts,
        onPick: onPick,
        pickOpen: pickOpen,
        beside: buttonRow,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing,
      children: [
        Expanded(
          child: PoolPaneHead(name: model.open?.name ?? '', facts: facts),
        ),
        buttonRow,
      ],
    );
  }
}

/// When a subscription with no servers was last tried and is tried next. A
/// phone too narrow for the line leaves it out (LM46).
List<Widget> _triedFacts(BuildContext context, WidgetRef ref, int providerId) {
  final tokens = context.tokens;
  final tried = watchEmptySubscription(ref, providerId)?.triedText(context.t);
  if (tried == null || isNarrowPhone(context)) return const [];
  return [
    Text(
      tried,
      maxLines: 1,
      style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
    ),
  ];
}

/// Under the width where a phone's List gives up what is not its servers.
bool isNarrowPhone(BuildContext context) =>
    context.shellMode == ShellMode.mobile &&
    MediaQuery.sizeOf(context).width <
        PlayStatusHead.trafficFrom * context.tokens.metrics.scale;

/// Whether the page says of the open subscription that there is no internet.
bool watchOfflineSaidOnPage(WidgetRef ref, ProviderServersModel model) =>
    switch (model.openEmptySubscription) {
      final id? => watchEmptySubscription(ref, id)?.saysOffline ?? false,
      null => false,
    };

/// What stands in the place of the open provider's list where it has no
/// server: why, for a subscription, and that there is none for one's own group.
class EmptyListBody extends StatelessWidget {
  const EmptyListBody({required this.model, super.key});

  final ProviderServersModel model;

  @override
  Widget build(BuildContext context) => switch (model.openEmptySubscription) {
    final id? => Center(child: NoServersNotice(providerId: id)),
    null => const EmptyPoolBody(),
  };
}

/// Whether the open tile offers Auto: Auto's own tile with servers, a provider
/// with more than one.
bool providerOffersAuto(ProviderServersModel model) =>
    model.openId == autoTileId
        ? model.openServers.isNotEmpty
        : model.openGroup?.offersAuto ?? false;

/// The open tile's Auto row, the choice of its pool.
class ProviderAutoRow extends ConsumerWidget {
  const ProviderAutoRow({
    required this.model,
    required this.handlers,
    this.trailingWidth,
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// What the servers under the row give their actions, so the pings stand at
  /// one right edge.
  final double? trailingWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = model.openId;
    final selected = ref.watch(
      homeControllerProvider.select(
        (home) =>
            id == autoTileId
                ? home.selectedAllProviders
                : id is GroupKey && home.selectedGroupAuto == id,
      ),
    );

    return AutoChoiceRow(
      title: context.t.serverSelection.auto.title,
      pingMilliseconds: bestPingOf(
        ref
                .watch(autoChoicePoolProvider(model.openGroup?.key))
                .value
                ?.savedServers ??
            const [],
      ),
      selected: selected,
      onPage: true,
      trailingWidth: trailingWidth,
      onTap: () => unawaited(handlers.pickAuto(id)),
    );
  }
}

/// Draws the rows of the open provider's list: [row] answers a server's row
/// for a [CountryServerList] or a flat result list. [pingButton] false is the
/// phone's row of Home with Play: the ping and the star, with no pulse, the
/// ping of one server being behind the long press. While the link is down and
/// the tunnel reconnects no row reads «Connected» (LM24).
///
/// Made in a widget's build, which is where the state it reads is watched.
class ProviderServerRows {
  const ProviderServerRows._({
    required this.model,
    required this.handlers,
    required this.group,
    required this.home,
    required this.liveServerId,
    required this.switchingTo,
    required this.pingButton,
    required this.namesProvider,
    required this.ownerOf,
  });

  factory ProviderServerRows.watch(
    WidgetRef ref, {
    required ProviderServersModel model,
    required ProviderServersHandlers handlers,
    required ServerGroup group,
    bool pingButton = true,
    bool namesProvider = false,
  }) {
    final live = ref.watch(liveConnectionProvider);
    final phase = ref.watch(connectionPhaseProvider);
    final announced =
        ref.watch(statusPhaseProvider) == ConnectionPhase.switching;
    final reconnecting = ref.watch(linkLostProvider);
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final pingingServers = ref.watch(
      homeControllerProvider.select((home) => home.pingingServers),
    );
    final home = HomeState(
      selection: selection,
      pingingServers: pingingServers,
    );
    return ProviderServerRows._(
      model: model,
      handlers: handlers,
      group: group,
      home: home,
      liveServerId:
          phase == ConnectionPhase.switching
              ? ref.watch(carriedServerProvider)
              : phase == ConnectionPhase.connected &&
                  !reconnecting &&
                  live is LiveSavedServer
              ? live.server.id
              : null,
      switchingTo: announced ? home.selectedServerId : null,
      pingButton: pingButton,
      namesProvider: namesProvider,
      ownerOf: {
        for (final member in group.members) member.server.id: member.owner,
      },
    );
  }

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;
  final ServerGroup group;
  final HomeState home;
  final int? liveServerId;

  /// The server the change is moving to, while Home says Switching.
  final int? switchingTo;

  /// The row ends in the ping button, as the tablet's does, besides the ping
  /// and the star.
  final bool pingButton;

  /// The row names the server's provider where its protocol stands, as the
  /// results of a search across providers do.
  final bool namesProvider;

  /// Each member's owner, built once for the list rather than once per row.
  final Map<int, ConfigProvider> ownerOf;

  Widget row(BuildContext context, WidgetRef ref, SavedServer server) {
    final translations = context.t;
    final own = ownerOf[server.id]?.kind == ProviderKind.manual;
    void toggleFavourite() => toggleServerFavourite(context, ref, server);

    return ServerChoiceRow(
      key: ValueKey(server.id),
      name: serverDisplayName(server),
      protocol: server.protocol,
      rawLink: server.rawLink,
      transport: server.transport,
      countryCode: server.countryCode,
      provider:
          namesProvider || group.kind.namesOwnerOnRows
              ? providerDisplayName(translations, ownerOf[server.id]!)
              : null,
      serverId: server.id,
      pingMilliseconds: server.lastPingMs,
      pinging: home.pingingServers.contains(server.id),
      connected: liveServerId == server.id && switchingTo != server.id,
      switching: switchingTo == server.id,
      selected: home.choosesServerIn(group.key, server.id),
      onPage: true,
      end:
          pingButton && context.shellMode.isDesktopScope
              ? ServerRowEnd.pointer
              : ServerRowEnd.touch,
      heldUnstarred: group.key.isBuiltIn && !server.favourite,
      favourite: (on: server.favourite, onToggle: toggleFavourite),
      onPing: pingButton ? () => measureServerPing(context, ref, server) : null,
      menuItems: serverMenu(
        context,
        favourite: server.favourite,
        onToggleFavourite: toggleFavourite,
        onCheckPing: () => measureServerPing(context, ref, server),
        onRename: own ? () => handlers.rename(server.id) : null,
        onEditConfig: own ? () => showEditConfig(context, server) : null,
        onShare: own ? () => showShareServer(context, server) : null,
        onSendToTv:
            own ? () => showSendToTv(context, serverSendChoice(server)) : null,
        onDelete: own ? () => deleteServer(context, ref, server) : null,
      ),
      renaming: handlers.renamingServerId == server.id,
      onRenamed: (name) {
        handlers.rename(null);
        renameServer(context, ref, server.id, name);
      },
      onRenameCancelled: () => handlers.rename(null),
      onTap: () => unawaited(handlers.pickServer(server, group.key)),
    );
  }
}

/// What the shelf of a Home that lists providers is made of, watched: the
/// subscriptions by provider, the tiles, and the open one's id. [menuOf] is a
/// group's options on its tile, given the subscriptions it may look up.
({
  Map<int, SubscriptionWithProvider> subscriptions,
  List<ShelfTile> tiles,
  Object openId,
})
watchShelf(
  BuildContext context,
  WidgetRef ref,
  List<ServerGroup> groups, {
  required List<GlitchMenuItem>? Function(
    ServerGroup group,
    String name,
    Map<int, SubscriptionWithProvider> subscriptions,
  )
  menuOf,
}) {
  final subscriptions =
      ref.watch(subscriptionsProvider).value ??
      const <int, SubscriptionWithProvider>{};
  final selection = ref.watch(
    homeControllerProvider.select((home) => home.selection),
  );
  final home = HomeState(selection: selection);
  final tiles = shelfTiles(
    context,
    groups: groups,
    subscriptions: subscriptions,
    home: home,
    pings: watchShelfPings(ref, groups),
    menuOf: (group, name) => menuOf(group, name, subscriptions),
  );
  final openId = openTileId(
    groups,
    home,
    tiles,
    stored: ref.watch(openProviderTileProvider),
  );
  return (subscriptions: subscriptions, tiles: tiles, openId: openId);
}

/// The warning a Home that lists servers draws under the head of [group], which
/// a page with no servers leaves to its own words.
String? updateWarning(BuildContext context, WidgetRef ref, ServerGroup? group) {
  final id = group?.provider?.id;
  if (group == null || id == null || isEmptySubscription(group)) return null;
  return watchUpdateWarning(context, ref, id, onHome: true);
}

/// The provider's block of a Home with Play: the open provider's head, the
/// failed update's warning and the search inside the provider. [actions] is
/// where the layouts differ.
class ProviderTopBlock extends ConsumerWidget {
  const ProviderTopBlock({
    required this.model,
    required this.handlers,
    required this.query,
    required this.onSearch,
    required this.onPick,
    required this.pickOpen,
    this.actions = PaneActions.icons,
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// The text of the search inside the open provider.
  final String query;
  final ValueChanged<String> onSearch;
  final VoidCallback onPick;
  final bool pickOpen;
  final PaneActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = model.openGroup;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingSm,
      children: [
        ProviderPaneHead(
          model: model,
          handlers: handlers,
          onPick: onPick,
          pickOpen: pickOpen,
          actions: actions,
        ),
        if (updateWarning(context, ref, group) case final warning?)
          GlitchContentWarning(text: warning),
        if (group != null && group.servers.isNotEmpty)
          OpenTileSearchField(
            key: ValueKey(model.openId),
            model: model,
            text: query,
            onChanged: onSearch,
          ),
      ],
    );
  }
}

/// The search over the open tile's servers: inside a provider, or across every
/// server on Auto's tile. A tile with no server to search has none, so the
/// caller keys it by [ProviderServersModel.openId] to start a tile's text empty.
class OpenTileSearchField extends StatelessWidget {
  const OpenTileSearchField({
    required this.model,
    required this.text,
    required this.onChanged,
    super.key,
  });

  final ProviderServersModel model;

  /// What a field drawn anew holds.
  final String text;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final translations = context.t;
    final search = translations.serverSelection.search;
    final group = model.openGroup;

    if (model.openServers.isEmpty) return const SizedBox.shrink();
    return GlitchSearchField(
      placeholder:
          group == null
              ? search.allServers
              : search.inProvider(
                provider: serverGroupTitle(translations, group),
              ),
      initialText: text,
      onChanged: onChanged,
    );
  }
}
