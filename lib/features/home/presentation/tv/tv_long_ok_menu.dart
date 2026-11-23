// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/ui/glitch_options_menu.dart';
import '../../../../core/ui/tv_focus.dart';
import 'tv_focus_hub.dart';

/// A row or a tile of the TV home that chooses on a short OK and, when it has
/// [items], opens them as F18 on a long OK or the Menu key.
///
/// The one place the remote's options are wired, so a server's row and a
/// provider's tile open, close and report the same way. [builder] draws the
/// element and hangs [onKeyEvent] on its focus node; the menu's anchor is the
/// element itself.
class TvLongOkMenu extends StatefulWidget {
  const TvLongOkMenu({
    required this.spot,
    required this.hub,
    required this.longOk,
    required this.onShort,
    required this.onKeyEvent,
    required this.onMenuChanged,
    required this.builder,
    this.items,
    this.endAligned = true,
    super.key,
  });

  final TvSpot spot;
  final TvFocusHub hub;
  final TvLongPress longOk;

  /// What a short OK does.
  final VoidCallback onShort;

  /// Every other key, as the page that owns the D-pad's order answers it.
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;

  /// The menu opened, with the way to close it, or closed, with none.
  final void Function(TvSpot spot, VoidCallback? close) onMenuChanged;

  /// The options; null for an element with none, where a long OK is a short.
  final List<GlitchMenuItem>? items;

  /// The panel's right edge on the element's, rather than its left edge.
  final bool endAligned;

  final Widget Function(
    BuildContext context,
    KeyEventResult Function(KeyEvent event) onKeyEvent,
  )
  builder;

  @override
  State<TvLongOkMenu> createState() => _TvLongOkMenuState();
}

class _TvLongOkMenuState extends State<TvLongOkMenu> {
  final _menu = GlitchMenuController();
  bool _open = false;

  @override
  void dispose() {
    // An element that leaves under its open menu takes the menu with it, which
    // then reports no close of its own.
    if (_open) {
      final spot = widget.spot;
      final onMenuChanged = widget.onMenuChanged;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onMenuChanged(spot, null),
      );
    }
    super.dispose();
  }

  void _openOptions() {
    // A long OK that outlasted a move of the D-pad opens nothing.
    if (widget.hub.isCurrent(widget.spot)) {
      _menu.open(focusFirst: true, endAligned: widget.endAligned);
    }
  }

  KeyEventResult _onKeyEvent(KeyEvent event) {
    final result = widget.longOk.handle(
      event,
      onShort: widget.onShort,
      onLong: widget.items == null ? null : _openOptions,
    );
    if (result == KeyEventResult.handled) return result;
    return widget.onKeyEvent(widget.spot, event);
  }

  @override
  Widget build(BuildContext context) {
    final element = widget.builder(context, _onKeyEvent);
    final items = widget.items;
    if (items == null) return element;

    return GlitchRowMenu(
      controller: _menu,
      safeInset: TvLayout.safeArea,
      items: items,
      onOpenChanged: (open) {
        _open = open;
        widget.onMenuChanged(widget.spot, open ? _menu.close : null);
      },
      child: element,
    );
  }
}
