// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/shell_controller.dart';
import '../../../app/shell/shell_destination.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../application/settings_section.dart';
import 'rule_form_sheet.dart';

/// Opens the rule [ruleId] in its form. Null where it has none: a provider's
/// cannot be edited, and a television edits no rule.
Future<Future<void> Function(BuildContext context)?> ownRuleForm(
  BuildContext context,
  RuleRepository rules,
  int ruleId,
) async {
  if (context.shellMode.isTelevision) return null;
  try {
    for (final group in await rules.loadGroups()) {
      if (group.group.providerId != null) continue;
      for (final rule in group.rules) {
        if (rule.id != ruleId) continue;
        return (context) => showRuleForm(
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
  return null;
}

void openSettingsSection(ProviderContainer container, SettingsSection section) {
  container.read(requestedSettingsSectionProvider.notifier).request(section);
  container
      .read(shellControllerProvider.notifier)
      .select(ShellDestination.settings);
}
