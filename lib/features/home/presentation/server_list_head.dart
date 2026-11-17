// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../i18n/translations.g.dart';

/// K11's head of My own servers, in the place of a subscription's summary:
/// the server count and the pulse that measures their pings.
class ServerListHead extends StatelessWidget {
  const ServerListHead({
    required this.serverCount,
    required this.measuring,
    required this.onMeasurePings,
    this.pingLabel,
    super.key,
  });

  final int serverCount;
  final bool measuring;
  final VoidCallback onMeasurePings;

  /// What the pulse is called where it is not «Check ping»: «Ping all» in
  /// Favourites.
  final String? pingLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t.serverSelection;
    final pingLabel = this.pingLabel ?? translations.summary.checkPing;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: tokens.metrics.spacingSm,
      children: [
        Text(
          translations.serverCount(n: serverCount),
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
        Tooltip(
          message: pingLabel,
          child: GlitchButton.icon(
            icon: tokens.icons.measurePing,
            semanticLabel: pingLabel,
            loading: measuring,
            onPressed: onMeasurePings,
          ),
        ),
      ],
    );
  }
}
