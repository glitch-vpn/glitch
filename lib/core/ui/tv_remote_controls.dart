// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import 'remote_controls.dart';
import 'tv_focus.dart';
import 'tv_settings_rows.dart';
import 'tv_typing_overlay.dart';

/// The television's [RemoteControls]: a stop is a [TvFocusBox] with the
/// control inside it, for the eye only, and typing is K34's overlay.
class TvRemoteControls implements RemoteControls {
  const TvRemoteControls();

  @override
  Widget stop({
    required String label,
    required double? radius,
    required Widget Function(bool focused) builder,
    VoidCallback? onSelect,
    bool? enabled,
    bool autofocus = false,
    FocusNode? focusNode,
    KeyEventResult Function(KeyEvent event)? onKeyEvent,
  }) => Builder(
    builder:
        (context) => TvFocusBox(
          label: label,
          focusNode: focusNode,
          radius: radius ?? TvLayout.rowRadius * context.tokens.metrics.scale,
          enabled: enabled ?? onSelect != null,
          autofocus: autofocus,
          onSelect: onSelect,
          onKeyEvent: onKeyEvent,
          builder: (context, focused) => IgnorePointer(child: builder(focused)),
        ),
  );

  @override
  Widget sideways(Widget pair) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (node, event) {
      final step = switch (tvDirectionOf(event)) {
        TvDirection.left => -1,
        TvDirection.right => 1,
        TvDirection.up || TvDirection.down || null => 0,
      };
      if (step == 0) return KeyEventResult.ignored;
      // Within the pair: past its ends lie places sideways never reaches, the
      // band's among them.
      final stops = focusStopsInDrawOrder(node);
      final next = stops.indexOf(FocusManager.instance.primaryFocus!) + step;
      if (next >= 0 && next < stops.length) stops[next].requestFocus();
      return KeyEventResult.handled;
    },
    child: pair,
  );

  @override
  Future<bool> type(
    BuildContext context, {
    required String label,
    required RemoteTypingCommit commit,
    String initialText = '',
    bool wide = false,
    bool multiline = false,
  }) => showTvTypingOverlay(
    context,
    label: label,
    initialText: initialText,
    wide: wide,
    multiline: multiline,
    commit: commit,
  );
}
