// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether a toast's timer is running. The app fills it from the one source of
/// "the window is in front". A tree with no window, the gallery, states its
/// own value. The listenable changes in the same turn as that source, so the
/// countdown can stop before the next frame.
class ToastInFront extends InheritedWidget {
  const ToastInFront({required this.inFront, required super.child, super.key});

  final ValueListenable<bool> inFront;

  static bool of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ToastInFront>();
    assert(scope != null, 'No ToastInFront above this widget');
    return scope!.inFront.value;
  }

  /// The listenable [of] reads. A listener on it runs in the turn the value
  /// changes, and the lookup depends on the scope, so a new listenable is seen.
  static ValueListenable<bool> listenableOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ToastInFront>();
    assert(scope != null, 'No ToastInFront above this widget');
    return scope!.inFront;
  }

  @override
  bool updateShouldNotify(ToastInFront oldWidget) =>
      inFront != oldWidget.inFront;
}

/// A fixed answer, for a tree that has no window of its own.
class AlwaysInFront implements ValueListenable<bool> {
  const AlwaysInFront(this.value);

  @override
  final bool value;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
