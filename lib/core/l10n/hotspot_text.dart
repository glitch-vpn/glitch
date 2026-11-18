// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart' show HotspotBandChoice;
import '../../data/vpn/hotspot_service.dart';
import '../../i18n/translations.g.dart';

/// The words of the hotspot's enums, in one place for the screen, the switch
/// row in Settings and the panels.
extension HotspotLabels on Translations {
  String hotspotBand(HotspotBandChoice band) => switch (band) {
    HotspotBandChoice.auto => hotspot.bandAuto,
    HotspotBandChoice.ghz2_4 => hotspot.band24,
    HotspotBandChoice.ghz5 => hotspot.band5,
  };

  String hotspotReason(HotspotReason reason) => switch (reason) {
    HotspotReason.noAdapter => hotspot.reason.noAdapter,
    HotspotReason.cannotHost => hotspot.reason.cannotHost,
    HotspotReason.noConnection => hotspot.reason.noConnection,
    HotspotReason.wifiOff => hotspot.reason.wifiOff,
    HotspotReason.busy => hotspot.reason.busy,
    HotspotReason.bandUnavailable => hotspot.reason.bandUnavailable,
    HotspotReason.sharingBroken => hotspot.reason.sharingBroken,
    HotspotReason.serviceUnavailable => hotspot.reason.serviceUnavailable,
    HotspotReason.needsAdmin => hotspot.reason.needsAdmin,
  };

  String hotspotUnavailable(
    HotspotUnavailableReason reason,
  ) => switch (reason) {
    HotspotUnavailableReason.noAdapter => hotspot.unavailable.noAdapter,
    HotspotUnavailableReason.hardware => hotspot.unavailable.hardware,
    HotspotUnavailableReason.noConnection => hotspot.unavailable.noConnection,
  };
}
