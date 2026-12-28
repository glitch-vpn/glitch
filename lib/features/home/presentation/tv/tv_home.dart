// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_exit.dart';
import '../../../../app/shell/shell_destination.dart';
import '../../../../app/shell/tv_lead_head.dart';
import '../../../../app/shell/tv_navigation_pill.dart';
import '../../../../core/l10n/failure_text.dart';
import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../data/repositories/server_selection.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/row_order_hold.dart';
import '../../../../core/ui/row_order_move.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_container_route.dart';
import '../../../../core/ui/glitch_content_warning.dart';
import '../../../../core/ui/glitch_dialog.dart';
import '../../../../core/ui/glitch_toast.dart';
import '../../../../core/ui/keyboard_focus.dart';
import '../../../../core/ui/remote_controls.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_remote_controls.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/db/tables.dart';
import '../../../../data/live_session.dart';
import '../../../../data/repositories/active_connection.dart';
import '../../../../data/repositories/server_group.dart';
import '../../../../data/repositories/subscription_repository.dart';
import '../../../../data/server_choice.dart';
import '../../../../data/server_display_name.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/empty_subscription.dart';
import '../../application/first_run_servers.dart';
import '../../application/home_notifier.dart';
import '../connect_press.dart';
import '../../application/link_lost.dart';
import '../../application/live_node.dart';
import '../held_server_order.dart';
import '../ping_all_button.dart';
import '../pool_pane.dart';
import '../shelf_tiles.dart';
import '../server_actions.dart'
    show
        deleteProvider,
        deleteServer,
        measureGroupPings,
        measureServerPing,
        providerMenu,
        toastRefusals,
        toggleServerFavourite;
import 'tv_edit_config.dart';
import 'tv_focus_hub.dart';
import '../no_servers_notice.dart';
import 'tv_no_servers_body.dart';
import 'tv_server_list.dart';
import 'tv_share_server.dart';
import 'tv_shelf.dart';
import 'tv_subscription_details.dart';
import '../country_server_list.dart';
import '../home_hero.dart';
import '../pool_pane_head.dart';

/// K32 and K33: Android TV's Home, one page. At the left the lead column (the
/// logo, the navigation, the mascot and what it connects); at the right the
/// shelf of providers and, under it, the open tile's head and servers.
///
/// The D-pad is moved by spot, never by position: [_move] holds the order the
/// design writes on K32 and K33, and Back climbs the chain one level at a time.
class TvHome extends ConsumerStatefulWidget {
  const TvHome({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.onAddConfig,
    this.animate = true,
    this.unreadNotifications = false,
    super.key,
  });

  /// False holds Connect's motion still.
  final bool animate;
  final bool unreadNotifications;
  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final VoidCallback onAddConfig;

  @override
  ConsumerState<TvHome> createState() => _TvHomeState();
}

const _remote = TvRemoteControls();

/// What the page draws and the D-pad walks, worked out once per build.
class _Model {
  _Model({
    required this.tiles,
    required this.chosenId,
    required this.groups,
    required this.subscriptions,
    required this.allServers,
  });

  final List<ShelfTile> tiles;
  final Object chosenId;
  final Map<GroupKey, ServerGroup> groups;

  final Map<int, SubscriptionWithProvider> subscriptions;
  final List<SavedServer> allServers;

  // What the listed tile holds; set by `_describe`.
  Object listId = autoTileId;
  ServerGroup? group;
  CountryListLayout? layout;
  List<SavedServer> rows = const [];
  bool hasAuto = false;
  bool hasColumn = false;
  bool hasUpdate = false;
  bool hasServers = false;
  bool hasPing = false;

  /// The open tile's subscription where it has no servers.
  ConfigProvider? get emptySubscription =>
      group != null && isEmptySubscription(group!) ? group!.provider : null;

  List<CountryServers> get countries => layout?.countries ?? const [];

  List<CountryServers> get namedCountries => [
    for (final country in countries)
      if (country.code.isNotEmpty) country,
  ];
}

class _TvHomeState extends ConsumerState<TvHome> with HeldServerOrder<TvHome> {
  final _hub = TvFocusHub();
  final _shelfGroups = ShelfGroups();

  /// The groups of the last build, which tell a subscription just added.
  Set<GroupKey>? _knownGroups;
  final _listScroll = ScrollController();
  final _countryScroll = ScrollController();

  /// Tells a long OK on an own server's row or a provider's tile from a short
  /// one.
  final _longOk = TvLongPress();

  /// The row or the tile whose options are open.
  TvSpot? _openMenu;

  /// Whether a delete dialog is up, an own server's or a provider's.
  bool _deleting = false;

  /// Where the focus returns once what took it away is gone and the page has
  /// nothing else to keep it on: the row or the tile a menu or a dialog came
  /// from, or the one that took a deleted one's place.
  TvSpot? _landing;

  /// The tile the D-pad opened, null while the page follows the choice in
  /// force; and the tile whose servers are listed, which waits for the D-pad
  /// to stand still so a tile passed over loads nothing.
  Object? _openId;
  Object? _listedId;
  Timer? _settle;

  /// Where the focus stands in the open tile's list, until a key moves it out:
  /// a spot that is no longer built, with the focus fallen back to wherever
  /// Flutter put it, is told from one the user left.
  TvSpot? _listSpot;

  /// The tile the shelf's row stands at while the focus is elsewhere.
  int _holdIndex = 0;

  /// The country the list shows. A notifier of its own, so a step across a
  /// country's border turns the column's items and not the page.
  final _countryInView = ValueNotifier<String?>(null);

  /// What [_placeOf] said of the focus at the last rebuild.
  Object? _focusPlace;

  /// The tile whose last Update failed; the warning stays under its head.
  Object? _failedUpdateId;
  _Model? _model;

  @override
  void initState() {
    super.initState();
    _hub.addListener(_onFocusMoved);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) GlitchFocusVisibility.instance.showAlways();
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    _longOk.cancel();
    _hub
      ..removeListener(_onFocusMoved)
      ..dispose();
    _countryInView.dispose();
    _listScroll.dispose();
    _countryScroll.dispose();
    super.dispose();
  }

  // ───────────────────────── what the page holds ─────────────────────────

  _Model _build(BuildContext context, List<ServerGroup> ordered) {
    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final groups = {for (final group in ordered) group.key: group};
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    final every = allServers(ordered);
    final tiles = shelfTiles(
      context,
      groups: ordered,
      subscriptions: subscriptions,
      home: home,
      pings: watchShelfPings(ref, ordered),
      menuOf:
          (group, name) => providerMenu(
            context,
            provider: group.provider!,
            subscription: null,
            onDetails:
                () => unawaited(
                  _showDetails(group.key, group.provider!.id, name),
                ),
            onDelete:
                () => unawaited(
                  _deleteProvider(
                    group.provider!,
                    name,
                    from: TvSpot(TvZone.tile, group.key),
                  ),
                ),
          ),
    );
    final chosenId = chosenTileId(ordered, home, tiles);

    final model = _Model(
      tiles: tiles,
      chosenId: chosenId,
      groups: groups,
      subscriptions: subscriptions,
      allServers: every,
    );
    final listed = _listedId ?? model.chosenId;
    _describe(
      model,
      tiles.any((tile) => tile.id == listed) ? listed : model.chosenId,
    );
    model.hasPing = switch (model.group) {
      final group? => offersGroupPing(ref, group),
      null => model.hasServers,
    };
    return model;
  }

  /// Opens the group the first run ended on, once (TV177).
  void _openArrival(List<ServerGroup> groups) {
    final arrived =
        groups
            .where(
              (group) => group.provider != null && group.servers.isNotEmpty,
            )
            .firstOrNull;
    if (arrived == null) return;
    _openId = _listedId = arrived.key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(firstServerArrivalProvider.notifier).taken();
    });
  }

  /// Fills [model] with what the tile [id] lists.
  void _describe(_Model model, Object id) {
    model
      ..listId = id
      ..group = null
      ..layout = null
      ..rows = const []
      ..hasAuto = false
      ..hasColumn = false
      ..hasUpdate = false
      ..hasServers = false;
    final scale = context.tokens.metrics.scale;
    final rowHeight = context.tokens.metrics.listRowTall;
    final locale = Localizations.localeOf(context);

    switch (id) {
      case autoTileId:
        model.hasAuto = true;
        model.hasUpdate = model.subscriptions.isNotEmpty;
        model.hasServers = model.allServers.isNotEmpty;
      case final GroupKey key:
        final group = model.groups[key];
        model.group = group;
        if (group == null) return;
        final servers = rankedByPing(id, group.servers);
        // A group across providers is one flat list: no country to jump to.
        final layout = CountryListLayout(
          countries:
              group.kind.poolsAcrossProviders
                  ? [CountryServers(code: '', name: '', servers: servers)]
                  : countriesOf(servers, locale),
          scale: scale,
          rowHeight: rowHeight,
          headHeight: CountryHead.listHeightIn(context),
        );
        model.layout = layout;
        model.rows = layout.servers;
        model.hasServers = servers.isNotEmpty;
        model.hasAuto = group.offersAuto;
        model.hasUpdate =
            group.provider != null &&
            !isEmptySubscription(group) &&
            model.subscriptions[group.provider!.id] != null;
        model.hasColumn =
            layout.countries
                .where((country) => country.code.isNotEmpty)
                .length >
            1;
    }
  }

  Object get _openTileId =>
      _openId != null && _model!.tiles.any((t) => t.id == _openId)
          ? _openId!
          : _model!.chosenId;

  bool get _hasServers => _model?.allServers.isNotEmpty ?? false;

  // ───────────────────────────── the D-pad ──────────────────────────────

  /// Whether an own server's row stays raised: its options are open, or the
  /// focus is about to return to it.
  bool _liftsRow(int serverId) {
    final spot = TvSpot(TvZone.server, serverId);
    return _openMenu == spot || _landing == spot;
  }

  /// Whether the focus is on a server row or about to be: a row's options are
  /// open, a dialog from it is up, or the focus waits to return to it. Every
  /// row keeps both button slots meanwhile, since the focus is off the hub and
  /// the raised row stays drawn with both buttons (TV51, TV52).
  bool get _holdsServerRows {
    if (_hub.current?.onServerRow ?? false) return true;
    return [
      _openMenu,
      _landing,
    ].any((spot) => spot != null && spot.zone == TvZone.server);
  }

  /// The tile that stays raised with no ring: its options are open, or the
  /// focus is about to return to it.
  Object? get _liftedTileId {
    for (final spot in [_openMenu, _landing]) {
      if (spot != null && spot.zone == TvZone.tile) return spot.key;
    }
    return null;
  }

  /// Whether the groups could not be read, so the main column holds the
  /// failure card.
  bool _loadFailed = false;

  /// Whether no server is stored and a subscription that has none is, so the
  /// page is that subscription's.
  bool _onlyEmptySubscriptions = false;

  /// Whether the mascot takes the focus: there is something to connect, or a
  /// session to stop.
  bool _connectTakesFocus = false;

  /// Where Home opens: the mascot, or the main button of a page with no servers.
  TvSpot get _entry {
    if (_hasServers || _loadFailed) return const TvSpot(TvZone.connect);
    return _onlyEmptySubscriptions
        ? TvNoServersBody.updateSpot
        : const TvSpot(TvZone.addConfig);
  }

  /// What stands left of the main column and takes the focus: the mascot, or
  /// the navigation while there is nothing to connect.
  TvSpot get _lead =>
      _connectTakesFocus
          ? const TvSpot(TvZone.connect)
          : TvSpot(TvZone.pill, widget.selected);

  /// The shelf's open tile, or the add tile on a shelf with nothing on it.
  TvSpot get _shelf => TvSpot(TvZone.tile, _openTileId);

  TvSpot? get _firstPoolAction {
    if (_model!.hasUpdate) return const TvSpot(TvZone.update);
    if (_model!.hasPing) return const TvSpot(TvZone.ping);
    return null;
  }

  /// Enter the selected choice, the first server, or an available pool action.
  TvSpot _listEntry() {
    final model = _model!;
    if (_hub.current?.zone == TvZone.tile && model.listId != _openTileId) {
      // The list the D-pad stands on has not loaded yet: ↓ enters that one,
      // not the tile passed over before it.
      _settleList();
      _describe(model, _openTileId);
    }
    if (model.emptySubscription != null) return TvNoServersBody.updateSpot;
    final home = ref.read(homeControllerProvider);
    if (model.hasAuto && _autoInForce(model, home)) return TvAutoRow.spot;
    final listed = model.listId;
    final inForce = model.rows.where(
      (s) => listed is GroupKey && home.choosesServerIn(listed, s.id),
    );
    if (inForce.isNotEmpty) return TvSpot(TvZone.server, inForce.first.id);
    if (model.hasAuto) return TvAutoRow.spot;
    final first = model.rows.firstOrNull;
    return first == null
        ? _firstPoolAction ?? _shelf
        : TvSpot(TvZone.server, first.id);
  }

  bool _autoInForce(_Model model, HomeState home) => switch (model.listId) {
    autoTileId => home.selectedAllProviders,
    final GroupKey key => home.selectedGroupAuto == key,
    _ => false,
  };

  TvSpot? _move(TvSpot from, TvDirection direction) {
    final model = _model!;
    switch (from.zone) {
      case TvZone.pill:
        final destinations = widget.destinations;
        final index = destinations.indexOf(from.key! as ShellDestination);
        return switch (direction) {
          TvDirection.left when index > 0 => TvSpot(
            TvZone.pill,
            destinations[index - 1],
          ),
          TvDirection.right when index < destinations.length - 1 => TvSpot(
            TvZone.pill,
            destinations[index + 1],
          ),
          TvDirection.right =>
            _hasServers || _onlyEmptySubscriptions ? _shelf : null,
          TvDirection.down =>
            _connectTakesFocus ? const TvSpot(TvZone.connect) : _entry,
          _ => null,
        };
      case TvZone.connect:
        final nothingAdded =
            !_hasServers && !_loadFailed && !_onlyEmptySubscriptions;
        return switch (direction) {
          TvDirection.right || TvDirection.down when nothingAdded => _entry,
          TvDirection.up => TvSpot(TvZone.pill, widget.selected),
          TvDirection.right =>
            _loadFailed ? const TvSpot(TvZone.retry) : _shelf,
          TvDirection.down =>
            _loadFailed ? const TvSpot(TvZone.retry) : _listEntry(),
          _ => null,
        };
      case TvZone.retry:
        return switch (direction) {
          TvDirection.up => TvSpot(TvZone.pill, widget.selected),
          TvDirection.left => const TvSpot(TvZone.connect),
          _ => null,
        };
      case TvZone.addConfig:
        return switch (direction) {
          TvDirection.up => TvSpot(TvZone.pill, widget.selected),
          TvDirection.left when _connectTakesFocus => const TvSpot(
            TvZone.connect,
          ),
          _ => null,
        };
      case TvZone.tile || TvZone.addTile:
        final ids = [for (final tile in model.tiles) tile.id];
        final index =
            from.zone == TvZone.addTile ? ids.length : ids.indexOf(from.key!);
        return switch (direction) {
          TvDirection.left when index > 0 => TvSpot(
            TvZone.tile,
            ids[index - 1],
          ),
          TvDirection.left => _lead,
          TvDirection.right when index < ids.length - 1 => TvSpot(
            TvZone.tile,
            ids[index + 1],
          ),
          TvDirection.right when index == ids.length - 1 => const TvSpot(
            TvZone.addTile,
          ),
          TvDirection.up => TvSpot(TvZone.pill, widget.selected),
          TvDirection.down => _listEntry(),
          _ => null,
        };
      case TvZone.fetchServers:
        return switch (direction) {
          TvDirection.left when _hub.isMounted(TvNoServersBody.deleteSpot) =>
            TvNoServersBody.deleteSpot,
          TvDirection.left => _lead,
          TvDirection.up => _shelf,
          TvDirection.right || TvDirection.down => null,
        };
      case TvZone.deleteSubscription:
        return switch (direction) {
          TvDirection.left => _lead,
          TvDirection.right => TvNoServersBody.updateSpot,
          TvDirection.up => _shelf,
          TvDirection.down => null,
        };
      case TvZone.update:
        return switch (direction) {
          TvDirection.left when model.hasAuto => TvAutoRow.spot,
          TvDirection.left => const TvSpot(TvZone.connect),
          TvDirection.right when model.hasPing => const TvSpot(TvZone.ping),
          TvDirection.up => _shelf,
          TvDirection.down => _belowAuto(),
          _ => null,
        };
      case TvZone.ping:
        return switch (direction) {
          TvDirection.left when model.hasUpdate => const TvSpot(TvZone.update),
          TvDirection.left when model.hasAuto => TvAutoRow.spot,
          TvDirection.left => const TvSpot(TvZone.connect),
          TvDirection.up => _shelf,
          TvDirection.down => _belowAuto(),
          _ => null,
        };
      case TvZone.auto:
        return switch (direction) {
          TvDirection.left => const TvSpot(TvZone.connect),
          TvDirection.right => _firstPoolAction,
          TvDirection.up => _shelf,
          TvDirection.down => _belowAuto(),
        };
      case TvZone.country:
        final codes = [
          for (final country in model.namedCountries) country.code,
        ];
        final index = codes.indexOf(from.key! as String);
        return switch (direction) {
          TvDirection.up when index > 0 => TvSpot(
            TvZone.country,
            codes[index - 1],
          ),
          TvDirection.up => _aboveList(),
          TvDirection.down when index < codes.length - 1 => TvSpot(
            TvZone.country,
            codes[index + 1],
          ),
          TvDirection.right => _firstServerOf(from.key! as String),
          TvDirection.left => const TvSpot(TvZone.connect),
          _ => null,
        };
      case TvZone.server || TvZone.favourite || TvZone.serverPing:
        final rows = model.rows;
        final index = rows.indexWhere((s) => s.id == from.key);
        if (index < 0) return null;
        return switch (direction) {
          TvDirection.up when index > 0 => TvSpot(
            from.zone,
            rows[index - 1].id,
          ),
          TvDirection.up => _aboveList(),
          TvDirection.down when index < rows.length - 1 => TvSpot(
            from.zone,
            rows[index + 1].id,
          ),
          TvDirection.left when from.zone == TvZone.favourite => TvSpot(
            TvZone.server,
            from.key,
          ),
          TvDirection.left when from.zone == TvZone.serverPing => TvSpot(
            TvZone.favourite,
            from.key,
          ),
          TvDirection.left => _countryOf(rows[index]),
          TvDirection.right when from.zone == TvZone.server => TvSpot(
            TvZone.favourite,
            from.key,
          ),
          TvDirection.right when from.zone == TvZone.favourite => TvSpot(
            TvZone.serverPing,
            from.key,
          ),
          _ => null,
        };
    }
  }

  /// ← from a row: the column, on the country in view, or the mascot where the
  /// list has none.
  TvSpot _countryOf(SavedServer server) {
    final model = _model!;
    if (!model.hasColumn) return const TvSpot(TvZone.connect);
    final code = model.layout?.countryOfServer(server.id);
    return code == null || code.isEmpty
        ? const TvSpot(TvZone.connect)
        : TvSpot(TvZone.country, code);
  }

  TvSpot _aboveList() {
    final model = _model!;
    return model.hasAuto ? TvAutoRow.spot : _firstPoolAction ?? _shelf;
  }

  TvSpot? _belowAuto() => _rowInView();

  TvSpot? _rowInView() {
    final model = _model!;
    final code = _countryInView.value;
    if (model.hasColumn && code != null) {
      final spot = _firstServerOf(code);
      if (spot != null) return spot;
    }
    return model.rows.isEmpty
        ? null
        : TvSpot(TvZone.server, model.rows.first.id);
  }

  TvSpot? _firstServerOf(String code) {
    final country =
        _model!.countries.where((country) => country.code == code).firstOrNull;
    final first = country?.servers.firstOrNull;
    return first == null ? null : TvSpot(TvZone.server, first.id);
  }

  KeyEventResult _onKeyEvent(TvSpot spot, KeyEvent event) {
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.mediaPlayPause) {
        unawaited(_pingAll());
        return KeyEventResult.handled;
      }
      // ⏩ and ⏪ are the remote's other pair for the next and the previous
      // country (K32).
      final next =
          key == LogicalKeyboardKey.channelUp ||
          key == LogicalKeyboardKey.mediaFastForward;
      final previous =
          key == LogicalKeyboardKey.channelDown ||
          key == LogicalKeyboardKey.mediaRewind;
      if (next || previous) {
        _stepCountry(next ? 1 : -1);
        return KeyEventResult.handled;
      }
    }
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final next = _move(spot, direction);
    if (next != null) _go(next);
    // An arrow with nowhere to go stays: the default traversal would wander
    // to whatever lies nearest.
    return KeyEventResult.handled;
  }

  /// CH+ and CH−: the next and the previous country.
  void _stepCountry(int step) {
    final model = _model!;
    if (!model.hasColumn || !_hub.current!.inPane) return;
    final codes = [for (final country in model.namedCountries) country.code];
    final index = codes.indexOf(_countryInView.value ?? '');
    final next = (index + step).clamp(0, codes.length - 1);
    _go(TvSpot(TvZone.country, codes[next]));
  }

  /// Whether the shelf stands folded into its strip: while the D-pad is on the
  /// rows below the pool controls. A move up unfolds it before the focus can
  /// land on a tile.
  bool _folded = false;

  /// Puts the focus on [spot], first building what it stands on: the shelf
  /// when it is folded, and a row that the lazy list has not built. A node
  /// whose widget is not in the tree cannot take the focus.
  void _go(TvSpot spot) {
    if (!spot.inPane) _listSpot = null;
    if (_folded && !spot.foldsShelf) setState(() => _folded = false);
    if (_hub.isMounted(spot)) {
      _hub.go(spot);
      return;
    }
    final layout = _model?.layout;
    if (spot.onServerRow && layout != null && _listScroll.hasClients) {
      final position = _listScroll.position;
      final offset = layout.offsetOfServer(spot.key! as int);
      _listScroll.jumpTo(
        (offset - position.viewportDimension / 2).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hub.go(spot);
    });
  }

  /// Focus is never lost (K32): where it stands nowhere on Home and nothing
  /// else holds it, it returns to the entry. The mascot is not focusable until
  /// the core has answered, so the first landing may come a few frames in.
  ///
  /// When a refresh removes the focused server, its tile takes the focus.
  void _keepFocus() {
    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    // The menu holds the focus on its own items, outside the hub.
    if (_openMenu != null) return;
    if (_heldOverPage) return;
    if (_landing case final landing? when _hub.isMounted(landing)) {
      // The row stops being lifted, so its name runs again.
      setState(() => _landing = null);
      _go(landing);
      return;
    }
    // Cancel over a Delete that a try took away meanwhile. The focus does not
    // wait for it to come back.
    if (_landing == TvNoServersBody.deleteSpot && !_deleting) _landing = null;
    if (_listSpot case final held? when !_hub.isMounted(held)) {
      _listSpot = null;
      _go(_afterLeaving(held));
      return;
    }
    if (_hub.current != null) return;
    final entry = _entry;
    if (_hub.isMounted(entry)) _hub.go(entry);
  }

  /// Where the focus goes from [gone], a spot of the open list that is no longer
  /// drawn: Delete goes while its subscription is fetched, and both its buttons
  /// once the servers are in, which Connect is then for (TV192).
  TvSpot _afterLeaving(TvSpot gone) {
    if (!_hasServers) return _entry;
    if (gone != TvNoServersBody.updateSpot &&
        gone != TvNoServersBody.deleteSpot) {
      return _shelf;
    }
    final model = _model!;
    if (model.emptySubscription != null) return TvNoServersBody.updateSpot;
    return model.hasServers ? const TvSpot(TvZone.connect) : _shelf;
  }

  /// Something over the page holds the focus, a toast with an action, and gives
  /// it back by itself (K35).
  bool get _heldOverPage {
    final held = FocusManager.instance.primaryFocus;
    final heldIn = held is FocusScopeNode ? null : held?.context;
    return heldIn != null &&
        heldIn.findAncestorStateOfType<_TvHomeState>() == null;
  }

  void _onFocusMoved() {
    // A press of OK that began on the row or tile the focus has left is not a
    // press of the one it arrived on.
    _longOk.cancel();
    final spot = _hub.current;
    if (spot != null && spot.inPane) _listSpot = spot;
    if (spot != null && _model != null) {
      _followFocus(spot);
      _folded = spot.foldsShelf;
    }
    // Rows and countries follow the focus themselves; the page rebuilds only
    // when it changes place (`_placeOf`).
    //
    // A move from one node to another passes through no focus at all, so the
    // page waits for it to land before it counts that as leaving.
    if (spot == null) {
      scheduleMicrotask(_syncFocusPlace);
    } else {
      _syncFocusPlace();
    }
  }

  void _syncFocusPlace() {
    if (!mounted) return;
    final place = _placeOf(_hub.current);
    if (place != _focusPlace) setState(() => _focusPlace = place);
  }

  /// The part of Home the page itself draws that the focus is in.
  Object? _placeOf(TvSpot? spot) => switch (spot?.zone) {
    TvZone.server || TvZone.favourite || TvZone.serverPing => TvZone.server,
    TvZone.country => TvZone.country,
    _ => spot,
  };

  /// What the page does as the focus arrives: a tile opens its servers, a
  /// country turns the list to it, a row names its country.
  void _followFocus(TvSpot spot) {
    final model = _model!;
    switch (spot.zone) {
      case TvZone.tile:
        _openId = spot.key;
        _holdIndex = model.tiles.indexWhere((tile) => tile.id == spot.key);
        _settle?.cancel();
        _settle = Timer(TvLayout.shelfSettle, _settleList);
      case TvZone.country:
        _countryInView.value = spot.key! as String;
        _scrollListToCountry(_countryInView.value!);
        _revealCountry(_countryInView.value!);
        _listedNow();
      case TvZone.server || TvZone.favourite || TvZone.serverPing:
        _countryInView.value = model.layout?.countryOfServer(spot.key! as int);
        _revealServer(spot.key! as int);
        _listedNow();
      case TvZone.connect ||
          TvZone.pill ||
          TvZone.addTile ||
          TvZone.update ||
          TvZone.ping ||
          TvZone.auto ||
          TvZone.fetchServers ||
          TvZone.deleteSubscription ||
          TvZone.addConfig ||
          TvZone.retry:
        _listedNow();
    }
  }

  /// Lists the tile the D-pad stands on.
  void _settleList() {
    _settle?.cancel();
    if (!mounted) return;
    setState(() {
      _listedId = _openId;
      _countryInView.value = null;
      _failedUpdateId = _failedUpdateId == _openId ? _failedUpdateId : null;
    });
  }

  /// A move to anything but another tile settles the list at once.
  void _listedNow() {
    _settle?.cancel();
    _listedId = _openId ?? _listedId;
  }

  void _scrollListToCountry(String code) {
    final layout = _model?.layout;
    if (layout == null || !_listScroll.hasClients) return;
    _scrollTo(_listScroll, layout.offsetOfCountry(code));
  }

  void _scrollTo(ScrollController controller, double target) {
    final position = controller.position;
    final offset = target.clamp(0.0, position.maxScrollExtent);
    if (offset == position.pixels) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpTo(offset);
    } else {
      unawaited(
        controller.animateTo(
          offset,
          duration: TvLayout.focusScroll,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  /// Brings a row the focus has reached wholly into view, clear of the country
  /// head that holds at the top and of the fade at the bottom.
  void _revealServer(int serverId) {
    if (_offsetShowing(serverId) case final offset?) {
      _scrollTo(_listScroll, offset);
    }
  }

  /// In a new order of the servers that were listed the list goes with the ring,
  /// by as little as shows its server whole; with the ring elsewhere it goes with
  /// the country the column marks. The list is laid out where it goes, so the row
  /// with the ring is built there and keeps it.
  void _followOrder({
    required Object? listedBefore,
    CountryListLayout? before,
  }) {
    final layout = _model!.layout;
    if (before == null ||
        layout == null ||
        listedBefore != _model!.listId ||
        !_listScroll.hasClients ||
        keepsOrder(_idsOf(before), _idsOf(layout))) {
      return;
    }
    final spot = _hub.current;
    final position = _listScroll.position;
    final offset =
        spot != null && spot.onServerRow
            ? _offsetShowing(spot.key! as int)
            : switch (_countryInView.value) {
              final code? =>
                layout.offsetOfCountry(code) +
                    math.max(0, position.pixels - before.offsetOfCountry(code)),
              null => null,
            };
    if (offset != null) {
      position.correctPixels(offset.clamp(0, position.maxScrollExtent));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_countryInView.value case final code?) _revealCountry(code);
    });
  }

  static List<int> _idsOf(CountryListLayout layout) => [
    for (final server in layout.servers) server.id,
  ];

  /// The least scroll that shows the row of [serverId] whole, or null where it
  /// is.
  double? _offsetShowing(int serverId) {
    final layout = _model?.layout;
    if (layout == null || !_listScroll.hasClients) return null;
    final scale = layout.scale;
    final room = TvLayout.focusRoom * scale;
    final position = _listScroll.position;
    final top = room + layout.offsetOfServer(serverId);
    final bottom = top + layout.rowHeight;
    final keepAbove = layout.headExtent + room;
    // The scroll view reaches the ring's room below the area's foot, where
    // the fade ends.
    final keepBelow = TvLayout.lazyClearBelow * scale;
    if (top - keepAbove < position.pixels) return top - keepAbove;
    final end = position.pixels + position.viewportDimension;
    return bottom + keepBelow > end
        ? bottom + keepBelow - position.viewportDimension
        : null;
  }

  /// Brings a country of the column wholly into view.
  void _revealCountry(String code) {
    if (!_countryScroll.hasClients) return;
    final scale = context.tokens.metrics.scale;
    final room = TvLayout.focusRoom * scale;
    final index = _model!.namedCountries.indexWhere(
      (country) => country.code == code,
    );
    if (index < 0) return;
    final extent = (TvLayout.countryRow + TvLayout.countryGap) * scale;
    final position = _countryScroll.position;
    final top = room + index * extent;
    final bottom = top + TvLayout.countryRow * scale;
    if (top - room < position.pixels) {
      _scrollTo(_countryScroll, top - room);
    } else if (bottom + room > position.pixels + position.viewportDimension) {
      _scrollTo(_countryScroll, bottom + room - position.viewportDimension);
    }
  }

  /// Back climbs one level: the list to the shelf, the shelf to the mascot,
  /// the mascot to the exit dialog. The navigation is not a level of Home, so
  /// Back from it goes to the mascot.
  void _back() {
    final spot = _hub.current;
    switch (spot?.zone) {
      case null:
      case TvZone.pill:
      case TvZone.tile:
      case TvZone.addTile:
        _go(_entry);
      case TvZone.connect:
      case TvZone.addConfig:
      case TvZone.retry:
        unawaited(_askToExit());
      case TvZone.fetchServers || TvZone.deleteSubscription:
        if (_hasServers) {
          _go(_shelf);
        } else {
          unawaited(_askToExit());
        }
      case TvZone.update ||
          TvZone.ping ||
          TvZone.auto ||
          TvZone.country ||
          TvZone.server ||
          TvZone.favourite ||
          TvZone.serverPing:
        _countryInView.value = null;
        if (_listScroll.hasClients) _listScroll.jumpTo(0);
        _go(_shelf);
    }
  }

  Future<void> _askToExit() async {
    final translations = context.t;
    // A connect under way carries on after the app leaves, as a session does
    // (TV127).
    final vpnStaysOn = switch (ref.read(connectionPhaseProvider)) {
      ConnectionPhase.connected ||
      ConnectionPhase.connecting ||
      ConnectionPhase.switching => true,
      _ => false,
    };
    final exit = await showGlitchDialog(
      context,
      title: translations.home.exit.title,
      body: vpnStaysOn ? translations.home.exit.body : null,
      cancel: translations.common.cancel,
      verb: translations.home.exit.verb,
      icon: context.tokens.icons.exitApp,
      tone: GlitchDialogTone.neutral,
      mode: ShellMode.television,
    );
    if (exit) await ref.read(appExitProvider)();
  }

  // ───────────────────────────── what OK does ─────────────────────────────

  HomeController get _controller => ref.read(homeControllerProvider.notifier);

  Future<void> _pickServer(SavedServer server) async {
    final listed = _model!.listId;
    await pickThroughDisclosure(
      context,
      ref,
      SelectedServer(
        server.id,
        pickedFrom: listed is GroupKey ? pickedFromOf(listed) : null,
      ),
    );
  }

  /// The options of a row or a tile opened or closed. Closed with nothing else
  /// on top of Home (Back, Esc, a tap outside), the focus returns to it.
  void _menuChanged(TvSpot spot, bool isOpen) {
    if (!mounted) return;
    if (!isOpen) _landing = spot;
    setState(() => _openMenu = isOpen ? spot : null);
  }

  /// Rename: the name is typed through the overlay and written as a phone's
  /// inline field writes it.
  Future<void> _renameServer(SavedServer server) async {
    final translations = context.t;
    final repository = ref.read(configRepositoryProvider);
    _landing = TvSpot(TvZone.server, server.id);
    await _remote.type(
      context,
      label: translations.home.rename,
      initialText: serverDisplayName(server),
      commit: (text) async {
        if (text.trim().isEmpty) return const RemoteTypingLeftAlone();
        final result = await repository.renameServer(server.id, text);
        switch (result) {
          case Ok():
            return const RemoteTypingWritten();
          case Err(:final failure):
            return RemoteTypingRefused(failure.localized(translations));
        }
      },
    );
    if (mounted) _returnFocus();
  }

  /// Edit config waits for a new config from another device. The television
  /// draws none of the text: a room can see the screen.
  Future<void> _editServerConfig(SavedServer server) async {
    _landing = TvSpot(TvZone.server, server.id);
    await pushTvEditConfig(context, server);
    if (mounted) _returnFocus();
  }

  Future<void> _shareServer(SavedServer server) async {
    _landing = TvSpot(TvZone.server, server.id);
    await pushTvShareServer(context, server);
    if (mounted) _returnFocus();
  }

  /// Delete asks first, and a delete takes no toast: the ring lands on the row
  /// that took the deleted one's place (TV53), the one above where it was the
  /// last, and on what Home falls back to where nothing is left (TV54).
  Future<void> _deleteServer(SavedServer server) async {
    final rows = _model!.rows;
    final index = rows.indexWhere((row) => row.id == server.id);
    final SavedServer? neighbour;
    if (index < 0) {
      neighbour = null;
    } else if (index + 1 < rows.length) {
      neighbour = rows[index + 1];
    } else if (index > 0) {
      neighbour = rows[index - 1];
    } else {
      neighbour = null;
    }
    _landing = TvSpot(TvZone.server, server.id);
    _deleting = true;
    RowOrderHold.instance.hold(this);
    final bool deleted;
    try {
      deleted = await deleteServer(context, ref, server, undoable: false);
    } finally {
      _deleting = false;
      RowOrderHold.instance.release(this);
    }
    if (!mounted) return;
    if (deleted) {
      _landing = neighbour == null ? null : TvSpot(TvZone.server, neighbour.id);
    }
    _returnFocus();
  }

  /// Details of a subscription: a screen under Home, and Back returns the ring
  /// to the tile.
  Future<void> _showDetails(GroupKey key, int providerId, String name) async {
    _landing = TvSpot(TvZone.tile, key);
    await pushTvSubscriptionDetails(
      context,
      providerId: providerId,
      name: name,
    );
    if (mounted) _returnFocus();
  }

  /// Delete asks first, and Cancel returns to [from]. Auto takes the ring when
  /// the provider leaves (TV57).
  Future<void> _deleteProvider(
    ConfigProvider provider,
    String name, {
    required TvSpot from,
  }) async {
    _landing = from;
    _deleting = true;
    RowOrderHold.instance.hold(this);
    final bool deleted;
    try {
      deleted = await deleteProvider(context, ref, provider, name);
    } finally {
      _deleting = false;
      RowOrderHold.instance.release(this);
    }
    if (!mounted) return;
    if (deleted) {
      _landing = _hasServers ? const TvSpot(TvZone.tile, autoTileId) : _entry;
    }
    _returnFocus();
  }

  /// Rebuilds, and the build's post-frame `_keepFocus` puts the focus where
  /// it is to land once the route or the menu that held it is gone.
  void _returnFocus() {
    if (mounted) setState(() {});
  }

  Future<void> _pickAuto() async {
    await pickThroughDisclosure(context, ref, switch (_model!.listId) {
      final GroupKey key => SelectedBalancer(key),
      _ => const SelectedAllProviders(),
    });
  }

  Future<void> _update() async {
    final model = _model!;
    final id = model.listId;
    final report = repositoryFailureReporter(context);
    final toasts = GlitchToastMessenger.maybeOf(context);
    final translations = context.t;
    var failed = false;
    var refusals = RefreshRefusals.empty;
    switch (id) {
      case autoTileId:
        final result = await _controller.refreshEverySubscription();
        report(result);
        if (result case Ok(:final value)) {
          failed = value.failed > 0;
          refusals = value.refusals;
        }
      case ProviderGroupKey(:final providerId):
        final result = await _controller.refreshSubscription(providerId);
        report(result);
        if (result case Ok(:final value)) {
          failed = value.fetchFailed;
          refusals = value;
        }
      case FavouritesGroupKey():
        return;
    }
    toastRefusals(
      toasts,
      translations,
      refusals,
      subscriptions: model.subscriptions,
    );
    if (mounted) setState(() => _failedUpdateId = failed ? id : null);
  }

  Future<void> _fetchServers(int providerId) async {
    final report = repositoryFailureReporter(context);
    report(await _controller.refreshSubscription(providerId));
  }

  Future<void> _pingAll() async {
    final model = _model!;
    if (!model.hasPing) return;
    final report = repositoryFailureReporter(context);
    switch (model.listId) {
      case autoTileId:
        report(await _controller.measureEveryProviderPings());
      case final GroupKey key:
        await measureGroupPings(context, ref, key);
    }
  }

  // ───────────────────────────── what it draws ────────────────────────────

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final open = _openId ?? _model?.listId;
    final groups = _shelfGroups.watch(ref, open);
    final empty = groups.hasValue && !anyServers(groups.requireValue);
    final settled = groups.hasValue;
    _loadFailed = !settled && groups.hasError;
    if (settled &&
        open is GroupKey &&
        groupIn(groups.requireValue, open) == null) {
      _settle?.cancel();
      _openId = _listedId = autoTileId;
      _landing =
          empty
              ? const TvSpot(TvZone.addConfig)
              : const TvSpot(TvZone.tile, autoTileId);
      _folded = false;
      _listSpot = null;
    } else if (_shelfGroups.keepOpen case final key?) {
      _openId = _listedId = key;
    }
    if (groups.hasValue && ref.watch(firstServerArrivalProvider)) {
      _openArrival(groups.requireValue);
    }
    final loaded = groups.value ?? const <ServerGroup>[];
    final known = _knownGroups;
    if (settled) _knownGroups = {for (final group in loaded) group.key};
    _onlyEmptySubscriptions = emptySubscriptionOfHome(loaded) != null;
    if (_onlyEmptySubscriptions) {
      if (emptySubscriptionInPlaceOf(_openId, loaded, known: known)
          case final turnedTo?) {
        _openId = _listedId = turnedTo;
      }
      if (_landing == const TvSpot(TvZone.addConfig)) _landing = _entry;
    }
    final listedBefore = _model?.listId;
    final layoutBefore = _model?.layout;
    _model = _build(context, groups.value ?? const []);
    _followOrder(listedBefore: listedBefore, before: layoutBefore);
    if (_openId != null) {
      _holdIndex = _model!.tiles.indexWhere((tile) => tile.id == _openTileId);
    }
    _connectTakesFocus = _hasServers || _loadFailed || watchSessionLive(ref);
    if (!_connectTakesFocus && _hub.current?.zone == TvZone.connect) {
      _landing = _entry;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepFocus());
    final current = _hub.current;
    final focusedItem =
        current?.zone == TvZone.pill ? current!.key! as ShellDestination : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: TvLayout.leadWidth * scale,
            child: Column(
              spacing: TvLayout.leadHeadGap * scale,
              children: [
                TvLeadHead(
                  navigation: TvNavigationPill(
                    destinations: widget.destinations,
                    selected: widget.selected,
                    unreadNotifications: widget.unreadNotifications,
                    focused: focusedItem,
                    nodeOf:
                        (destination) =>
                            _hub.node(TvSpot(TvZone.pill, destination)),
                    onKeyEvent:
                        (destination, event) => _onKeyEvent(
                          TvSpot(TvZone.pill, destination),
                          event,
                        ),
                    onSelected: widget.onSelected,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: HomeHero(
                      connectFocus: _hub.node(const TvSpot(TvZone.connect)),
                      connectFocused: _hub.isCurrent(
                        const TvSpot(TvZone.connect),
                      ),
                      dimmed: empty,
                      offlineSaidOnPage: switch (_model!.emptySubscription) {
                        final open? =>
                          watchEmptySubscription(ref, open.id)?.saysOffline ??
                              false,
                        null => false,
                      },
                      animate: widget.animate,
                      onKeyEvent:
                          (event) =>
                              _onKeyEvent(const TvSpot(TvZone.connect), event),
                      onChooseServer: () => _go(_shelf),
                      onAddConfig: widget.onAddConfig,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: TvLayout.gutter * scale),
          Expanded(
            child:
                empty && !_onlyEmptySubscriptions
                    ? Center(
                      child: EmptyState(
                        title: context.t.home.empty.title,
                        description: context.t.home.empty.description,
                        actionLabel: context.t.home.empty.action,
                        mode: ShellMode.television,
                        onAction: widget.onAddConfig,
                        actionFocus: _hub.node(const TvSpot(TvZone.addConfig)),
                        onActionKeyEvent:
                            (event) => _onKeyEvent(
                              const TvSpot(TvZone.addConfig),
                              event,
                            ),
                      ),
                    )
                    : settled
                    ? _MainColumn(state: this)
                    : switch (groups.error) {
                      final Object error => Center(
                        child: StoreFailureCard(
                          error: error,
                          retryFocus: _hub.node(const TvSpot(TvZone.retry)),
                          onRetryKeyEvent:
                              (event) => _onKeyEvent(
                                const TvSpot(TvZone.retry),
                                event,
                              ),
                        ),
                      ),
                      null => const SizedBox.shrink(),
                    },
          ),
        ],
      ),
    );
  }
}

/// The shelf, or its strip once the D-pad is on the rows below the pool
/// controls, and under it the open tile's head and servers.
class _MainColumn extends ConsumerWidget {
  const _MainColumn({required this.state});

  final _TvHomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final model = state._model!;
    final hub = state._hub;
    final folded = state._folded;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final metrics = TvShelfMetrics(
          scale: scale,
          width: width,
          textSize: TvLayout.tileTextSizeOf(context),
        );
        final openId = state._openTileId;
        final longShelf = metrics.length(model.tiles.length) > width;
        final focused = hub.current;
        final focusIndex = switch (focused?.zone) {
          TvZone.tile => model.tiles.indexWhere((t) => t.id == focused!.key),
          TvZone.addTile => model.tiles.length,
          _ => state._holdIndex,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TvLayout.bandGap * scale,
          children: [
            if (folded)
              TvShelfStrip(tiles: model.tiles, openId: openId, width: width)
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: tokens.metrics.spacingXs,
                children: [
                  TvShelf(
                    tiles: model.tiles,
                    hub: hub,
                    width: width,
                    openId: openId,
                    holdIndex: state._holdIndex,
                    addLabel: context.t.accessibility.add,
                    longOk: state._longOk,
                    liftedId: state._liftedTileId,
                    onMenuChanged: state._menuChanged,
                    onKeyEvent: state._onKeyEvent,
                    onSelect: (spot) {
                      if (spot.zone == TvZone.addTile) {
                        state.widget.onAddConfig();
                      } else {
                        state._go(state._listEntry());
                      }
                    },
                  ),
                  if (longShelf)
                    TvShelfThumb(
                      metrics: metrics,
                      tileCount: model.tiles.length,
                      offset: metrics.offsetFor(model.tiles.length, focusIndex),
                    ),
                ],
              ),
            Expanded(child: _Pane(state: state)),
          ],
        );
      },
    );
  }
}

/// The open tile's head, its warning and its list.
class _Pane extends ConsumerWidget {
  const _Pane({required this.state});

  final _TvHomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final model = state._model!;
    final hub = state._hub;
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    final updating = ref.watch(
      homeControllerProvider.select(
        (state) =>
            poolRunsOf(state, id: model.listId, group: model.group).updating,
      ),
    );
    final id = model.listId;
    final group = model.group;
    final provider = group?.provider;
    final subscription =
        provider == null ? null : model.subscriptions[provider.id];
    const updateSpot = TvSpot(TvZone.update);
    const pingSpot = TvSpot(TvZone.ping);

    final name = switch (id) {
      autoTileId => translations.serverSelection.auto.title,
      _ => serverGroupTitle(translations, group!),
    };
    if (model.emptySubscription case final empty?) {
      final tried = watchEmptySubscription(
        ref,
        empty.id,
      )?.triedText(translations);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PoolPaneHead(
            name: name,
            facts: [
              if (tried != null)
                Text(
                  tried,
                  style: tokens.typography.bodyS.copyWith(
                    color: tokens.colors.mutedFg,
                  ),
                ),
            ],
          ),
          Expanded(
            child: TvNoServersBody(
              providerId: empty.id,
              hub: hub,
              onKeyEvent: state._onKeyEvent,
              onUpdate: () => unawaited(state._fetchServers(empty.id)),
              onDelete:
                  () => unawaited(
                    state._deleteProvider(
                      empty,
                      name,
                      from: TvNoServersBody.deleteSpot,
                    ),
                  ),
            ),
          ),
        ],
      );
    }

    final facts = watchPoolFacts(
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
        offersRefresh: false,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PoolPaneHead(
          name: name,
          facts: facts,
          running:
              hub.current?.zone == TvZone.update ||
              hub.current?.zone == TvZone.ping,
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        if (state._failedUpdateId == id) ...[
          GlitchContentWarning(text: translations.subscription.updateFailed),
          SizedBox(height: tokens.metrics.spacingSm),
        ],
        if (model.hasAuto ||
            model.hasUpdate ||
            model.hasPing ||
            model.hasServers) ...[
          Padding(
            padding: EdgeInsets.only(
              right: TvLayout.focusRoom * tokens.metrics.scale,
            ),
            child: Row(
              spacing: tokens.metrics.spacingXs,
              children: [
                if (model.hasAuto)
                  Expanded(
                    child: TvAutoRow(
                      hub: hub,
                      longOk: state._longOk,
                      pingMilliseconds: bestPingOf(
                        ref
                                .watch(autoChoicePoolProvider(group?.key))
                                .value
                                ?.savedServers ??
                            const [],
                      ),
                      selected: state._autoInForce(model, home),
                      onKeyEvent: state._onKeyEvent,
                      onPick: state._pickAuto,
                    ),
                  )
                else
                  const Spacer(),
                if (model.hasUpdate)
                  _PoolAction(
                    focusNode: hub.node(updateSpot),
                    onKeyEvent: (event) => state._onKeyEvent(updateSpot, event),
                    icon: tokens.icons.refresh,
                    label:
                        id == autoTileId
                            ? translations.serverSelection.updateAll
                            : translations.serverSelection.update,
                    loading: updating,
                    onPressed: state._update,
                  ),
                if (model.hasPing)
                  TvKeyRelay(
                    onKeyEvent: (event) => state._onKeyEvent(pingSpot, event),
                    child: SizedBox.square(
                      dimension: tokens.metrics.listRow,
                      child: PingAllButton(
                        group: group?.key,
                        everyProvider: id == autoTileId,
                        restingName: translations.serverSelection.pingAll,
                        focusNode: hub.node(pingSpot),
                        onPressed: state._pingAll,
                      ),
                    ),
                  )
                else if (model.hasServers)
                  SizedBox(height: tokens.metrics.listRow),
              ],
            ),
          ),
          SizedBox(height: TvLayout.rowGap * tokens.metrics.scale),
        ],
        Expanded(child: _ListArea(state: state)),
      ],
    );
  }
}

class _PoolAction extends StatelessWidget {
  const _PoolAction({
    required this.focusNode,
    required this.onKeyEvent,
    required this.icon,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final FocusNode focusNode;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;
  final IconData icon;
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TvKeyRelay(
      onKeyEvent: onKeyEvent,
      child: SizedBox.square(
        dimension: context.tokens.metrics.listRow,
        child: GlitchButton.icon(
          icon: icon,
          semanticLabel: label,
          loading: loading,
          focusNode: focusNode,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// Countries and servers scroll below the pool controls.
class _ListArea extends ConsumerWidget {
  const _ListArea({required this.state});

  final _TvHomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final translations = context.t;
    final model = state._model!;
    final hub = state._hub;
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
    final live = ref.watch(liveConnectionProvider);
    final phase = ref.watch(connectionPhaseProvider);
    final id = model.listId;
    final group = model.group;

    if (group != null && !model.hasServers) {
      return const EmptyPoolBody();
    }

    final actions = TvListActions(
      onKeyEvent: state._onKeyEvent,
      onPickServer: state._pickServer,
      onToggleFavourite:
          (server) => toggleServerFavourite(state.context, state.ref, server),
      onPingServer:
          (server) => measureServerPing(state.context, state.ref, server),
      onEnterCountry: (code) {
        final spot = state._firstServerOf(code);
        if (spot != null) state._go(spot);
      },
      longOk: state._longOk,
      onRename: (server) => unawaited(state._renameServer(server)),
      onEditConfig: (server) => unawaited(state._editServerConfig(server)),
      onShare: (server) => unawaited(state._shareServer(server)),
      onDelete: (server) => unawaited(state._deleteServer(server)),
      onMenuChanged: state._menuChanged,
    );

    final announced =
        ref.watch(statusPhaseProvider) == ConnectionPhase.switching;
    final liveServerId =
        phase == ConnectionPhase.switching
            ? ref.watch(carriedServerProvider)
            : phase == ConnectionPhase.connected &&
                !ref.watch(linkLostProvider) &&
                live is LiveSavedServer
            ? live.server.id
            : null;
    final switchingTo = announced ? home.selectedServerId : null;
    final folded = hub.current?.onServerRow ?? false;
    final slotsHeld = state._holdsServerRows;
    final ownerOf = {
      for (final member in group?.members ?? const <GroupMember>[])
        member.server.id: member.owner,
    };

    Widget row(BuildContext context, SavedServer server) => TvServerRow(
      key: ValueKey(server.id),
      server: server,
      hub: hub,
      actions: actions,
      selected: group != null && home.choosesServerIn(group.key, server.id),
      live: liveServerId == server.id && switchingTo != server.id,
      switching: switchingTo == server.id,
      pinging: home.pingingServers.contains(server.id),
      own: ownerOf[server.id]?.kind == ProviderKind.manual,
      lifted: state._liftsRow(server.id),
      listHeld: slotsHeld,
      providerName:
          group != null && group.kind.namesOwnerOnRows
              ? providerDisplayName(translations, ownerOf[server.id]!)
              : null,
    );

    final list = switch (id) {
      autoTileId => CustomScrollView(
        controller: state._listScroll,
        slivers: const [],
      ),
      _ => CountryServerList(
        layout: model.layout!,
        controller: state._listScroll,
        rowBuilder: row,
        isChosen:
            (server) =>
                group != null &&
                state.ref
                    .read(homeControllerProvider)
                    .choosesServerIn(group.key, server.id),
      ),
    };

    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TvLayout.columnGap * scale,
          children: [
            if (model.hasColumn)
              TvCountryColumn(
                countries: model.countries,
                inView: state._countryInView,
                firstCode: model.namedCountries.firstOrNull?.code,
                folded: folded,
                hub: hub,
                onKeyEvent: state._onKeyEvent,
                onEnter: actions.onEnterCountry,
                controller: state._countryScroll,
              ),
            Expanded(child: TvFocusRoom(child: list)),
          ],
        ),
        TvMoreBelow(scroll: state._listScroll),
      ],
    );
  }
}
