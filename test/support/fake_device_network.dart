// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch/data/net/device_network.dart';

class FakeDeviceNetwork implements DeviceNetwork {
  FakeDeviceNetwork({this.offline = false});

  bool offline;
  final _changes = StreamController<bool>.broadcast(sync: true);

  void leave() {
    offline = true;
    _changes.add(true);
  }

  void arrive() {
    offline = false;
    _changes.add(false);
  }

  @override
  Future<bool> isOffline() async => offline;

  @override
  Stream<void> get arrivals => _changes.stream.where((offline) => !offline);

  @override
  Stream<bool> get offlineChanges => _changes.stream;
}
