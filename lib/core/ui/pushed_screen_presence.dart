// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Whether a [GlitchPushedScreen] stands in the page body. The shell reads it to
/// hide the phone's top bar while one does, since a pushed screen draws its own
/// header in the bar's place.
///
/// A pushed screen enters and leaves while the tree is being built or torn
/// down, so the change is published after the current frame's work.
class PushedScreenPresence extends ChangeNotifier {
  int _count = 0;
  bool _disposed = false;

  bool get any => _count > 0;

  void enter() => _publish(1);

  void leave() => _publish(-1);

  void _publish(int change) {
    scheduleMicrotask(() {
      if (_disposed) return;
      _count += change;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Hands a [PushedScreenPresence] to the page body below the shell.
class PushedScreenScope extends InheritedWidget {
  const PushedScreenScope({
    required this.presence,
    required super.child,
    super.key,
  });

  final PushedScreenPresence presence;

  /// The presence above [context], or null where no shell holds one: a pushed
  /// screen drawn alone has no bar to replace.
  static PushedScreenPresence? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PushedScreenScope>()?.presence;

  @override
  bool updateShouldNotify(PushedScreenScope oldWidget) =>
      presence != oldWidget.presence;
}
