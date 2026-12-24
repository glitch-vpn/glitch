// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/live_session.dart';
import '../../i18n/translations.g.dart';

/// The status line's words for a phase. `collecting` is the start before the
/// core and the saved servers are known.
String connectionStatusWord(
  Translations translations,
  ConnectionPhase phase, {
  bool collecting = false,

  /// The session's link dropped, or the session was lost with its service
  /// (`linkLostProvider`).
  bool reconnecting = false,

  /// The device has no network under the session.
  bool waitingForNetwork = false,
}) => switch (phase) {
  ConnectionPhase.connected when waitingForNetwork =>
    translations.home.status.waitingForNetwork,
  ConnectionPhase.connected || ConnectionPhase.connecting when reconnecting =>
    translations.connectionInfo.state.reconnecting,
  ConnectionPhase.connected => translations.connectionInfo.state.connected,
  ConnectionPhase.switching => translations.home.status.switching,
  ConnectionPhase.connecting => translations.connectionInfo.state.connecting,
  ConnectionPhase.disconnecting =>
    translations.connectionInfo.state.disconnecting,
  ConnectionPhase.disconnected =>
    collecting
        ? translations.home.status.collecting
        : translations.home.status.notConnected,
  ConnectionPhase.error => translations.connectionInfo.state.error,
};
