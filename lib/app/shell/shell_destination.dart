// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/ui/app_icons.dart';
import '../../i18n/translations.g.dart';

enum ShellDestination {
  home,
  info,
  settings;

  /// The simple desktop has no Info of its own: its connection details are
  /// the status bar's and support is Settings › About › Support.
  static List<ShellDestination> of(ShellMode mode) => switch (mode) {
    ShellMode.desktopSimple => const [home, settings],
    ShellMode.mobile ||
    ShellMode.desktopAdvanced ||
    ShellMode.television => values,
  };

  IconData icon(AppIcons icons) => switch (this) {
    ShellDestination.home => icons.home,
    ShellDestination.info => icons.info,
    ShellDestination.settings => icons.settings,
  };

  String label(Translations t) => switch (this) {
    ShellDestination.home => t.navigation.home,
    ShellDestination.info => t.navigation.info,
    ShellDestination.settings => t.navigation.settings,
  };
}
