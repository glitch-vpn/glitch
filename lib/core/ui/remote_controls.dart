// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

/// What a remote needs of a shared widget, in the things it does there: stands
/// on a control, walks two that stand side by side, and types a field. A shared widget takes a
/// [RemoteControls] as an optional parameter and draws as on a pointer when it
/// is null; the television's screen supplies the implementation
/// (`TvRemoteControls`), so the widget never imports television code or asks
/// the shell.
abstract interface class RemoteControls {
  /// Makes the control [builder] draws a stop for the D-pad; [builder] is told
  /// whether the remote is on it. A stop is [enabled] when told so, and
  /// otherwise when it has an [onSelect]; one enabled without [onSelect] is a
  /// stop OK does nothing on. [radius] is the control's own corner radius,
  /// scaled, or null for the remote's own row radius. [onKeyEvent] sees every key
  /// before OK and answers whether it took it.
  Widget stop({
    required String label,
    required double? radius,
    required Widget Function(bool focused) builder,
    VoidCallback? onSelect,
    bool? enabled,
    bool autofocus = false,
    FocusNode? focusNode,
    KeyEventResult Function(KeyEvent event)? onKeyEvent,
  });

  /// Lets ← and → walk between the two controls of [pair], which stand side by
  /// side in a column the D-pad otherwise walks up and down.
  Widget sideways(Widget pair);

  /// Types a field's value on the remote: shows [initialText] under [label] and
  /// hands what is typed to [commit] until it writes or is cancelled. Answers
  /// whether [commit] wrote. The field keeps its own value and rules.
  Future<bool> type(
    BuildContext context, {
    required String label,
    required RemoteTypingCommit commit,
    String initialText = '',
    bool wide = false,
    bool multiline = false,
  });
}

/// What a field did with the text a remote typed. An empty text is the field's
/// to interpret: it may remove its row ([RemoteTypingWritten]) or write nothing
/// ([RemoteTypingLeftAlone]).
sealed class RemoteTypingOutcome {
  const RemoteTypingOutcome();
}

/// The field took the text; typing ends.
final class RemoteTypingWritten extends RemoteTypingOutcome {
  const RemoteTypingWritten();
}

/// The field took nothing and has nothing to say, as an empty link; typing
/// ends as Cancel does.
final class RemoteTypingLeftAlone extends RemoteTypingOutcome {
  const RemoteTypingLeftAlone();
}

/// The text does not read: typing stays open and the field shows [message].
final class RemoteTypingRefused extends RemoteTypingOutcome {
  const RemoteTypingRefused(this.message);

  final String message;
}

typedef RemoteTypingCommit =
    FutureOr<RemoteTypingOutcome> Function(String text);
