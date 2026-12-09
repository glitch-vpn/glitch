// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Whether [run] stayed in front of this window.
///
/// The request starts here, after the watch is in place: Android's VPN consent
/// is another activity, so a dialog the user sees takes the window, and that
/// can happen as soon as the request is sent. A consent Android closes before
/// drawing it — another app is always-on — never does, and the answer is the
/// same refusal either way.
Future<({T value, bool windowLeft})> watchConsentWindow<T>(
  Future<T> Function() run,
) async {
  final watch = _ConsentWindow();
  WidgetsBinding.instance.addObserver(watch);
  try {
    final value = await run();
    return (value: value, windowLeft: watch.left);
  } finally {
    WidgetsBinding.instance.removeObserver(watch);
  }
}

class _ConsentWindow with WidgetsBindingObserver {
  var left = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) left = true;
  }
}
