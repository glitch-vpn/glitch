// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell/shell_destination.dart';
import '../../../../app/shell/tv_lead_head.dart';
import '../../../../app/shell/tv_navigation_pill.dart';
import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/glitch_container_route.dart';
import '../../../../core/ui/glitch_dialog.dart';
import '../../../../core/ui/keyboard_focus.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/live_session.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/live_node.dart';
import 'tv_focus_hub.dart';
import 'tv_hero.dart';

/// K32 and K33: Android TV's Home, one page. At the left the lead column (the
/// logo, the navigation, the mascot and what it connects); at the right the
/// main column.
///
/// The D-pad is moved by spot, never by position: [_move] holds the order the
/// design writes on K32, and Back climbs the chain one level at a time.
class TvHome extends ConsumerStatefulWidget {
  const TvHome({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.onAddConfig,
    super.key,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final VoidCallback onAddConfig;

  @override
  ConsumerState<TvHome> createState() => _TvHomeState();
}

class _TvHomeState extends ConsumerState<TvHome> {
  final _hub = TvFocusHub();

  @override
  void initState() {
    super.initState();
    _hub.addListener(_rebuild);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) GlitchFocusVisibility.instance.showAlways();
    });
  }

  @override
  void dispose() {
    _hub
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Focus is never lost (K32): where it stands nowhere on Home and nothing
  /// else holds it, it returns to the entry. The mascot is not focusable until
  /// the core has answered, so the first landing may come a few frames in.
  void _keepFocus() {
    if (!mounted || _hub.current != null) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final entry = _entry;
    if (_hub.isMounted(entry)) _hub.go(entry);
  }

  bool get _hasServers =>
      anyServers(ref.read(configGroupsProvider).value ?? const []);

  /// Where Home opens: the mascot, or the one button of the empty state.
  TvSpot get _entry =>
      _hasServers
          ? const TvSpot(TvZone.mascot)
          : const TvSpot(TvZone.addConfig);

  /// The spot the shelf's open tile stands on, null while there is no shelf.
  TvSpot? get _shelf => null;

  TvSpot? _move(TvSpot from, TvDirection direction) {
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
          TvDirection.right => _shelf,
          TvDirection.down => _entry,
          _ => null,
        };
      case TvZone.mascot:
        return switch (direction) {
          TvDirection.up => TvSpot(TvZone.pill, widget.selected),
          TvDirection.right => _shelf,
          _ => null,
        };
      case TvZone.addConfig:
        return direction == TvDirection.up
            ? TvSpot(TvZone.pill, widget.selected)
            : null;
      default:
        return null;
    }
  }

  KeyEventResult _onKeyEvent(TvSpot spot, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final next = _move(spot, direction);
    if (next != null) _hub.go(next);
    // An arrow with nowhere to go stays: the default traversal would wander
    // to whatever lies nearest.
    return KeyEventResult.handled;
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
        _hub.go(_entry);
      case TvZone.mascot:
      case TvZone.addConfig:
        _askToExit();
      default:
        _hub.go(_shelf ?? _entry);
    }
  }

  Future<void> _askToExit() async {
    final translations = context.t;
    final connected =
        ref.read(connectionPhaseProvider) == ConnectionPhase.connected;
    final exit = await showGlitchDialog(
      context,
      title: translations.home.exit.title,
      body: connected ? translations.home.exit.body : null,
      cancel: translations.common.cancel,
      verb: translations.home.exit.verb,
      icon: context.tokens.icons.exitApp,
      tone: GlitchDialogTone.neutral,
      mode: ShellMode.television,
    );
    if (exit) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final groups = ref.watch(configGroupsProvider);
    final empty = groups.hasValue && !anyServers(groups.requireValue);
    final current = _hub.current;
    WidgetsBinding.instance.addPostFrameCallback((_) => _keepFocus());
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
              children: [
                TvLeadHead(
                  navigation: TvNavigationPill(
                    destinations: widget.destinations,
                    selected: widget.selected,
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
                    child: TvHero(
                      mascotFocus: _hub.node(const TvSpot(TvZone.mascot)),
                      dimmed: empty,
                      onKeyEvent:
                          (event) =>
                              _onKeyEvent(const TvSpot(TvZone.mascot), event),
                      onChooseServer: () {
                        final shelf = _shelf;
                        if (shelf != null) _hub.go(shelf);
                      },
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
                empty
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
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
