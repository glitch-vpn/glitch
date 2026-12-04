// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/tv_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/tv_focus.dart';
import 'shell_destination.dart';
import 'tv_lead_head.dart';
import 'tv_navigation_pill.dart';

/// K32's stage: the page inside the title-safe area, 48 at the sides and 27
/// above and below, on the one grid every page stands on. [home] draws its own
/// lead column; any other page gets the head (the logo and the navigation)
/// and its body in the main column.
class TvShell extends StatelessWidget {
  const TvShell({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.home,
    required this.body,
    this.lead,
    this.unreadNotifications = false,
    super.key,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;

  /// The Home page, which stands on the grid by itself.
  final Widget home;

  /// The page's body for every destination but Home.
  final Widget body;
  final bool unreadNotifications;

  /// What the page keeps in the lead column under the navigation, such as
  /// Settings' sections. It registers the element the D-pad enters the page on
  /// through [TvPageScope].
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.colors.bg,
      body: Padding(
        padding: TvLayout.safeArea,
        child:
            selected == ShellDestination.home
                ? home
                : _TvPage(
                  destinations: destinations,
                  selected: selected,
                  onSelected: onSelected,
                  lead: lead,
                  body: body,
                  unreadNotifications: unreadNotifications,
                ),
      ),
    );
  }
}

/// What a page beside the navigation reaches the shell through.
class TvPageScope extends InheritedWidget {
  const TvPageScope({
    required this.leadEntry,
    required this.focusBody,
    required this.focusNavigation,
    required this.bodyBack,
    required super.child,
    super.key,
  });

  /// The element of the lead column the D-pad enters the page on: ↓ and OK in
  /// the navigation land there, and Back from the body returns there. The lead
  /// sets it while it is built.
  final ValueNotifier<FocusNode?> leadEntry;

  /// Puts the focus on the body's first control, where → from the lead goes.
  /// Read when the key is pressed, since a body may draw its rows after its
  /// first frame.
  final VoidCallback focusBody;

  /// Puts the focus on the navigation's active item.
  final VoidCallback focusNavigation;

  /// What Back does while the body holds a level of its own, such as a choice
  /// opened in place, in place of climbing to the lead. The body sets it while
  /// the level is open and clears it when it closes.
  final ValueNotifier<VoidCallback?> bodyBack;

  static TvPageScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TvPageScope>();
    assert(scope != null, 'a TV page scope is above every page but Home');
    return scope!;
  }

  @override
  bool updateShouldNotify(TvPageScope oldWidget) => false;
}

/// A page with the navigation in its lead and its body beside it. ← and →
/// move along the items; OK and ↓ enter the page, on the lead's entry or else
/// the body's first control. Back climbs from the body to the lead, from the
/// lead to the navigation, and from the navigation Home; a body with a level
/// open takes it first.
class _TvPage extends StatefulWidget {
  const _TvPage({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.lead,
    required this.body,
    required this.unreadNotifications,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget? lead;
  final Widget body;
  final bool unreadNotifications;

  @override
  State<_TvPage> createState() => _TvPageState();
}

class _TvPageState extends State<_TvPage> {
  late final _nodes = {
    for (final destination in widget.destinations)
      destination: FocusNode(debugLabel: 'pill $destination'),
  };
  final _leadEntry = ValueNotifier<FocusNode?>(null);
  final _bodyBack = ValueNotifier<VoidCallback?>(null);
  final _leadRegion = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'lead',
  );
  final _bodyRegion = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
    debugLabel: 'body',
  );

  @override
  void initState() {
    super.initState();
    // The page was chosen from the navigation, which stood on Home and is gone
    // with it: the focus enters the page, or lands on the page's own item when
    // the page has nothing to hold it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focus = FocusManager.instance.primaryFocus;
      if (focus == null || focus is FocusScopeNode) _enterPageOrStay();
    });
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _leadRegion.dispose();
    _bodyRegion.dispose();
    _leadEntry.dispose();
    _bodyBack.dispose();
    super.dispose();
  }

  /// Puts the focus on the lead's entry, else on the body's first control.
  /// False where the page has neither.
  bool _enterPage() {
    final entry = _leadEntry.value;
    if (entry != null && entry.context != null) {
      entry.requestFocus();
      return true;
    }
    final first = _firstControlOfBody();
    first?.requestFocus();
    return first != null;
  }

  void _focusBody() => _firstControlOfBody()?.requestFocus();

  FocusNode? _firstControlOfBody() =>
      _bodyRegion.descendants
          .where((node) => node.canRequestFocus && !node.skipTraversal)
          .firstOrNull;

  void _enterPageOrStay() {
    if (!_enterPage()) _nodes[widget.selected]?.requestFocus();
  }

  void _focusNavigation() => _nodes[widget.selected]?.requestFocus();

  /// A choice from the navigation: the page changes, and once it has drawn the
  /// focus goes in.
  void _choose(ShellDestination destination) {
    widget.onSelected(destination);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _enterPageOrStay();
    });
  }

  void _back() {
    if (_bodyBack.value case final back?) {
      back();
      return;
    }
    final inNavigation = _nodes.values.any((node) => node.hasFocus);
    final entry = _leadEntry.value;
    if (inNavigation || entry == null) {
      widget.onSelected(ShellDestination.home);
    } else if (_leadRegion.hasFocus) {
      _focusNavigation();
    } else {
      entry.requestFocus();
    }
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
        if (!_enterPage()) {
          _nodes[destination]!.focusInDirection(TraversalDirection.down);
        }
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
        if (!didPop) _back();
      },
      child: TvPageScope(
        leadEntry: _leadEntry,
        focusBody: _focusBody,
        focusNavigation: _focusNavigation,
        bodyBack: _bodyBack,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: TvLayout.leadWidth * scale,
              child: Column(
                children: [
                  TvLeadHead(
                    navigation: ListenableBuilder(
                      listenable: Listenable.merge(_nodes.values.toList()),
                      builder:
                          (context, _) => TvNavigationPill(
                            destinations: widget.destinations,
                            selected: widget.selected,
                            unreadNotifications: widget.unreadNotifications,
                            focused:
                                _nodes.entries
                                    .where(
                                      (entry) => entry.value.hasPrimaryFocus,
                                    )
                                    .map((entry) => entry.key)
                                    .firstOrNull,
                            nodeOf: (destination) => _nodes[destination]!,
                            onKeyEvent: _onKeyEvent,
                            onSelected: _choose,
                          ),
                    ),
                  ),
                  if (widget.lead case final lead?) ...[
                    SizedBox(height: TvLayout.leadHeadGap * scale),
                    Expanded(child: Focus(focusNode: _leadRegion, child: lead)),
                  ],
                ],
              ),
            ),
            SizedBox(width: TvLayout.gutter * scale),
            Expanded(child: Focus(focusNode: _bodyRegion, child: widget.body)),
          ],
        ),
      ),
    );
  }
}
