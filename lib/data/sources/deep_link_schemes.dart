// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The URI schemes the app answers as deep links: its own (`glitchvpn`, which
/// the installer registers, and its short form) and the two it imports from.
/// Every peeler reads this one set, so a new scheme is learned in a single
/// place rather than in each carrier that forgot it.
const deepLinkSchemes = {'glitchvpn', 'glitch', 'happ', 'incy'};

/// The app's own scheme, the only one the OS may hand over.
const ownDeepLinkScheme = 'glitchvpn';

/// [value] trimmed when it is a link in [ownDeepLinkScheme], else null:
/// `happ://`, `incy://` and a bare `://` stay paste-only, since another app's
/// link reaching this one is not a paste.
String? ownSchemeLinkFrom(String? value) {
  final link = value?.trim();
  if (link == null) return null;
  return link.toLowerCase().startsWith('$ownDeepLinkScheme://') ? link : null;
}

/// What follows `://` when [value] is a deep link this app answers for, or null
/// when the scheme is not one of [deepLinkSchemes]. A value that opens on `://`
/// with no scheme at all is taken for every action, INCY being where that form
/// comes from: the action following the separator is what identifies a link, so
/// dropping the scheme costs nothing. The action itself is the caller's to
/// recognise: routing delivery and the import flow accept different ones.
String? afterDeepLinkScheme(String value) {
  final schemeEnd = value.indexOf('://');
  if (schemeEnd < 0) return null;

  final scheme = value.substring(0, schemeEnd).toLowerCase();
  return scheme.isEmpty || deepLinkSchemes.contains(scheme)
      ? value.substring(schemeEnd + 3)
      : null;
}
