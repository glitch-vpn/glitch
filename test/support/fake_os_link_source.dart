// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn/app/os_link_source.dart';

/// The links the platform hands the app: the one it started with, and the
/// ones a test pushes through [controller].
class FakeOsLinkSource implements OsLinkSource {
  FakeOsLinkSource([this.initial]);

  String? initial;
  final controller = StreamController<String>.broadcast();

  @override
  Stream<String> get links => controller.stream;

  @override
  Future<String?> takeInitialLink() async {
    final link = initial;
    initial = null;
    return link;
  }
}
