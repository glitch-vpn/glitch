// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../i18n/translations.g.dart';

/// K11's head of My own servers, in the place of a subscription's summary:
/// the server count and the pulse that measures their pings.
class OwnServersHead extends StatelessWidget {
  const OwnServersHead({
    required this.serverCount,
    required this.measuring,
    required this.onMeasurePings,
    super.key,
  });

  final int serverCount;
  final bool measuring;
  final VoidCallback onMeasurePings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t.serverSelection;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: tokens.metrics.spacingSm,
      children: [
        Text(
          translations.serverCount(n: serverCount),
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
        Tooltip(
          message: translations.summary.checkPing,
          child: GlitchButton.icon(
            icon: tokens.icons.measurePing,
            semanticLabel: translations.summary.checkPing,
            loading: measuring,
            onPressed: onMeasurePings,
          ),
        ),
      ],
    );
  }
}
