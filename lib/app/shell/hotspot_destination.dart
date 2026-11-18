// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/data_providers.dart';

part 'hotspot_destination.g.dart';

/// Whether the desktop rail carries the Wi-Fi hotspot's screen (K2): while its
/// switch is on, where Windows offers a hotspot. A hotspot that failed to start
/// keeps its item, since its screen says why; one the system cannot host has
/// none.
@riverpod
bool hotspotShown(Ref ref) {
  if (!ref.watch(hotspotServiceProvider).isSupportedPlatform) return false;
  final enabled = ref.watch(hotspotSettingsProvider).value?.enabled ?? false;
  final availability = ref.watch(reportedHotspotProvider).availability;
  return enabled && (availability?.supported ?? true);
}
