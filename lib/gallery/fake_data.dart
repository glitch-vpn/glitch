// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../core/l10n/balancer_text.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_options_menu.dart';
import '../core/ui/provider_card.dart';
import '../core/ui/server_row.dart';
import '../data/sources/parsed_server.dart';
import '../i18n/translations.g.dart';

const galleryServers = <ProviderCardServer>[
  ProviderCardServer(
    id: 1,
    selected: true,
    data: ServerRowData(
      name: 'Amsterdam 1',
      protocol: ServerProtocol.vless,
      transport: 'tcp',
      countryCode: 'nl',
      pingMs: 87,
    ),
  ),
  ProviderCardServer(
    id: 2,
    data: ServerRowData(
      name: 'Robzebul',
      protocol: ServerProtocol.vless,
      transport: 'xhttp',
      countryCode: 'de',
      pingMs: 320,
    ),
  ),
  ProviderCardServer(
    id: 3,
    data: ServerRowData(
      name: 'Grazebul',
      protocol: ServerProtocol.hysteria2,
      countryCode: 'fi',
      pingMs: 1200,
    ),
  ),
  ProviderCardServer(
    id: 4,
    data: ServerRowData(
      name: 'Gobzugog',
      protocol: ServerProtocol.amneziaWg,
      countryCode: 'pl',
    ),
  ),
];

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
    dividerAbove: true,
    onSelected: () {},
  ),
];

List<GlitchMenuItem> galleryGroupMenu(BuildContext context) =>
    galleryServerMenu(context);

List<GlitchMenuItem> galleryBalancerMenu(BuildContext context) => [
  for (final strategy in <String?>[null, 'leastping', 'random', 'roundrobin'])
    GlitchMenuItem(
      label: balancerStrategyText(strategy, context.t),
      selected: strategy == null,
      onSelected: () {},
    ),
];
