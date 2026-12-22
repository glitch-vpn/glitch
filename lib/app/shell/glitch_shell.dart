// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/layout/container_regions.dart';
import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_drawer.dart';
import '../../core/ui/glitch_focus_group.dart';
import '../../core/ui/glitch_sheet.dart';
import '../../core/ui/glitch_status_bar.dart';
import '../../core/ui/pushed_screen_presence.dart';
import '../../core/ui/select_server_button.dart';
import 'bottom_bar.dart';
import 'content_panel.dart';
import 'glitch_top_bar.dart';
import 'play_bar.dart';
import 'shell_destination.dart';
import 'side_rail.dart';

class GlitchShell extends StatelessWidget {
  const GlitchShell({
    required this.selected,
    required this.onSelected,
    required this.body,
    required this.onToggleTheme,
    this.play,
    this.fullWidthBody = false,
    this.homeFillsItsPlace = false,
    this.statusBar,
    this.statusBarHeight = 0,
    this.hotspotShown = false,
    this.onAdd,
    this.onScanQr,
    this.onNotifications,
    this.unreadNotifications = false,
    this.onDragWindow,
    this.onMinimize,
    this.onClose,
    super.key,
  });

  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget body;
  final VoidCallback onToggleTheme;

  /// Home with Play's button, which stands beside the bar's pill on every tab
  /// (K42), or null for the Home with the mascot. The phone's shell only.
  final Widget? play;

  /// The phone shell's body takes the window's whole width, not the sheet's
  /// column: a tablet held upright draws Home with Play across its width (LB1).
  final bool fullWidthBody;

  /// The simple desktop's Home draws a list that fills its place, with no
  /// button to keep centred, so an open drawer lies over it as over every other
  /// page instead of sliding it.
  final bool homeFillsItsPlace;

  /// The simple desktop's bottom-status-bar, across the window under the rail
  /// and the body, or null where none is drawn. The drawer ends above it and a
  /// dialog's scrim covers it.
  final Widget? statusBar;

  /// What [statusBar] takes of the window's height, already scaled. The shell
  /// does not know what draws the bar, so the caller states the room it takes.
  final double statusBarHeight;

  /// The desktop rail carries the Wi-Fi hotspot's destination (K2).
  final bool hotspotShown;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;

  final VoidCallback? onNotifications;
  final bool unreadNotifications;

  /// The window's own: given on the desktop shells, which draw no system frame.
  final VoidCallback? onDragWindow;
  final VoidCallback? onMinimize;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final mode = context.shellMode;
    final desktopScope = mode.isDesktopScope;
    final metrics = context.tokens.metrics;
    // `padding` changes on every frame of the keyboard's climb and would
    // rebuild the page under a sheet each time; `viewPadding` does not.
    final topInset =
        MediaQuery.viewPaddingOf(context).top +
        GlitchTopBar.heightFor(mode, metrics);
    final railEdge = metrics.rail;
    final destinations = ShellDestination.of(mode, hotspotShown: hotspotShown);

    return _PushedScreenHost(
      builder:
          (context, pushed) => _scaffold(
            context,
            mode: mode,
            topInset: topInset,
            railEdge: railEdge,
            columnWidth:
                fullWidthBody
                    ? double.infinity
                    : GlitchSheet.maxWidth * metrics.scale,
            destinations: destinations,
            // A pushed screen draws its own header: on the phone it takes the
            // top bar's place, and the desktop's bar carries the window's
            // controls.
            hideTopBar: pushed && !desktopScope,
          ),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required ShellMode mode,
    required double topInset,
    required double railEdge,
    required double columnWidth,
    required List<ShellDestination> destinations,
    required bool hideTopBar,
  }) {
    final desktopScope = mode.isDesktopScope;
    final footed = statusBar != null;
    final corners = contentPanelCorners(
      context.tokens.metrics.roundDialog,
      footed: footed,
    );

    return Scaffold(
      backgroundColor: context.tokens.colors.bg,
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Column(
          children: [
            // A `SafeArea` pads itself and leaves the inset in the `MediaQuery`
            // its siblings read, so the body below takes the status bar a second
            // time unless it is told the bar already paid it. A pushed screen
            // pays the inset itself, behind its own header's fill.
            if (!hideTopBar)
              GlitchFocusGroup(
                order: GlitchShellFocusOrder.topBar,
                child: _StatusBarStrip(
                  child: SafeArea(
                    bottom: false,
                    child: _TopBar(
                      mode: mode,
                      onAdd: onAdd,
                      onScanQr: onScanQr,
                      onNotifications: onNotifications,
                      unreadNotifications: unreadNotifications,
                      onDragWindow: onDragWindow,
                      onMinimize: onMinimize,
                      onClose: onClose,
                    ),
                  ),
                ),
              ),
            Expanded(
              child:
                  desktopScope
                      // A dialog dims everything under the top bar; a drawer only
                      // what is right of the rail's drawn edge, so the rail stays
                      // live beside it.
                      ? ContainerRegionInset(
                        region: ContainerRegion.dialog,
                        insets: EdgeInsets.only(top: topInset),
                        child: ContainerRegionInset(
                          region: ContainerRegion.drawer,
                          corners: corners,
                          insets: EdgeInsets.only(
                            top: topInset,
                            left: railEdge,
                            bottom: statusBar == null ? 0 : statusBarHeight,
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    GlitchFocusGroup(
                                      order: GlitchShellFocusOrder.rail,
                                      child: GlitchSideRail(
                                        destinations: destinations,
                                        selected: selected,
                                        onSelected: onSelected,
                                        onToggleTheme: onToggleTheme,
                                      ),
                                    ),
                                    Expanded(
                                      child: GlitchFocusGroup(
                                        order: GlitchShellFocusOrder.page,
                                        child: ContentPanel(
                                          corners: corners,
                                          footed: footed,
                                          child: _DrawerStrip(
                                            slidesUnderDrawer:
                                                mode ==
                                                    ShellMode.desktopSimple &&
                                                selected ==
                                                    ShellDestination.home &&
                                                !homeFillsItsPlace,
                                            child: SafeArea(
                                              top: false,
                                              child: body,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (statusBar case final bar?)
                                GlitchFocusGroup(
                                  order: GlitchShellFocusOrder.statusBar,
                                  child: bar,
                                ),
                            ],
                          ),
                        ),
                      )
                      // The notification centre stands under the top bar, which
                      // keeps its bell live to close it (UM5).
                      : ContainerRegionInset(
                        region: ContainerRegion.drawer,
                        insets: EdgeInsets.only(top: topInset),
                        child: _PhonePage(
                          // Read above the scaffold, which takes the keyboard's
                          // inset off what its body sees.
                          barShown:
                              MediaQuery.viewInsetsOf(context).bottom == 0,
                          destinations: destinations,
                          columnWidth: columnWidth,
                          selected: selected,
                          onSelected: onSelected,
                          play: play,
                          body: body,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The phone's page and the bar floating over its foot: the pill alone, or the
/// pill with Home with Play's button beside it or over it.
class _PhonePage extends StatelessWidget {
  const _PhonePage({
    required this.barShown,
    required this.destinations,
    required this.columnWidth,
    required this.selected,
    required this.onSelected,
    required this.body,
    this.play,
  });

  /// False while a keyboard is up.
  final bool barShown;
  final List<ShellDestination> destinations;
  final double columnWidth;
  final ShellDestination selected;
  final ValueChanged<ShellDestination> onSelected;
  final Widget body;
  final Widget? play;

  @override
  Widget build(BuildContext context) {
    final play = this.play;

    Widget stack({required bool floats}) => BottomBarPlayScope(
      floats: floats,
      child: Stack(
        children: [
          Positioned.fill(
            child: GlitchFocusGroup(
              order: GlitchShellFocusOrder.page,
              // A wide window in portrait keeps the phone's content in one
              // column the sheet's width, centred; the header and the
              // navigation keep the screen's.
              child: Center(
                child: ConstrainedBox(
                  // Tight, and clamped to the window by the parent, so the body
                  // is never given less.
                  constraints: BoxConstraints.tightFor(
                    width: columnWidth,
                    height: double.infinity,
                  ),
                  child: SafeArea(top: false, child: body),
                ),
              ),
            ),
          ),
          // The bar rides on the keyboard's edge, over the field being typed
          // into, so it gives way while one is up.
          if (barShown)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlitchFocusGroup(
                order: GlitchShellFocusOrder.bottomBar,
                child: SafeArea(
                  child:
                      play == null
                          ? GlitchBottomBar(
                            destinations: destinations,
                            selected: selected,
                            onSelected: onSelected,
                          )
                          : PlayBar(
                            destinations: destinations,
                            selected: selected,
                            onSelected: onSelected,
                            play: play,
                            floats: floats,
                          ),
                ),
              ),
            ),
        ],
      ),
    );

    if (play == null) return stack(floats: false);
    return LayoutBuilder(
      builder:
          (context, constraints) => stack(
            floats:
                !PlayBar.fits(
                  context,
                  width: constraints.maxWidth,
                  destinations: destinations,
                ),
          ),
    );
  }
}

/// Holds the [PushedScreenPresence] of the page body and rebuilds [builder]
/// when a pushed screen enters or leaves it.
class _PushedScreenHost extends StatefulWidget {
  const _PushedScreenHost({required this.builder});

  final Widget Function(BuildContext context, bool pushed) builder;

  @override
  State<_PushedScreenHost> createState() => _PushedScreenHostState();
}

class _PushedScreenHostState extends State<_PushedScreenHost> {
  final _presence = PushedScreenPresence();

  @override
  void dispose() {
    _presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PushedScreenScope(
    presence: _presence,
    child: ListenableBuilder(
      listenable: _presence,
      builder: (context, _) => widget.builder(context, _presence.any),
    ),
  );
}

/// The home slides left with an open drawer on the simple desktop; every other
/// page stays put.
class _DrawerStrip extends StatelessWidget {
  const _DrawerStrip({required this.slidesUnderDrawer, required this.child});

  final bool slidesUnderDrawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!slidesUnderDrawer) return child;

    final metrics = context.tokens.metrics;
    final drawerWidth = GlitchDrawer.width * metrics.scale;
    final contentWidth = SelectServerButton.maxWidth * metrics.scale;
    final progress =
        ContainerRegions.maybeOf(context)?.drawerProgress ??
        const AlwaysStoppedAnimation(0.0);

    // The same element chain whether or not a drawer is open, so the page keeps
    // its state, its tab and its context while the drawer slides it.
    return LayoutBuilder(
      builder: (context, constraints) {
        // The home's own page padding (`HomeScreen`), which the content keeps
        // clear of the body's edge.
        final roomToTheEdge =
            (constraints.maxWidth - contentWidth) / 2 - metrics.spacingMd;
        final slide = math.min(drawerWidth / 2, math.max(0.0, roomToTheEdge));

        return ValueListenableBuilder<double>(
          valueListenable: progress,
          builder:
              (context, value, child) => Transform.translate(
                offset: Offset(-slide * value, 0),
                child: child,
              ),
          child: child,
        );
      },
    );
  }
}

/// The top bar's `surface` carried up under the phone's status bar (SM1).
class _StatusBarStrip extends StatelessWidget {
  const _StatusBarStrip({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GlitchStatusBar(
    child: ColoredBox(color: context.tokens.colors.surface, child: child),
  );
}

/// The top bar, which a desktop dialog leaves outside its scrim: its actions
/// are held while the dialog is open and the window's own controls stay live.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.mode,
    required this.onAdd,
    required this.onScanQr,
    required this.onNotifications,
    required this.unreadNotifications,
    required this.onDragWindow,
    required this.onMinimize,
    required this.onClose,
  });

  final ShellMode mode;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onNotifications;
  final bool unreadNotifications;
  final VoidCallback? onDragWindow;
  final VoidCallback? onMinimize;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return ContainerOpenBuilder(
      kind: ContainerKind.dialog,
      builder:
          (context, held) => GlitchTopBar(
            mode: mode,
            onAdd: held ? null : onAdd,
            onScanQr: held ? null : onScanQr,
            onNotifications: held ? null : onNotifications,
            unreadNotifications: unreadNotifications,
            onDragWindow: onDragWindow,
            onMinimize: onMinimize,
            onClose: onClose,
          ),
    );
  }
}
