// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/core/ui/connect_look.dart';

/// A look that draws one box and keeps the last state it was given: all a new
/// look needs for Connect's behaviour to work round it.
class RecordingConnectLook extends ConnectLook {
  RecordingConnectLook({this.focusRingRadius});

  static const boxKey = ValueKey('recording-connect-look');

  /// Non-null stands for a look that takes F1's ring.
  final double? focusRingRadius;

  late ConnectLookState last;

  @override
  ConnectLookLayout layout({
    required double slotWidth,
    required double scale,
  }) => ConnectLookLayout(
    art: Size(slotWidth * scale, 100 * scale),
    verticalPadding: 10 * scale,
    focusRingRadius: focusRingRadius,
  );

  @override
  Widget build(BuildContext context, ConnectLookState state) {
    last = state;
    return const SizedBox.expand(key: boxKey);
  }
}
