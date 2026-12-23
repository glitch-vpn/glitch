// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/tv_settings_rows.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import 'setting_toggle_row.dart';

/// K15's Share HWID with providers row of Settings › Connection, on every shell:
/// a tap, or OK on the television, writes the opposite of [shared].
class ShareHwidRow extends ConsumerWidget {
  const ShareHwidRow({required this.shared, super.key}) : _television = false;

  /// The same row as a stop of the television's `TvList`.
  const ShareHwidRow.television({required this.shared, super.key})
    : _television = true;

  final bool shared;
  final bool _television;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = context.tokens.icons.shareHwid;
    final labels = context.t.settings.hwid;
    if (!_television) {
      return SettingToggleRow(
        icon: icon,
        label: labels.title,
        description: labels.description,
        value: shared,
        write: (repository) => repository.setShareHwid(!shared),
      );
    }
    return TvSettingsRow(
      icon: icon,
      label: labels.title,
      description: labels.description,
      control: GlitchRowToggle(value: shared),
      onSelect: () async {
        final report = repositoryFailureReporter(context);
        report(
          await ref.read(settingsRepositoryProvider).setShareHwid(!shared),
        );
      },
    );
  }
}
