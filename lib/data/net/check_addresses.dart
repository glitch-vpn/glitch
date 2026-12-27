// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/utils/untrusted_input.dart';

/// What a diagnostics run requests through each server under test: the
/// no-content pages of Google, Cloudflare, Microsoft and Apple, then the echo of
/// the exit's IPv4 and of its IPv6. The user can change the list.
const defaultCheckAddresses = [
  'https://www.google.com/generate_204',
  'https://cp.cloudflare.com/generate_204',
  'http://www.msftconnecttest.com/connecttest.txt',
  'http://captive.apple.com/hotspot-detect.html',
  'https://api.ipify.org',
  'https://api6.ipify.org',
];

/// The address the core's liveness probe, a balancer's health check and every
/// ping request through a server while the user has set none of their own.
String get defaultProbeAddress => defaultCheckAddresses.first;

/// Each address is a request through every server of the provider under test.
const maxCheckAddresses = 10;

/// Whether [value] may stand in the check list: an http or https address with a
/// public ASCII host and no credentials.
///
/// A host on the user's own network is refused because a check is a request to
/// that address through someone else's server, and the report names the address.
/// Credentials are refused because the address is written into the report.
bool isValidCheckAddress(String value) {
  if (!isFetchableUrl(value)) return false;
  final address = Uri.parse(value.trim());
  return address.userInfo.isEmpty &&
      isAsciiHost(address.host) &&
      !isLocalHost(address.host);
}

/// Whether a check of [url] sends the request of one of [defaultCheckAddresses].
bool isDefaultCheck(Uri url) {
  final requested = _requested(url);
  return defaultCheckAddresses.any(
    (address) => _requested(Uri.parse(address)) == requested,
  );
}

/// [url] as an HTTP client asks for it: with no fragment, and an empty path as `/`.
Uri _requested(Uri url) {
  final whole = url.removeFragment();
  return whole.path.isEmpty ? whole.replace(path: '/') : whole;
}

/// The list as stored. Null, and anything that is not a JSON list of strings,
/// is the defaults; a stored address that no longer validates is dropped, and
/// an empty list stays empty, which a run reads as nothing to check.
List<String> decodeCheckAddresses(String? stored) {
  if (stored == null) return defaultCheckAddresses;
  try {
    final decoded = jsonDecode(stored);
    if (decoded is List && decoded.every((entry) => entry is String)) {
      return [
        for (final entry in decoded.cast<String>())
          if (isValidCheckAddress(entry)) entry.trim(),
      ];
    }
  } on FormatException {
    return defaultCheckAddresses;
  }
  return defaultCheckAddresses;
}

/// The address as stored. Null, a blank one and one that no longer validates
/// are the default, which is null here.
String? decodeProbeAddress(String? stored) {
  final address = stored?.trim();
  if (address == null || !isValidCheckAddress(address)) return null;
  return address;
}

/// Trims each address and keeps its first occurrence only.
///
/// Throws [ArgumentError] for an address [isValidCheckAddress] refuses and for
/// more than [maxCheckAddresses] distinct ones: the editor checks before it
/// writes.
String encodeCheckAddresses(Iterable<String> addresses) {
  final kept = <String>{};
  for (final address in addresses) {
    if (!isValidCheckAddress(address)) {
      throw ArgumentError.value(address, 'addresses', 'not a check address');
    }
    kept.add(address.trim());
  }
  if (kept.length > maxCheckAddresses) {
    throw ArgumentError.value(
      addresses,
      'addresses',
      'more than $maxCheckAddresses check addresses',
    );
  }
  return jsonEncode(kept.toList());
}
