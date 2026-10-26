// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../core/l10n/balancer_text.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_options_menu.dart';
import '../i18n/translations.g.dart';

List<GlitchMenuItem> galleryServerMenu(BuildContext context) => [
  GlitchMenuItem(
    icon: context.tokens.icons.rename,
    label: context.t.home.rename,
    onSelected: () {},
  ),
  GlitchMenuItem(
    icon: context.tokens.icons.delete,
    label: context.t.home.delete,
    danger: true,
    onSelected: () {},
  ),
];

List<GlitchMenuItem> galleryGroupMenu(BuildContext context) =>
    galleryServerMenu(context);

List<GlitchMenuItem> galleryBalancerMenu(BuildContext context) => [
  for (final strategy in <String?>[null, 'leastping', 'random', 'roundrobin'])
    GlitchMenuItem(
      label: balancerStrategyText(strategy, context.t),
      checked: strategy == null,
      onSelected: () {},
    ),
];
