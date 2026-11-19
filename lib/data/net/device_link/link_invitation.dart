// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'link_code.dart';
import 'link_direction.dart';

/// Where a listener is and what opens it: what the TV's QR carries.
typedef LinkInvitation =
    ({InternetAddress address, int port, String code, LinkDirection direction});

/// Where a listener is: the two halves of `192.168.1.24:41873`.
typedef LinkEndpoint = ({InternetAddress address, int port});

const _invitationPrefix = 'glitch-link';
const _invitationVersion = '1';

/// The text of a QR: `glitch-link:1:to-listener:192.168.1.24:41873:K7QM2X`.
/// The prefix tells it from a config's QR, and the direction lets the phone
/// refuse a code scanned in the wrong flow before it connects. An address is
/// IPv4, so it holds no colon; [code] is the six symbols, not the display
/// form.
String writeLinkInvitation(LinkInvitation invitation) => [
  _invitationPrefix,
  _invitationVersion,
  invitation.direction.label,
  writeLinkEndpoint((address: invitation.address, port: invitation.port)),
  invitation.code,
].join(':');

/// The invitation a QR's [text] holds, or null when it is not one: any other
/// version, direction or shape, an address that is not IPv4, a port outside
/// 1-65535, a code that is not six symbols. Whether the address is on a LAN
/// is the client's to say.
LinkInvitation? readLinkInvitation(String text) {
  final parts = text.trim().split(':');
  if (parts.length != 6) return null;
  if (parts[0] != _invitationPrefix || parts[1] != _invitationVersion) {
    return null;
  }
  final direction =
      LinkDirection.values
          .where((candidate) => candidate.label == parts[2])
          .firstOrNull;
  final endpoint = readLinkEndpoint('${parts[3]}:${parts[4]}');
  final code = normalizeLinkCode(parts[5]);
  if (direction == null || endpoint == null || code == null) return null;
  return (
    address: endpoint.address,
    port: endpoint.port,
    code: code,
    direction: direction,
  );
}

/// The address and port as the TV shows them for typing: `192.168.1.24:41873`.
String writeLinkEndpoint(LinkEndpoint endpoint) =>
    '${endpoint.address.address}:${endpoint.port}';

/// What was typed as `192.168.1.24:41873`, or null: the surrounding spaces
/// are ignored, the port is required, and anything but an IPv4 address and a
/// port of 1-65535 is not an endpoint.
LinkEndpoint? readLinkEndpoint(String text) {
  final parts = text.trim().split(':');
  if (parts.length != 2) return null;
  final host = parts[0].trim();
  // `InternetAddress.tryParse` stops at a NUL and its `address` keeps the whole
  // string, so the text is matched whole first; the address is then rebuilt
  // from its bytes, so its text is the one the parser derived.
  if (!_dottedQuad.hasMatch(host)) return null;
  final parsed = InternetAddress.tryParse(host);
  if (parsed == null || parsed.type != InternetAddressType.IPv4) return null;
  if (!_portDigits.hasMatch(parts[1].trim())) return null;
  final port = int.parse(parts[1].trim());
  if (port < 1 || port > 65535) return null;
  return (
    address: InternetAddress.fromRawAddress(parsed.rawAddress),
    port: port,
  );
}

final _portDigits = RegExp(r'^\d{1,5}$');

// Four numbers without a leading zero, which some readers take as octal.
final _dottedQuad = RegExp(r'^(0|[1-9]\d{0,2})(\.(0|[1-9]\d{0,2})){3}$');
