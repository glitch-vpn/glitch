// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import 'link_parser.dart' show unsupportedProxySchemes;
import 'parsed_server.dart' show ServerProtocol;

sealed class ParseFailure {
  const ParseFailure(this._entry);

  final String _entry;

  /// What the person is told the entry by: its name as the provider wrote it, or
  /// a link's scheme. For their own screen alone.
  String get entry => displayedText(_entry);

  bool get hasEntryName => switch (_entry) {
    '<unrecognised input>' ||
    '<unreadable input>' ||
    '<empty>' ||
    '<JSON config>' ||
    '<unnamed proxy>' ||
    '<unnamed outbound>' ||
    '#' => false,
    _ => true,
  };

  @override
  String toString() => '$runtimeType';
}

final class UnsupportedScheme extends ParseFailure {
  const UnsupportedScheme(super.entry, this.scheme);

  final String scheme;
}

/// A server of a protocol the app reads that asks for something no engine
/// carries.
final class UnsupportedServer extends ParseFailure {
  const UnsupportedServer(super.entry);
}

/// A configuration that sends everything nowhere. 3x-ui answers a blocked device
/// with one, named by the words it announces.
final class BlockingConfiguration extends UnsupportedServer {
  const BlockingConfiguration(super.entry);
}

final class FullAccessAmneziaKey extends UnsupportedServer {
  const FullAccessAmneziaKey(super.entry);
}

final class MalformedLink extends ParseFailure {
  const MalformedLink(super.entry, this.reason);

  final String reason;
}

final class MissingEndpoint extends ParseFailure {
  const MissingEndpoint(super.entry);
}

/// An excerpt naming a failed link is its scheme and nothing after it: the
/// userinfo, host, port, path and payload are all credentials or addresses.
String redactEntry(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '<empty>';
  if (trimmed.contains('[Interface]')) return '[Interface] …';

  final schemeEnd = trimmed.indexOf('://');
  if (schemeEnd <= 0) return '<unrecognised input>';
  final scheme = trimmed.substring(0, schemeEnd);
  if (schemeOrEmpty(scheme).isEmpty) return '<unrecognised input>';
  return '$scheme://…';
}

/// [candidate] when it is a scheme or a type known here, otherwise empty: it is
/// shown to the user, and what is not one is a fragment of the entry.
String schemeOrEmpty(String candidate) =>
    _knownSchemes.contains(candidate.toLowerCase()) ? candidate : '';

final _knownSchemes = {
  for (final protocol in ServerProtocol.values) protocol.label,
  ...unsupportedProxySchemes,
  ...{'https', 'socks5', 'socks5h', 'hy2', 'mierus', 'mihomo', 'xray'},
  ...{'wireguard', 'amneziawg', 'vpn'},
  // Types of a Clash proxy that no link has.
  ...{'ssh', 'sudoku', 'trusttunnel', 'openvpn', 'tailscale', 'gost-relay'},
  ...{'shadowquic', 'easytier', 'zerotier'},
};
