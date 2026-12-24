// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/glitch_container_route.dart';
import '../data/data_providers.dart';
import '../features/settings/application/kill_switch_row_focus.dart';
import '../features/settings/application/settings_section.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';

/// Opens Settings on Connection and moves the keyboard onto the kill switch's
/// row. The ring is the one the keyboard draws, and it stays while the focus
/// does. The first run ends with it, since Settings stands behind it. Whatever
/// stands over the page of [navigator] closes, through its own guard where
/// it has one.
void openKillSwitchSetting(
  ProviderContainer container,
  NavigatorState navigator,
) {
  unawaited(closeGlitchContainers(navigator));
  if (container.read(firstRunDoneProvider) == false) {
    unawaited(container.read(settingsRepositoryProvider).markFirstRunDone());
  }
  container
      .read(requestedSettingsSectionProvider.notifier)
      .request(SettingsSection.connection);
  container
      .read(shellControllerProvider.notifier)
      .select(ShellDestination.settings);
  container.read(killSwitchRowFocusProvider.notifier).request();
}
