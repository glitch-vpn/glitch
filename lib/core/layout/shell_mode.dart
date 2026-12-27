// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_metrics.dart';

/// Which of the five designed shells is on screen. Desktop draws two of them
/// and the Home style picks between them (Table the Advanced one); **its window's width chooses nothing**, so
/// a resize never swaps the shell out from under whoever is using it. The
/// television is the device's, never a setting. A touch device's window does
/// choose, between the phone's shell and the tablet's ([forWindow]), and
/// follows the window as it turns, splits or unfolds.
enum ShellMode {
  mobile(Size(390, 844)),
  tablet(Size(1280, 800)),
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

  /// The smallest window the tablet's layout takes (K36). Its height is also the
  /// smallest width of a tablet's screen, under which Android holds the app
  /// upright (`TABLET_SMALLEST_WIDTH_DP` in `PhoneUpright.kt`).
  static const tabletMinimum = Size(840, 480);

  /// The shell a window of [window] holds where [chosen] is the device's own:
  /// a touch device's window takes the tablet's layout from [tabletMinimum].
  /// A desktop or a television keeps [chosen] at any size.
  static ShellMode forWindow(ShellMode chosen, Size window) =>
      chosen == ShellMode.mobile &&
              window.width >= tabletMinimum.width &&
              window.height >= tabletMinimum.height
          ? ShellMode.tablet
          : chosen;

  /// The layout is wide enough to put a column beside the page: a container
  /// is a drawer at the window's edge rather than a sheet, and a page may
  /// keep its detail beside its list.
  bool get isWide => this != ShellMode.mobile;

  /// The tokens are the desktop's scope: a pointer's or a remote's, with small
  /// controls, hover and rows of 40. The television draws it too, at
  /// [televisionScale].
  bool get isDesktopScope => density != GlitchDensity.touch;

  bool get isTelevision => this == ShellMode.television;

  /// K32: the television is the desktop's scope times 1.25, fixed. Nothing the
  /// user sets scales it.
  static const televisionScale = 1.25;

  GlitchDensity get density => switch (this) {
    ShellMode.mobile || ShellMode.tablet => GlitchDensity.touch,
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
