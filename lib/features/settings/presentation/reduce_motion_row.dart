// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/result.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../i18n/translations.g.dart';
import 'setting_toggle_row.dart';

/// What every shell's row writes: the opposite of the look in force, which is
/// the person's choice from then on and holds over the device's verdict.
Future<Result<void, RepositoryFailure>> toggleReduceMotion(
  SettingsRepository repository, {
  required bool inForce,
}) => repository.setReduceMotion(!inForce);

/// K40's Reduce motion row of Settings › Interface on the phone and the
/// desktop. The toggler shows the look in force (`reduceMotionProvider`).
class ReduceMotionRow extends ConsumerWidget {
  const ReduceMotionRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings.reduceMotion;
    final value = ref.watch(reduceMotionProvider);
    return SettingToggleRow(
      icon: context.tokens.icons.reduceMotion,
      label: labels.title,
      description: labels.description,
      value: value,
      write: (repository) => toggleReduceMotion(repository, inForce: value),
    );
  }
}
