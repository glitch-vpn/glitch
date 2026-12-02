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
  hotspot,
  settings;

  /// Every shell has Info. The Wi-Fi hotspot's screen is a destination of the
  /// desktop's rail alone, and only while [hotspotShown] says its switch is on.
  static List<ShellDestination> of(
    ShellMode mode, {
    bool hotspotShown = false,
  }) => switch (mode) {
    ShellMode.desktopSimple || ShellMode.desktopAdvanced => [
      home,
      info,
      if (hotspotShown) hotspot,
      settings,
    ],
    ShellMode.mobile ||
    ShellMode.tablet ||
    ShellMode.television => const [home, info, settings],
  };

  IconData icon(AppIcons icons) => switch (this) {
    ShellDestination.home => icons.home,
    ShellDestination.info => icons.info,
    ShellDestination.hotspot => icons.hotspot,
    ShellDestination.settings => icons.settings,
  };

  String label(Translations t) => switch (this) {
    ShellDestination.home => t.navigation.home,
    ShellDestination.info => t.navigation.info,
    ShellDestination.hotspot => t.hotspot.title,
    ShellDestination.settings => t.navigation.settings,
  };
}
