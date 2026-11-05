// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../i18n/translations.g.dart';
import 'dns_card_body.dart';
import 'routing_card_body.dart';

/// What Routing holds: the routing card's body, then DNS under its own caption.
/// The desktop's Routing tab and the phone's Routing screen draw the same
/// column.
class RoutingSettingsBody extends StatelessWidget {
  const RoutingSettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        const _BodyCard(child: RoutingCardBody()),
        GlitchSection(
          title: context.t.settings.dns.title,
          children: const [_BodyCard(child: DnsCardBody())],
        ),
      ],
    );
  }
}

/// The surface a body stands on: a fill and no ring.
class _BodyCard extends StatelessWidget {
  const _BodyCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return GlitchSurface(
      calm: tokens.colors.surface,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: child,
      ),
    );
  }
}
