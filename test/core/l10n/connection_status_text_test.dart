// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/connection_status_text.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/i18n/translations.g.dart';

void main() {
  final translations = AppLocale.en.translations;

  test('words each phase as the status line does', () {
    final expected = {
      ConnectionPhase.connected: translations.connectionInfo.state.connected,
      ConnectionPhase.connecting: translations.connectionInfo.state.connecting,
      ConnectionPhase.disconnecting:
          translations.connectionInfo.state.disconnecting,
      ConnectionPhase.disconnected: translations.home.status.notConnected,
      ConnectionPhase.switching: translations.home.status.switching,
      ConnectionPhase.error: translations.connectionInfo.state.error,
    };
    for (final entry in expected.entries) {
      expect(connectionStatusWord(translations, entry.key), entry.value);
    }
  });

  test('says collecting only before a session exists', () {
    expect(
      connectionStatusWord(
        translations,
        ConnectionPhase.disconnected,
        collecting: true,
      ),
      translations.home.status.collecting,
    );
    expect(
      connectionStatusWord(
        translations,
        ConnectionPhase.connected,
        collecting: true,
      ),
      translations.connectionInfo.state.connected,
    );
  });

  test('says Reconnecting with the link lost and with the session lost', () {
    for (final phase in [
      ConnectionPhase.connected,
      ConnectionPhase.connecting,
    ]) {
      expect(
        connectionStatusWord(translations, phase, reconnecting: true),
        translations.connectionInfo.state.reconnecting,
      );
    }
  });
}
