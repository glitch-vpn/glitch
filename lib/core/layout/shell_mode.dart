// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Which of the three designed shells is on screen. Desktop draws two of them
/// and the user picks between them; **the window's width chooses nothing**, so
/// a resize never swaps the shell out from under whoever is using it.
enum ShellMode {
  mobile(Size(390, 844)),
  desktopSimple(Size(900, 730)),
  desktopAdvanced(Size(1180, 730));

  const ShellMode(this.frame);

  /// What a desktop draws, and the frame its window opens at, before the
  /// stored setting is read.
  static const desktopBeforeSettings = ShellMode.desktopSimple;

  /// The frame the design draws this shell at, and the window's default and
  /// minimum size on desktop.
  final Size frame;

  bool get isDesktop => this != ShellMode.mobile;
}

/// Read by screens and features, never by a `core/ui` widget, which takes the
/// variant it draws as a parameter. The root resolves the platform and the
/// user's preference once and puts the answer here, above `MaterialApp`, so a
/// pushed route reads it too.
class ShellModeScope extends InheritedWidget {
  const ShellModeScope({required this.mode, required super.child, super.key});

  final ShellMode mode;

  @override
  bool updateShouldNotify(ShellModeScope oldWidget) => oldWidget.mode != mode;
}

extension ShellModeContext on BuildContext {
  ShellMode get shellMode {
    final scope = dependOnInheritedWidgetOfExactType<ShellModeScope>();
    assert(scope != null, 'No ShellModeScope above this widget');
    return scope!.mode;
  }
}
