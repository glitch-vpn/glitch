// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// The moment the widgets count their times from. They read no clock, and a
/// test overrides this one.
@riverpod
DateTime currentMoment(Ref ref) => DateTime.now();
