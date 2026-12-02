// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/home_style.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import 'setting_toggle_row.dart';

/// K42's «Server list on Home» row of Settings › Interface: the switch for Home
/// with Play, shown where Home with Play is built (`PlayHomeLayout.of`).
class PlayHomeRow extends ConsumerWidget {
  const PlayHomeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(homeStyleProvider) == HomeStyle.list;
    return SettingToggleRow(
      icon: context.tokens.icons.layoutRows,
      label: context.t.settings.playHome.title,
      value: value,
      write:
          (repository) => repository.setHomeStyle(
            value ? HomeStyle.button : HomeStyle.list,
          ),
    );
  }
}
