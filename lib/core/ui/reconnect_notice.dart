// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show VoidCallback;

import '../../i18n/translations.g.dart';
import 'glitch_toast.dart';

const _waitingChange = 'waiting change';

void dismissReconnectNotice(GlitchToastMessenger? toasts) =>
    toasts?.dismissTopic(_waitingChange);

/// K16's first toast: a change waits for the next connection, with Reconnect to
/// take it up now. One stands at a time, since one Reconnect takes up every
/// change made before it. [reason] is told in place of the usual words when a
/// Reconnect cannot take the change up. The reason of a Reconnect just [refused]
/// is not told when a newer change has raised its own notice since the press: it
/// can be one that change took away.
///
/// [unasked] is given when the notice comes a while after its change, by itself
/// ([GlitchToastMessenger.show]).
///
/// [toasts] and [translations] are taken before the change is written: the
/// panel it was made in can be gone when the notice is due.
void showReconnectNotice(
  GlitchToastMessenger? toasts,
  Translations translations, {
  required VoidCallback onReconnect,
  String? reason,
  bool refused = false,
  bool Function()? unasked,
}) {
  if (toasts == null) return;
  if (refused && toasts.holdsTopic(_waitingChange)) return;
  final labels = translations.settings.routing;
  toasts
    ..dismissTopic(_waitingChange)
    ..show(
      type: GlitchToastType.warning,
      message: reason ?? labels.appliesOnNextConnection,
      actionLabel: labels.reconnect,
      onAction: onReconnect,
      topic: _waitingChange,
      unasked: unasked,
    );
}
