// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../core/ui/app_icons.dart';
import '../../i18n/translations.g.dart';

enum ShellDestination {
  home,
  info,
  settings;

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
