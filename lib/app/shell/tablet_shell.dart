// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/container_regions.dart';
import '../../core/layout/tablet_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_focus_group.dart';
import '../../i18n/translations.g.dart';
import 'bottom_bar.dart';
import 'glitch_top_bar.dart';
import 'glitch_wordmark.dart';
import 'shell_destination.dart';

/// K36's stage: the page inside the system's bars, and over it the band. The
/// band holds the logo over the lead column, on the mascot's axis, and over the
/// main column the F5 pill at its start and Add, QR and the bell at its end. Nothing in it scrolls away,
/// so a finger reaches it from anywhere. [page] is what stands under it, and
/// lays out the lead and main columns itself ([TabletPage]).
class TabletShell extends StatelessWidget {
  const TabletShell({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.page,
    this.onAdd,
    this.onScanQr,
    this.onNotifications,
    this.unreadNotifications = false,
    super.key,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget page;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onNotifications;
  final bool unreadNotifications;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    // `padding` changes on every frame of the keyboard's climb; `viewPadding`
    // does not.
    final bars = MediaQuery.viewPaddingOf(context);
    final tablet = TabletLayout.of(context);

    return _DrawerRegion(
      child: Scaffold(
        // The keyboard belongs to a drawer's field, which the region above lifts
        // clear of it; the page keeps its size under the scrim (TB15).
        resizeToAvoidBottomInset: false,
        backgroundColor: tokens.colors.bg,
        body: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tablet.side,
              bars.top + tablet.edge,
              tablet.side,
              bars.bottom + tablet.edge,
            ),
            child: Column(
              spacing: tablet.edge,
              children: [
                GlitchFocusGroup(
                  order: GlitchShellFocusOrder.topBar,
                  child: SizedBox(
                    height: tablet.band,
                    child: Row(
                      spacing: tablet.gutter,
                      children: [
                        SizedBox(
                          width: tablet.lead,
                          child: const Center(child: GlitchWordmark()),
                        ),
                        Expanded(
                          child: Row(
                            spacing: tokens.metrics.spacingMd,
                            children: [
                              GlitchBottomBar(
                                destinations: destinations,
                                selected: selected,
                                onSelected: onSelected,
                                inline: true,
                              ),
                              const Spacer(),
                              GlitchButton.icon(
                                icon: tokens.icons.add,
                                semanticLabel: context.t.accessibility.add,
                                onPressed: onAdd,
                              ),
                              GlitchButton.icon(
                                icon: tokens.icons.scanQr,
                                semanticLabel: context.t.accessibility.scanQr,
                                onPressed: onScanQr,
                              ),
                              HeaderBell(
                                unread: unreadNotifications,
                                onPressed: onNotifications,
                                ground: tokens.colors.bg,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: GlitchFocusGroup(
                    order: GlitchShellFocusOrder.page,
                    child: page,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Seats the right drawer between the status bar and the keyboard (TB15), so
/// its title, its field and its footer stay in view. It reads the keyboard
/// above the shell's `Scaffold`, which consumes it, and holds nothing but the
/// inset, so a frame of the keyboard's climb does not rebuild the page.
class _DrawerRegion extends StatelessWidget {
  const _DrawerRegion({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ContainerRegionInset(
    region: ContainerRegion.drawer,
    insets: EdgeInsets.only(
      top: MediaQuery.viewPaddingOf(context).top,
      bottom: MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: child,
  );
}

/// A page under the band: the lead column and the main column beside it, each
/// as tall as the page.
class TabletPage extends StatelessWidget {
  const TabletPage({required this.lead, required this.main, super.key});

  final Widget lead;
  final Widget main;

  @override
  Widget build(BuildContext context) {
    final tablet = TabletLayout.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tablet.gutter,
      children: [
        SizedBox(width: tablet.lead, child: GlitchFocusGroup(child: lead)),
        Expanded(child: GlitchFocusGroup(child: main)),
      ],
    );
  }
}
