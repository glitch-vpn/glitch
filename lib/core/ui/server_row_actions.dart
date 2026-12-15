// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'badges/server_ping_badge.dart';
import 'glitch_button.dart';
import 'glitch_interaction.dart';
import 'glitch_loader.dart';
import 'glitch_options_menu.dart';
import 'keyboard_focus.dart';

/// The favourite's star, F1's two-position icon-btn: the outline off, the
/// filled star on, labelled for a screen reader by what a press does.
class FavouriteToggle extends StatelessWidget {
  const FavouriteToggle({
    required this.on,
    required this.onPressed,
    this.lit = false,
    this.dense = false,
    super.key,
  });

  final bool on;
  final VoidCallback onPressed;
  final bool lit;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final icons = context.tokens.icons;
    final labels = context.t.accessibility;

    return GlitchButton.toggle(
      on: on,
      onIcon: icons.favourite,
      offIcon: icons.favouriteOutline,
      lit: lit,
      dense: dense,
      semanticLabel: on ? labels.removeFavourite : labels.addFavourite,
      onPressed: onPressed,
    );
  }
}

/// The desktop's actions cell of a server line, inside its surface: the
/// favourite's star, 8, the ⋮. The line is lit under the pointer, while the
/// keyboard stands on it or on one of the two, and while the menu is open; the
/// star then shows, and the ⋮, and a favourite's filled star stays. Both stay in
/// the tree and focusable while hidden, so Tab reaches them and shows them.
/// [dense] is the table's 24 star, off it the drawer's icon-btn. [outlineAtRest]
/// keeps the outline star showing on a line that was just unstarred and stays
/// in place, so the same star can put the mark back.
class ServerRowActions extends StatefulWidget {
  const ServerRowActions({
    required this.favourite,
    required this.menuItems,
    required this.menu,
    required this.onToggleFavourite,
    this.dense = false,
    this.outlineAtRest = false,
    super.key,
  });

  final bool favourite;
  final List<GlitchMenuItem> menuItems;

  /// Opens the ⋮'s panel from the row: a right click.
  final GlitchMenuController menu;
  final VoidCallback onToggleFavourite;
  final bool dense;
  final bool outlineAtRest;

  /// The width a list's rows give their actions, so that Auto's empty slot
  /// holds the pings at the servers' edge.
  static double width(GlitchMetrics metrics, {required bool dense}) =>
      (dense ? metrics.iconButtonDense : metrics.iconButton) +
      metrics.spacingXs +
      GlitchOptionsMenu.triggerSize * metrics.scale;

  @override
  State<ServerRowActions> createState() => _ServerRowActionsState();
}

class _ServerRowActionsState extends State<ServerRowActions> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final line = GlitchInteraction.of(context);

    return GlitchKeyboardFocus(
      includeSemantics: false,
      builder: (context, focusedWithin) {
        final lit = line.hovered || line.focused || focusedWithin || _menuOpen;

        return Row(
          spacing: metrics.spacingXs,
          children: [
            SizedBox.square(
              dimension:
                  widget.dense ? metrics.iconButtonDense : metrics.iconButton,
              child: AnimatedOpacity(
                duration: GlitchMotion.stateDuration,
                curve: GlitchMotion.stateCurve,
                alwaysIncludeSemantics: true,
                opacity:
                    lit || widget.favourite || widget.outlineAtRest ? 1 : 0,
                child: FavouriteToggle(
                  on: widget.favourite,
                  lit: lit,
                  dense: widget.dense,
                  onPressed: widget.onToggleFavourite,
                ),
              ),
            ),
            AnimatedOpacity(
              duration: GlitchMotion.stateDuration,
              curve: GlitchMotion.stateCurve,
              alwaysIncludeSemantics: true,
              opacity: lit ? 1 : 0,
              child: GlitchOptionsMenu(
                items: widget.menuItems,
                controller: widget.menu,
                endAligned: true,
                onOpenChanged: (open) => setState(() => _menuOpen = open),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A pointer server row's text and actions (K42, LS2 and LS8). The ping is in
/// the title line; the pulse opens beside the star when the row is lit. The
/// pulse stays in the tree and focusable while closed, so Tab reaches it and
/// opens it. Its options open by a right click on the row.
class PointerServerRowContent extends StatelessWidget {
  const PointerServerRowContent({
    required this.titleAndProtocol,
    required this.favourite,
    required this.onToggleFavourite,
    required this.onPing,
    required this.serverId,
    required this.pingMilliseconds,
    this.pinging = false,
    this.pendingPing = false,
    super.key,
  });

  /// The width the ping figure keeps at least, so the pings share a right edge.
  static const pingWidth = 40.0;

  /// How long the pulse takes to open: a layout change (`docs/code-style.md`
  /// §1.5).
  static const pulseDuration = Duration(milliseconds: 180);

  final Widget Function(Widget ping) titleAndProtocol;
  final bool favourite;
  final VoidCallback onToggleFavourite;
  final VoidCallback onPing;
  final int serverId;
  final int? pingMilliseconds;

  /// The server's own ping runs: the pulse shows the loader, or the ping's slot
  /// does where the line is at rest.
  final bool pinging;

  /// A run that includes this server is open and its result has not arrived:
  /// the loader holds the ping's slot until it does.
  final bool pendingPing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final line = GlitchInteraction.of(context);

    return GlitchKeyboardFocus(
      includeSemantics: false,
      builder: (context, focusedWithin) {
        final lit = line.hovered || line.focused || focusedWithin;
        final loading = pendingPing || (pinging && !lit);

        return Row(
          children: [
            titleAndProtocol(
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: pingWidth * metrics.scale,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  child:
                      loading
                          ? GlitchLoader(
                            bars: 3,
                            height: PingBadge.loaderHeight * metrics.scale,
                          )
                          : ServerPingBadge(
                            serverId: serverId,
                            storedMilliseconds: pingMilliseconds,
                          ),
                ),
              ),
            ),
            SizedBox(width: metrics.spacingSm),
            SizedBox.square(
              dimension: metrics.iconButton,
              child: AnimatedOpacity(
                duration: GlitchMotion.stateDuration,
                curve: GlitchMotion.stateCurve,
                alwaysIncludeSemantics: true,
                opacity: lit || favourite ? 1 : 0,
                child: FavouriteToggle(
                  on: favourite,
                  lit: lit,
                  onPressed: onToggleFavourite,
                ),
              ),
            ),
            // Reserve the pulse slot so revealing it cannot move the ping.
            SizedBox(
              width: metrics.spacingXs + metrics.iconButton,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ClipRect(
                  clipper: _RingReachClipper(GlitchFocusRing.reach(metrics)),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: lit ? 1 : 0),
                    duration: pulseDuration,
                    curve: Curves.easeOut,
                    builder:
                        (context, widthFactor, child) => Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: widthFactor,
                          child: child,
                        ),
                    child: Padding(
                      padding: EdgeInsets.only(left: metrics.spacingXs),
                      child: GlitchButton.icon(
                        icon: tokens.icons.measurePing,
                        semanticLabel:
                            context.t.serverSelection.serverMenu.checkPing,
                        mutedGlyph: true,
                        loading: pinging,
                        onPressed: onPing,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Clips to the pulse's box widened by the focus ring's reach, so the ring of
/// the button inside shows whole while the box around it is the pulse's own.
class _RingReachClipper extends CustomClipper<Rect> {
  const _RingReachClipper(this.reach);

  final double reach;

  @override
  Rect getClip(Size size) => (Offset.zero & size).inflate(reach);

  @override
  bool shouldReclip(_RingReachClipper oldClipper) => oldClipper.reach != reach;
}
