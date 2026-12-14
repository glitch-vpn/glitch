// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The steps [AppLifecycleListener] accepts on the way out. The framework
/// inserts hidden between the inactive and paused states a platform names, so
/// a listener never sees a jump across them.
const _toBackground = <AppLifecycleState>[
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
];

const _toForeground = <AppLifecycleState>[
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void _step(WidgetTester tester, List<AppLifecycleState> states) {
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

/// Leaves the foreground: inactive, then hidden, then paused.
void goToBackground(WidgetTester tester) => _step(tester, _toBackground);

/// Returns from the background: hidden, then inactive, then resumed.
void returnFromBackground(WidgetTester tester) => _step(tester, _toForeground);
