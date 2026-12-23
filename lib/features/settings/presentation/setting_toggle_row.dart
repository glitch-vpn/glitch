// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import 'routing_changes.dart';

/// A row of a settings block for one boolean setting: the toggler at its end,
/// and a tap anywhere on the row writes the opposite through [write].
class SettingToggleRow extends ConsumerWidget {
  const SettingToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.write,
    this.focusNode,
    this.description,
    this.descriptionColor,
    this.appliesOnNextConnection = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool value;
  final Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
  write;
  final FocusNode? focusNode;
  final String? description;

  /// A note's own colour, such as `danger`.
  final Color? descriptionColor;

  /// The setting is read only when a session starts, so a change made while one
  /// is up says it waits for the next connection and offers Reconnect.
  final bool appliesOnNextConnection;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchSettingsRow(
    focusNode: focusNode,
    icon: icon,
    label: label,
    description: description,
    descriptionColor: descriptionColor,
    control: GlitchRowToggle(value: value),
    onTap: () async {
      final result = await write(ref.read(settingsRepositoryProvider));
      if (!context.mounted) return;
      if (appliesOnNextConnection) {
        reportRoutingWrite(context, ref, result);
      } else {
        repositoryFailureReporter(context)(result);
      }
    },
  );
}
