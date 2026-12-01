// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../../../i18n/translations.g.dart';

/// K13's tabs of the Info page, on the advanced desktop and on the tablet.
enum InfoTab { logs, inspector }

/// [InfoTab]'s tabs for a [GlitchTabStrip].
List<GlitchTab<InfoTab>> infoTabs(BuildContext context) {
  final icons = context.tokens.icons;
  final translations = context.t;

  return [
    GlitchTab(
      id: InfoTab.logs,
      icon: icons.logs,
      label: translations.logs.title,
    ),
    GlitchTab(
      id: InfoTab.inspector,
      icon: icons.inspector,
      label: translations.inspector.title,
    ),
  ];
}
