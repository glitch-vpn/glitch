// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/live_session.dart' show ConnectionPhase;
import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'connect_look.dart';
import 'glitch_interaction.dart';
import 'keyboard_focus.dart';

/// Connect on Home, whatever it wears: all the behaviour, with the [look]
/// drawing (`docs/map/app-ui.md`, *Connect and its looks*).
class ConnectButton extends StatefulWidget {
  const ConnectButton({
    required this.phase,
    required this.look,
    required this.slotWidth,
    this.reconnecting = false,
    this.onPressed,
    this.seed,
    this.animate = true,
    this.still = false,
    this.dimmed = false,
    this.remoteFocus,
    super.key,
  });

  /// F4's `dimmed`, drawn on the no-servers home.
  static const dimmedOpacity = 0.6;

  /// What a tap does while [blocked] (disconnecting): nothing, except that a
  /// remote's focus needs a handler to keep it, since a control with none
  /// would drop the focus.
  static VoidCallback? tapWhile({
    required bool blocked,
    required bool hasRemote,
    required VoidCallback? onPressed,
  }) => blocked ? (hasRemote ? () {} : null) : onPressed;

  final ConnectionPhase phase;

  /// The session is connected and its link is lost: the look draws connecting,
  /// and the press disconnects as it does while connected (K9).
  final bool reconnecting;
  final ConnectLook look;

  /// F4's D: the width of the slot the button stands in, which the look sizes
  /// itself from.
  final double slotWidth;
  final VoidCallback? onPressed;

  /// Pins the look's own randomness, for a picture that repeats.
  final int? seed;

  /// False freezes the look's motion on a settled frame, for a picture of the
  /// state.
  final bool animate;

  /// Reduce motion's variant: the look stands still in every state (K40).
  final bool still;
  final bool dimmed;

  /// A remote's focus (K32): the node the D-pad holds, drawn as focused
  /// whenever it has the primary focus, key or not.
  final FocusNode? remoteFocus;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> {
  bool _hovered = false;
  bool _pressed = false;

  String _semanticLabel(Translations translations) => switch (widget.phase) {
    ConnectionPhase.connected => translations.accessibility.disconnect,
    ConnectionPhase.error => translations.accessibility.retry,
    ConnectionPhase.connecting => translations.accessibility.cancelConnection,
    ConnectionPhase.switching => translations.accessibility.cancelSwitching,
    ConnectionPhase.disconnecting => translations.accessibility.disconnecting,
    ConnectionPhase.disconnected => translations.accessibility.connect,
  };

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final remote = widget.remoteFocus;
    // A press ends a connect in progress, so connecting answers hover, press
    // and focus like every state; only disconnecting takes none (K9).
    final blocked = widget.phase == ConnectionPhase.disconnecting;
    final layout = look.layout(
      slotWidth: widget.slotWidth,
      scale: context.tokens.metrics.scale,
    );
    ConnectLookState lookState(ConnectFocus focus) => ConnectLookState(
      phase: widget.phase,
      reconnecting: widget.reconnecting,
      layout: layout,
      hovered: _hovered && !blocked,
      pressed: _pressed && !blocked,
      focus: focus,
      hasRemote: remote != null,
      animate: widget.animate,
      still: widget.still,
      seed: widget.seed,
    );

    return Opacity(
      opacity: widget.dimmed ? ConnectButton.dimmedOpacity : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Semantics(
            button: true,
            label: _semanticLabel(context.t),
            child: GlitchKeyboardFocus(
              includeSemantics: false,
              builder:
                  (context, keyboardFocused) => InkWell(
                    focusNode: remote,
                    customBorder: look.hitShape,
                    onTap: ConnectButton.tapWhile(
                      blocked: blocked,
                      hasRemote: remote != null,
                      onPressed: widget.onPressed,
                    ),
                    mouseCursor: glitchClickCursor,
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    onHighlightChanged:
                        (value) => setState(() => _pressed = value),
                    onHover: (value) => setState(() => _hovered = value),
                    child:
                        remote == null
                            ? _ConnectBody(
                              look: look,
                              state: lookState(
                                keyboardFocused
                                    ? ConnectFocus.keyboard
                                    : ConnectFocus.none,
                              ),
                            )
                            : ListenableBuilder(
                              listenable: remote,
                              builder:
                                  (context, _) => _ConnectBody(
                                    look: look,
                                    state: lookState(
                                      remote.hasPrimaryFocus
                                          ? ConnectFocus.remote
                                          : ConnectFocus.none,
                                    ),
                                  ),
                            ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The look's picture in its box and its own repaint boundary, with the room
/// round it and F1's ring where the look has no focus mark of its own.
class _ConnectBody extends StatelessWidget {
  const _ConnectBody({required this.look, required this.state});

  final ConnectLook look;
  final ConnectLookState state;

  @override
  Widget build(BuildContext context) {
    final layout = state.layout;
    Widget art = RepaintBoundary(
      child: SizedBox(
        width: layout.art.width,
        height: layout.art.height,
        child: ExcludeSemantics(child: look.build(context, state)),
      ),
    );
    if (layout.focusRingRadius case final radius?) {
      art = GlitchFocusRing.around(
        visible: state.focused,
        radius: radius,
        round: true,
        child: art,
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: layout.verticalPadding),
      child: art,
    );
  }
}
