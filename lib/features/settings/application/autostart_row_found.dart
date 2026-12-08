// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'autostart_row_found.g.dart';

/// The Start automatically row the update window's link opens on (F19 found).
///
/// [animated] holds the fill, then fades it. A frame that must keep the fill
/// sets [animated] false.
class AutostartRowHighlight {
  const AutostartRowHighlight({this.visible = false, this.animated = true});

  final bool visible;
  final bool animated;

  static const none = AutostartRowHighlight();
}

/// How long the found fill stays, then how long it fades (F19).
const autostartFoundHold = Duration(seconds: 2);
const autostartFoundFade = Duration(milliseconds: 400);

@Riverpod(keepAlive: true)
class AutostartRowFound extends _$AutostartRowFound {
  @override
  AutostartRowHighlight build() => AutostartRowHighlight.none;

  void show() => state = const AutostartRowHighlight(visible: true);

  void clear() => state = AutostartRowHighlight.none;
}

/// Opens Android's request to leave battery use unrestricted.
@Riverpod(keepAlive: true)
Future<bool> Function() requestBatteryUnrestricted(Ref ref) =>
    GlitchVpnCore.requestIgnoreBatteryOptimization;
