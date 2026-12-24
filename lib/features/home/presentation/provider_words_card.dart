// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/utils/open_url.dart';

/// What the provider's answer said about a subscription with no servers (K3),
/// and on a television, which has no browser, [supportAddress] as text.
class ProviderWordsCard extends StatelessWidget {
  const ProviderWordsCard({
    required this.words,
    required this.fill,
    this.supportAddress,
    super.key,
  });

  /// Null where the provider said nothing and only its address stands.
  final Widget? words;
  final Color fill;
  final String? supportAddress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(metrics.spacingSm),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(metrics.roundCard),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spacing2xs,
        children: [
          // Where the height is bounded the words give way to the address.
          if (words case final words?) Flexible(child: words),
          if (supportAddress case final address?)
            Text(
              readableAddress(address),
              style: tokens.typography.codeS.copyWith(
                color: tokens.colors.strongMuted,
              ),
            ),
        ],
      ),
    );
  }
}
