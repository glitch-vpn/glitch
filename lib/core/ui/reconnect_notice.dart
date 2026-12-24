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
/// change made before it.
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
  bool Function()? unasked,
}) {
  if (toasts == null) return;
  final labels = translations.settings.routing;
  toasts
    ..dismissTopic(_waitingChange)
    ..show(
      type: GlitchToastType.warning,
      message: labels.appliesOnNextConnection,
      actionLabel: labels.reconnect,
      onAction: onReconnect,
      topic: _waitingChange,
      unasked: unasked,
    );
}
