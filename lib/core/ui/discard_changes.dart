// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_container_route.dart';

enum DiscardChanges {
  addConfig,
  editConfig,
  chain;

  Future<bool> confirm(BuildContext context) {
    final labels = context.t;
    final edit = labels.editConfig.discard;
    final stop = labels.addConfig.exit;
    final icons = context.tokens.icons;
    return showGlitchDialog(
      context,
      title: this == addConfig ? stop.title : edit.title,
      body: switch (this) {
        addConfig => stop.body,
        editConfig => edit.body,
        chain => labels.settings.routing.route.discardChain,
      },
      cancel: labels.common.cancel,
      verb: this == addConfig ? stop.verb : edit.verb,
      icon: this == editConfig ? icons.editConfig : icons.discardPending,
      mode: context.shellMode,
    );
  }
}
