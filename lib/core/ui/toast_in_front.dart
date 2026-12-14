// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Whether a toast's timer is running. The app fills it from the one source of
/// "the window is in front"; a tree without one, the gallery, lets the timer
/// run.
class ToastInFront extends InheritedWidget {
  const ToastInFront({required this.inFront, required super.child, super.key});

  final bool inFront;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ToastInFront>()?.inFront ??
      true;

  @override
  bool updateShouldNotify(ToastInFront oldWidget) =>
      inFront != oldWidget.inFront;
}
