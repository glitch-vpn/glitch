// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import 'dns_card_body.dart';
import 'routing_card_body.dart';
import 'standard_routing_body.dart';

/// What Routing holds: Standard's column, or in Advanced the routing card's
/// body and DNS under its own caption. The desktop's Routing tab and the
/// phone's Routing screen draw the same column.
class RoutingSettingsBody extends ConsumerWidget {
  const RoutingSettingsBody({required this.onOpenMode, super.key});

  /// Shows the Mode setting, which Standard's «more rules» link points to.
  final VoidCallback onOpenMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final advanced = ref.watch(
      preferencesProvider.select((value) => value.value?.desktopAdvanced),
    );
    if (advanced != true) return StandardRoutingBody(onOpenMode: onOpenMode);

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
