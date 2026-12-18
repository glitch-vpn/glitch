// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/tv_layout.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/glitch_inbox_card.dart';
import '../../core/ui/keyboard_focus.dart';
import '../../core/ui/selectable_button_semantics.dart';
import '../../core/ui/tv_focus.dart';
import '../../i18n/translations.g.dart';
import 'shell_destination.dart';

/// F5 on the television: the `compact` pill that stands in the lead column.
/// It names one item at a time (`labelFollowsFocus`): the active one at rest,
/// the one the D-pad holds while it is in the pill, with the ring. The active
/// item keeps its fill and glyph meanwhile.
class TvNavigationPill extends StatelessWidget {
  const TvNavigationPill({
    required this.destinations,
    required this.selected,
    required this.focused,
    required this.nodeOf,
    required this.onKeyEvent,
    required this.onSelected,
    this.unreadNotifications = false,
    super.key,
  });

  final List<ShellDestination> destinations;
  final ShellDestination selected;

  /// The item the D-pad holds, or null while it is elsewhere.
  final ShellDestination? focused;
  final FocusNode Function(ShellDestination destination) nodeOf;
  final KeyEventResult Function(ShellDestination destination, KeyEvent event)
  onKeyEvent;
  final ValueChanged<ShellDestination> onSelected;
  final bool unreadNotifications;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Container(
      height: TvLayout.pillHeight * scale,
      padding: EdgeInsets.all(TvLayout.pillPadding * scale),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(tokens.metrics.roundPill),
        border: Border.all(color: colors.border, width: scale),
        boxShadow: [tokens.effects.navigationPill],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: TvLayout.pillGap * scale,
        children: [
          for (final destination in destinations)
            _Item(
              destination: destination,
              active: destination == selected,
              unread:
                  unreadNotifications &&
                  destination == ShellDestination.settings,
              focused: destination == focused,
              named:
                  focused == null
                      ? destination == selected
                      : destination == focused,
              node: nodeOf(destination),
              onKeyEvent: (event) => onKeyEvent(destination, event),
              onSelected: () => onSelected(destination),
            ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.active,
    required this.unread,
    required this.focused,
    required this.named,
    required this.node,
    required this.onKeyEvent,
    required this.onSelected,
  });

  final ShellDestination destination;
  final bool active;
  final bool unread;
  final bool focused;
  final bool named;
  final FocusNode node;
  final KeyEventResult Function(KeyEvent event) onKeyEvent;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final foreground = active ? colors.bg : colors.fg;
    final fill = switch ((active, focused)) {
      (true, _) => colors.accentBlueFg,
      (_, true) => colors.surface2,
      _ => colors.bg,
    };

    return SelectableButtonSemantics(
      label:
          unread
              ? '${destination.label(context.t)}, ${context.t.notificationCentre.unread}'
              : destination.label(context.t),
      selected: active,
      onTap: onSelected,
      // The ring is part of the item, not an overlay's: the item changes its
      // width in the frame the focus moves, and a ring placed a frame later
      // stays round the old size. The gap between items is wider than the
      // ring's reach, so no neighbour covers it.
      child: Focus(
        focusNode: node,
        onKeyEvent: (_, event) {
          if (isTvSelect(event)) {
            onSelected();
            return KeyEventResult.handled;
          }
          return onKeyEvent(event);
        },
        child: GlitchFocusRing.around(
          visible: focused,
          radius: TvLayout.pillItem / 2 * scale,
          child: Container(
            height: TvLayout.pillItem * scale,
            constraints: BoxConstraints(minWidth: TvLayout.pillItem * scale),
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
            decoration: BoxDecoration(
              color: active || focused ? fill : null,
              borderRadius: BorderRadius.circular(metrics.roundPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: metrics.spacingXs,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GlyphSlot(
                      icon: destination.icon(tokens.icons),
                      size: TvLayout.pillIcon,
                      color: foreground,
                    ),
                    if (unread)
                      PositionedDirectional(
                        top: -2 * metrics.focusWidth,
                        end: -2 * metrics.focusWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: fill,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(metrics.focusWidth),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.accentPink,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: GlitchInboxCard.dotSize * scale,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (named)
                  Text(
                    destination.label(context.t),
                    maxLines: 1,
                    style: tokens.typography.labelS.copyWith(color: foreground),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
