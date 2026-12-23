// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

const defaultGeoipUrl =
    'https://github.com/v2fly/geoip/releases/download/202607050337/geoip.dat';

const defaultGeositeUrl =
    'https://github.com/v2fly/domain-list-community/releases/download/20260711103457/dlc.dat';

/// Whether [url] is one of the two addresses the app brings itself, or the
/// digest published beside it.
bool isBuiltInGeoAddress(Uri url) => _builtInGeoAddresses.contains('$url');

const _builtInGeoAddresses = {
  defaultGeoipUrl,
  '$defaultGeoipUrl.sha256',
  defaultGeositeUrl,
  '$defaultGeositeUrl.sha256',
};
