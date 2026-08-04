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
