// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';

class MutedLabel extends StatelessWidget {
  const MutedLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      label,
      style: tokens.typography.labelXs.copyWith(color: tokens.colors.divider),
    );
  }
}

/// Constants the routing and DNS cards' nested collapsible groups share.
class SettingsGroup {
  const SettingsGroup._();

  static const headerPadV = 4.0;

  /// The design dims a read-only provider body to 80% against its full-opacity
  /// header. No token names it — it is a per-component treatment.
  static const bodyOpacity = 0.8;
}
