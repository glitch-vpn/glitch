// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../i18n/translations.g.dart';

/// The F13 question before another panel takes the place of a rule or a group
/// that is not saved yet.
Future<bool> confirmDiscardChanges(BuildContext context) {
  final translations = context.t;
  return showGlitchDialog(
    context,
    title: translations.editConfig.discard.title,
    cancel: translations.common.cancel,
    verb: translations.editConfig.discard.verb,
    icon: context.tokens.icons.discardPending,
    mode: context.shellMode,
  );
}
