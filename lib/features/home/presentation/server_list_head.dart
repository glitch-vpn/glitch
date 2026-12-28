// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import 'ping_all_button.dart';

/// K11's head of My own servers, in the place of a subscription's summary:
/// the server count and the pulse that measures their pings.
class ServerListHead extends StatelessWidget {
  const ServerListHead({
    required this.group,
    required this.serverCount,
    required this.onMeasurePings,
    this.pingLabel,
    super.key,
  });

  final GroupKey group;
  final int serverCount;
  final VoidCallback? onMeasurePings;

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
        if (onMeasurePings != null)
          PingAllButton(
            group: group,
            restingName: pingLabel,
            onPressed: onMeasurePings,
          )
        else
          SizedBox(height: tokens.metrics.iconButton),
      ],
    );
  }
}
