// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch/core/ui/remote_controls.dart';

/// One stop a shared widget asked a [FakeRemoteControls] for.
/// [enabled] is what the widget passed, null when it left it to [onSelect].
typedef AskedStop = ({String label, bool? enabled, bool hasSelect});

/// A [RemoteControls] that draws every control as it is and records the stops
/// it was asked for.
class FakeRemoteControls implements RemoteControls {
  final stops = <AskedStop>[];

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
  }) {
    stops.add((label: label, enabled: enabled, hasSelect: onSelect != null));
    return builder(false);
  }

  @override
  Widget sideways(Widget pair) => pair;

  @override
  Future<bool> type(
    BuildContext context, {
    required String label,
    required RemoteTypingCommit commit,
    String initialText = '',
    bool wide = false,
    bool multiline = false,
  }) async => false;
}
