// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';

/// The state a [StaticGeoSettingsController] answers with, from the addresses
/// its provider was built for.
typedef GeoSettingsStateOf =
    GeoSettingsState Function(String? geoipUrl, String? geositeUrl);

const _emptySource = GeoSourceView(
  url: 'https://example.com/geo.dat',
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: null,
);

/// Both geo cards unfetched, whatever addresses the group was built for.
GeoSettingsState emptyGeoSettingsState(String? geoipUrl, String? geositeUrl) =>
    const GeoSettingsState(geoip: _emptySource, geosite: _emptySource);

/// Stands in for the real geo-settings controller so a test shows a fixed state
/// and never touches the store.
class StaticGeoSettingsController extends GeoSettingsController {
  StaticGeoSettingsController(this._stateOf);

  final GeoSettingsStateOf _stateOf;

  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => _stateOf(geoipUrl, geositeUrl);
}
