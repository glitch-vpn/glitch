// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import 'bottom_bar.dart';
import 'glitch_top_bar.dart';
import 'connect_action_button.dart';
import 'shell_destination.dart';
import 'side_rail.dart';

class GlitchShell extends StatelessWidget {
  const GlitchShell({
    required this.selected,
    required this.onSelected,
    required this.body,
    required this.railExpanded,
    required this.onToggleRail,
    required this.onToggleTheme,
    this.connectAction,
    this.onConnectPressed,
    this.onAdd,
    this.onScanQr,
    this.onDragWindow,
    this.onMinimize,
    this.onClose,
    super.key,
  });

  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget body;
  final bool railExpanded;
  final VoidCallback onToggleRail;
  final VoidCallback onToggleTheme;
  final ConnectAction? connectAction;
  final VoidCallback? onConnectPressed;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;

  /// The window's own: given on the desktop shells, which draw no system frame.
  final VoidCallback? onDragWindow;
  final VoidCallback? onMinimize;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final mode = context.shellMode;
    return Scaffold(
      backgroundColor: context.tokens.colors.bg,
      body: Column(
        children: [
          // A `SafeArea` pads itself and leaves the inset in the `MediaQuery`
          // its siblings read, so the body below takes the status bar a second
          // time unless it is told the bar already paid it.
          SafeArea(
            bottom: false,
            child: GlitchTopBar(
              mode: mode,
              onAdd: onAdd,
              onScanQr: onScanQr,
              onDragWindow: onDragWindow,
              onMinimize: onMinimize,
              onClose: onClose,
            ),
          ),
          Expanded(
            child:
                mode.isDesktop
                    ? Row(
                      children: [
                        GlitchSideRail(
                          destinations: ShellDestination.values,
                          selected: selected,
                          onSelected: onSelected,
                          expanded: railExpanded,
                          onToggleExpanded: onToggleRail,
                          onToggleTheme: onToggleTheme,
                        ),
                        Expanded(child: SafeArea(top: false, child: body)),
                      ],
                    )
                    : Stack(
                      children: [
                        Positioned.fill(
                          child: SafeArea(top: false, child: body),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: SafeArea(
                            child: GlitchBottomBar(
                              destinations: ShellDestination.values,
                              selected: selected,
                              onSelected: onSelected,
                              connectAction: connectAction,
                              onConnectPressed: onConnectPressed,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}
