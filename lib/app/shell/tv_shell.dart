// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/tv_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/tv_focus.dart';
import '../../features/home/presentation/tv/tv_home.dart';
import 'shell_destination.dart';
import 'tv_lead_head.dart';
import 'tv_navigation_pill.dart';

/// K32's stage: the page inside the title-safe area, 48 at the sides and 27
/// above and below, on the one grid every page stands on. Home draws its own
/// lead column; any other page gets the head (the logo and the navigation)
/// and its body in the main column.
class TvShell extends StatelessWidget {
  const TvShell({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.onAddConfig,
    required this.body,
    this.animateMascot = true,
    this.mascotSeed,
    super.key,
  });

  /// A golden holds the live mascot still at a seed's frame.
  final bool animateMascot;
  final int? mascotSeed;

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final VoidCallback onAddConfig;

  /// The page's body for every destination but Home.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.colors.bg,
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TvLayout.safeHorizontal,
          vertical: TvLayout.safeVertical,
        ),
        child:
            selected == ShellDestination.home
                ? TvHome(
                  destinations: destinations,
                  selected: selected,
                  onSelected: onSelected,
                  onAddConfig: onAddConfig,
                  animateMascot: animateMascot,
                  mascotSeed: mascotSeed,
                )
                : _TvPage(
                  destinations: destinations,
                  selected: selected,
                  onSelected: onSelected,
                  body: body,
                ),
      ),
    );
  }
}

/// A page with the navigation in its lead and its body beside it. ← and → move
/// along the items, ↓ leaves into the body, and Back goes Home.
class _TvPage extends StatefulWidget {
  const _TvPage({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.body,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget body;

  @override
  State<_TvPage> createState() => _TvPageState();
}

class _TvPageState extends State<_TvPage> {
  late final _nodes = {
    for (final destination in widget.destinations)
      destination: FocusNode(debugLabel: 'pill $destination'),
  };

  @override
  void initState() {
    super.initState();
    // The page was chosen from the navigation, which stood on Home and is gone
    // with it: the focus lands on the page's own item.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focus = FocusManager.instance.primaryFocus;
      if (focus == null || focus is FocusScopeNode) {
        _nodes[widget.selected]?.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _onKeyEvent(ShellDestination destination, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final index = widget.destinations.indexOf(destination);
    switch (direction) {
      case TvDirection.left when index > 0:
        _nodes[widget.destinations[index - 1]]!.requestFocus();
      case TvDirection.right when index < widget.destinations.length - 1:
        _nodes[widget.destinations[index + 1]]!.requestFocus();
      case TvDirection.down:
        _nodes[destination]!.focusInDirection(TraversalDirection.down);
      case _:
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onSelected(ShellDestination.home);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: TvLayout.leadWidth * scale,
            child: TvLeadHead(
              navigation: ListenableBuilder(
                listenable: Listenable.merge(_nodes.values.toList()),
                builder:
                    (context, _) => TvNavigationPill(
                      destinations: widget.destinations,
                      selected: widget.selected,
                      focused:
                          _nodes.entries
                              .where((entry) => entry.value.hasPrimaryFocus)
                              .map((entry) => entry.key)
                              .firstOrNull,
                      nodeOf: (destination) => _nodes[destination]!,
                      onKeyEvent: _onKeyEvent,
                      onSelected: widget.onSelected,
                    ),
              ),
            ),
          ),
          SizedBox(width: TvLayout.gutter * scale),
          Expanded(child: widget.body),
        ],
      ),
    );
  }
}
