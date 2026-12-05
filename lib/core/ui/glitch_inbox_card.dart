// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_surface.dart';
import 'glitch_focus_group.dart';
import 'glyph_slot.dart';

/// The action at the foot of an inbox card: an F1 secondary compact button.
class InboxAction {
  const InboxAction({required this.label, required this.onPressed});

  final String label;

  /// Null draws the button disabled.
  final VoidCallback? onPressed;
}

/// F8's inbox card as the notification centre draws it (K30, K46). The title is
/// one line, then the unread dot's 16 slot and the dismiss ×; the [body], a
/// widget in `body` `strong-muted`, wraps in full above a `surface3` line; the footer keeps the compact button's height
/// with or without an action. An unread card is `surface2` with a `border` ring
/// and a dot that pulses twice when the card first appears; a read one is
/// `surface` with a `surface3` ring and keeps the dot's slot.
///
/// A notice the app writes itself carries an [icon] of 16 before the title, in
/// [iconColor]; a provider's announcement never does, so its text cannot pass
/// for the app's. [warning] is the content warning's look, `accent-bg-yellow`
/// in a `warning-mark` ring, read or not. [detail] is a line the app adds under
/// the body in `body-s` `muted-fg`.
class GlitchInboxCard extends StatelessWidget {
  const GlitchInboxCard({
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.dismissLabel,
    required this.unreadLabel,
    required this.onDismiss,
    this.remote = false,
    this.pulses = true,
    this.icon,
    this.iconColor,
    this.warning = false,
    this.detail,
    this.action,
    super.key,
  });

  static const iconSize = 16.0;
  static const dotSlot = 16.0;
  static const dotSize = 8.0;
  static const pulseRingSize = 12.0;

  final String title;
  final Widget? body;
  final String time;
  final bool unread;
  final String dismissLabel;

  /// What a screen reader says of the unread dot.
  final String unreadLabel;

  /// Whether the unread dot pulses as the card first appears; a card that is
  /// built again while its list scrolls stands still.
  final bool pulses;
  final VoidCallback? onDismiss;
  final bool remote;
  final IconData? icon;
  final Color? iconColor;
  final bool warning;
  final Widget? detail;
  final InboxAction? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final scale = metrics.scale;
    final radius = BorderRadius.circular(metrics.roundCard);

    // A sliver merges a card's text and its buttons into one label, so the
    // buttons lose their actions. The boundary keeps each button a node of
    // its own. On the television the row is that node and takes its label
    // from the card, so only the button is a boundary: the row reads the
    // text, and the button stays a control.
    final card = GlitchFocusGroup(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color:
              warning
                  ? colors.accentBgYellow
                  : unread
                  ? colors.surface2
                  : colors.surface,
          borderRadius: radius,
        ),
        child: DecoratedBox(
          decoration: surfaceRing(
            warning
                ? colors.warningMark
                : unread
                ? colors.border
                : colors.surface3,
            radius,
            scale,
          ),
          position: DecorationPosition.foreground,
          child: Padding(
            padding: EdgeInsets.all(metrics.spacingSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacingXs,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: warning ? colors.border : colors.surface3,
                        width: scale,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: metrics.spacingXs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spacingXs,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: remote ? metrics.iconButtonDense : 0,
                          ),
                          child: Row(
                            spacing: metrics.spacingXs,
                            children: [
                              if (icon != null)
                                GlyphSlot(
                                  icon: icon!,
                                  size: iconSize,
                                  color: iconColor ?? colors.mutedFg,
                                ),
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.typography.label.copyWith(
                                    color: colors.fg,
                                  ),
                                ),
                              ),
                              SizedBox.square(
                                dimension: dotSlot * scale,
                                child:
                                    unread
                                        ? Semantics(
                                          label: unreadLabel,
                                          child: _UnreadDot(pulses: pulses),
                                        )
                                        : null,
                              ),
                              if (!remote)
                                GlitchButton.dismiss(
                                  icon: tokens.icons.close,
                                  semanticLabel: dismissLabel,
                                  onPressed: onDismiss,
                                ),
                            ],
                          ),
                        ),
                        if (body case final body?)
                          DefaultTextStyle.merge(
                            style: tokens.typography.body.copyWith(
                              color: colors.strongMuted,
                            ),
                            child: body,
                          ),
                        if (detail case final detail?)
                          DefaultTextStyle.merge(
                            style: tokens.typography.bodyS.copyWith(
                              color: colors.mutedFg,
                            ),
                            child: detail,
                          ),
                      ],
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: metrics.controlCompact,
                  ),
                  child: Row(
                    spacing: metrics.spacingXs,
                    children: [
                      Expanded(
                        child: Text(
                          time,
                          style: tokens.typography.codeS.copyWith(
                            color: colors.mutedFg,
                          ),
                        ),
                      ),
                      if (action case final action?) _action(action),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (remote) return card;
    return Semantics(container: true, explicitChildNodes: true, child: card);
  }

  /// On the television the row reads the card, so the action is its own boundary.
  Widget _action(InboxAction action) {
    final button = GlitchButton.secondary(
      label: action.label,
      onPressed: action.onPressed,
      size: GlitchButtonSize.compact,
    );
    if (!remote) return button;
    return Semantics(container: true, child: button);
  }
}

/// The unread dot: 8 in `accent-pink`, in a ring of 12 that scales 1 → 1.6 and
/// fades .5 → .15 over 0.9s, twice, then stands (F11). With reduced motion the
/// ring stays.
class _UnreadDot extends StatefulWidget {
  const _UnreadDot({required this.pulses});

  final bool pulses;

  @override
  State<_UnreadDot> createState() => _UnreadDotState();
}

class _UnreadDotState extends State<_UnreadDot>
    with SingleTickerProviderStateMixin {
  static const _pulse = Duration(milliseconds: 900);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _pulse,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.pulses && !MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat(count: 2);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final ring = GlitchInboxCard.pulseRingSize * scale;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              // 0 → .5 of the cycle grows and fades, .5 → 1 returns.
              final peak = 1 - (_controller.value * 2 - 1).abs();
              return Opacity(
                opacity: 0.5 - 0.35 * peak,
                child: Transform.scale(
                  scale: 1 + 0.6 * peak,
                  child: Container(
                    width: ring,
                    height: ring,
                    decoration: BoxDecoration(
                      color: colors.accentPink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            width: GlitchInboxCard.dotSize * scale,
            height: GlitchInboxCard.dotSize * scale,
            decoration: BoxDecoration(
              color: colors.accentPink,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
