// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// The app's clock: the one place the wall clock is read. Whatever counts a
/// time reads this, directly or through [currentMoment], and a test overrides
/// this provider alone.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;

/// The moment the widgets count their times from, read from [clock] when they
/// are built.
@riverpod
DateTime currentMoment(Ref ref) => ref.watch(clockProvider)();
