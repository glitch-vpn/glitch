// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch/app/tapped_notice_source.dart';

/// The notices the platform says were tapped: the one that opened the app, and
/// the ones a test pushes through [controller].
class FakeTappedNoticeSource implements TappedNoticeSource {
  FakeTappedNoticeSource([this.launch]);

  int? launch;
  final controller = StreamController<int>.broadcast();

  @override
  Stream<int> get tapped => controller.stream;

  @override
  Future<int?> takeLaunchNotice() async {
    final noticeId = launch;
    launch = null;
    return noticeId;
  }
}
