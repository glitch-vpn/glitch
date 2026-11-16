// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_metrics.dart';

/// Which of the four designed shells is on screen. Desktop draws two of them
/// and the user picks between them; **the window's width chooses nothing**, so
/// a resize never swaps the shell out from under whoever is using it. The
/// television is the device's, never a setting.
enum ShellMode {
  mobile(Size(390, 844)),
  desktopSimple(Size(744, 730)),
  desktopAdvanced(Size(1180, 730)),
  television(Size(960, 540));

  const ShellMode(this.frame);

  /// What a desktop draws, and the frame its window opens at, before the
  /// stored setting is read.
  static const desktopBeforeSettings = ShellMode.desktopSimple;

  /// The frame the design draws this shell at, and the window's default and
  /// minimum size on desktop.
  final Size frame;

  /// The desktop's scope of the tokens: a pointer or a remote, rows of 48. The
  /// television draws it too, at [televisionScale].
  bool get isDesktop => this != ShellMode.mobile;

  bool get isTelevision => this == ShellMode.television;

  /// K32: the television is the desktop's scope times 1.25, fixed. Nothing the
  /// user sets scales it.
  static const televisionScale = 1.25;

  GlitchDensity get density => switch (this) {
    ShellMode.mobile => GlitchDensity.touch,
    ShellMode.desktopSimple ||
    ShellMode.desktopAdvanced => GlitchDensity.desktop,
    ShellMode.television => GlitchDensity.television,
  };

  /// What the interface scale is for this shell: the user's [setting], except
  /// on the television, which has one size.
  double scaleFor(double setting) => isTelevision ? televisionScale : setting;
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
