// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/settings_repository.dart';

/// Holds the read of the connect's record until [open], which is the window
/// between a relaunch and the answer of the store: what asks for the live
/// tunnel's servers in it has to wait rather than find none.
class GatedSettings extends SettingsRepository {
  GatedSettings(super.db);

  final _gate = Completer<void>();

  void open() => _gate.complete();

  @override
  Future<List<int>?> readConnectedServerIds() async {
    await _gate.future;
    return super.readConnectedServerIds();
  }

  @override
  Future<({List<int>? serverIds, SessionProxy? proxy})>
  readConnectedSession() async {
    await _gate.future;
    return super.readConnectedSession();
  }
}

class GatedPreferenceRead extends SettingsRepository {
  GatedPreferenceRead(super.db);

  Future<AppPreferences>? nextRead;
  bool readHeld = false;

  @override
  Future<AppPreferences> read() {
    final held = nextRead;
    if (held == null) return super.read();
    nextRead = null;
    readHeld = true;
    return held;
  }
}

/// Whether [asked] has answered by the time the event queue drains, which says
/// whether it waited on something held open.
Future<bool> answeredByNow(Future<Object?> asked) async {
  var answered = false;
  unawaited(asked.then((_) => answered = true));
  await pumpEventQueue();
  return answered;
}
