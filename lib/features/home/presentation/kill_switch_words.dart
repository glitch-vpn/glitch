// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/l10n/no_servers_text.dart';
import '../../../core/ui/app_icons.dart';
import '../../../i18n/translations.g.dart';
import '../application/kill_switch_step.dart';

/// The words of [step], or null where the kill switch holds nothing.
NoServersWords? killSwitchWords(Translations t, KillSwitchStep step) {
  final words = t.subscription.noServers;
  final letThrough = words.letThrough;
  final service = t.settings.killSwitch;
  return switch (step) {
    AskToLetThrough(:final origin, :final address, redirected: true) => (
      title: letThrough.redirect(host: address),
      detail: origin.isEncrypted ? letThrough.once : letThrough.onceUnencrypted,
    ),
    AskToLetThrough(:final origin, :final address) => (
      title: words.killSwitch,
      detail:
          origin.isEncrypted
              ? letThrough.onceTo(host: address)
              : letThrough.onceToUnencrypted(host: address),
    ),
    NoServiceToLetThrough(:final running) => (
      title: running ? service.needsRestart : service.unavailable,
      detail: words.restartComputer,
    ),
    DownloadHeld() => (title: words.killSwitch, detail: words.connectOrTurnOff),
    LetThroughFailed(:final brokenOff) => (
      title: brokenOff ? letThrough.interrupted : letThrough.notLetThrough,
      detail: null,
    ),
    HoldEnded() => null,
  };
}

typedef KillSwitchButton =
    ({IconData? icon, String label, VoidCallback onPressed});

/// The one button under [killSwitchWords]. [onLetThrough] is a download with
/// the person's leave, [onTryAgain] an ordinary one, which the kill switch
/// refuses while it holds, so the question comes back by itself.
KillSwitchButton killSwitchButton(
  Translations t,
  AppIcons icons,
  KillSwitchStep step, {
  required VoidCallback onLetThrough,
  required VoidCallback onTryAgain,
  required VoidCallback onOpenSetting,
}) {
  final again = (icon: icons.refresh, label: t.appUpdate.tryAgain);
  return switch (step) {
    AskToLetThrough() => (
      icon: null,
      label: t.subscription.noServers.letThrough.allow,
      onPressed: onLetThrough,
    ),
    DownloadHeld() => (
      icon: null,
      label: t.settings.killSwitch.title,
      onPressed: onOpenSetting,
    ),
    NoServiceToLetThrough() => (
      icon: again.icon,
      label: again.label,
      onPressed: onLetThrough,
    ),
    LetThroughFailed() || HoldEnded() => (
      icon: again.icon,
      label: again.label,
      onPressed: onTryAgain,
    ),
  };
}
