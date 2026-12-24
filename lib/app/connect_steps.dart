// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/glitch_toast.dart';
import '../data/connect_cause.dart';
import '../data/data_providers.dart';
import '../data/repositories/store_failure.dart';
import '../data/vpn/installed_copy.dart';
import '../data/vpn/vpn_service.dart';
import '../features/home/application/connect_steps.dart';
import '../features/settings/application/settings_section.dart';
import '../features/settings/presentation/proxy_panel.dart';
import '../features/settings/presentation/rule_form_sheet.dart';
import '../i18n/translations.g.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';

/// Each step is over before one is taken again, so a second press does not open
/// a second form or start a second copy. One that could not be taken is told.
ConnectSteps connectStepsHere(Ref ref) {
  var underway = false;
  Future<void> take(BuildContext context, Future<void> Function() step) async {
    if (underway) return;
    final toasts = GlitchToastMessenger.maybeOf(context);
    final failed = context.t.hotspot.state.failed;
    underway = true;
    try {
      await step();
    } on Exception catch (error) {
      if (error is! ProcessException && error is! PlatformException) rethrow;
      toasts?.show(type: GlitchToastType.error, message: failed);
    } finally {
      underway = false;
    }
  }

  final installedCopy = installedCopyPath();
  return {
    ConnectStep.changePort:
        (context, _) =>
            take(context, () => showProxyPanel(context, atPort: true)),
    ConnectStep.openRule:
        (context, failure) =>
            take(context, () => _openRule(ref, context, failure)),
    // Where the installed copy runs already, its runner shows its window.
    if (installedCopy != null)
      ConnectStep.openInstalledCopy:
          (context, _) => take(
            context,
            () => Process.start(
              installedCopy,
              // The same literal is in windows/runner/main.cpp.
              const ['--beside-another-copy'],
              mode: ProcessStartMode.detached,
            ),
          ),
  };
}

/// A rule of the user's own opens in its form. A provider's cannot be edited,
/// so its list opens instead.
Future<void> _openRule(
  Ref ref,
  BuildContext context,
  ConnectFailure failure,
) async {
  if (failure case RuleUnbuildable(:final ruleId)) {
    try {
      final groups = await ref.read(ruleRepositoryProvider).loadGroups();
      if (!context.mounted) return;
      for (final group in groups) {
        if (group.group.providerId != null) continue;
        for (final rule in group.rules) {
          if (rule.id != ruleId) continue;
          return showRuleForm(
            context,
            groupId: group.group.id,
            rule: rule,
            target: group.targets[ruleId],
          );
        }
      }
    } on StoreFailure {
      // The list says that it cannot be read.
    }
  }
  if (!context.mounted) return;
  ref
      .read(requestedSettingsSectionProvider.notifier)
      .request(SettingsSection.routing);
  ref.read(shellControllerProvider.notifier).select(ShellDestination.settings);
}
