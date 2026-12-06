// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../net/device_link/config_transfer.dart';
import '../net/device_link/link_invitation.dart';
import 'config_blob.dart';
import 'deep_link_schemes.dart';
import 'import_link.dart';
import 'link_syntax.dart';
import 'parsed_server.dart';
import 'payload_limit.dart';
import 'vmess_link.dart';

/// The longest link the OS may hand over. A server link is a few hundred
/// characters and a subscription address a few thousand; the Windows runner
/// already refuses more than this, and the Android intent has no limit of its
/// own.
const maximumIncomingLinkLength = 64 * 1024;

/// What stands after the host of a subscription address shown masked.
const subscriptionAddressMask = '********';

/// What a `glitchvpn://` link the OS handed over turns out to ask for, read as
/// what it carries and never as what it says: nothing in it is stored, fetched
/// or drawn raw before the user has seen it described.
sealed class IncomingLink {
  const IncomingLink();
}

/// A subscription or server payload the add stepper can store.
sealed class IncomingConfig extends IncomingLink {
  const IncomingConfig();
}

/// What an outside link or a scan opens on a detailed confirmation.
sealed class IncomingImport extends IncomingConfig {
  const IncomingImport();
}

/// A subscription address. [url] is a credential, so it goes to the repository
/// and nowhere else; [maskedAddress] is what may be shown.
final class IncomingSubscription extends IncomingImport {
  const IncomingSubscription({
    required this.url,
    required this.maskedAddress,
    this.warning,
  });

  final String url;

  /// The confirmation warns of it, and Add still goes on.
  final SubscriptionAddressWarning? warning;

  /// The scheme and host the address names, then [subscriptionAddressMask].
  final String maskedAddress;

  @override
  String toString() => 'IncomingSubscription($maskedAddress)';
}

/// One server config. [server] keeps the link, which holds the server's key, so
/// only [details] is drawn.
final class IncomingServer extends IncomingImport {
  const IncomingServer({
    required this.server,
    required this.details,
    required this.blob,
    this.wireguardConfigName,
  });

  final ParsedServer server;
  final IncomingServerDetails details;

  /// The config the import read, which may contain more than the server link.
  final String blob;
  final String? wireguardConfigName;

  @override
  String toString() => 'IncomingServer(${server.badgeLabel})';
}

/// A routing profile's JSON text, for `openRoutingLink`.
final class IncomingRoutingProfile extends IncomingLink {
  const IncomingRoutingProfile(this.json);

  final String json;

  @override
  String toString() => 'IncomingRoutingProfile';
}

/// Several servers in one config. An outside link can fill the editor with
/// [blob]; a confirmation describes the parsed [servers].
final class IncomingConfigs extends IncomingConfig {
  IncomingConfigs(this.blob, {required List<ParsedServer> servers})
    : servers = List.unmodifiable(servers);

  final String blob;
  final List<ParsedServer> servers;

  int get serverCount => servers.length;

  @override
  String toString() => 'IncomingConfigs';
}

/// A device link's invitation: where a TV listens and the code that opens it.
/// Opening it connects to nothing; the address is still the client's to hold to
/// a private IPv4 when the link is used.
final class IncomingDeviceLink extends IncomingLink {
  const IncomingDeviceLink(this.invitation);

  final LinkInvitation invitation;

  @override
  String toString() => 'IncomingDeviceLink(${invitation.direction.label})';
}

enum IncomingRefusal { unreadable, encrypted }

/// A link that carries nothing the app may import.
final class IncomingRefused extends IncomingLink {
  const IncomingRefused(this.reason);

  final IncomingRefusal reason;
}

/// What a server link sets, each cut and cleaned to be drawn beside the app's
/// own text. A field the link does not name is null.
class IncomingServerDetails {
  const IncomingServerDetails({
    required this.name,
    required this.address,
    this.security,
    this.serverName,
    this.path,
    this.transport,
    this.fingerprint,
    this.setsFingerprint = false,
  });

  final String name;

  /// Host and port, whole; an IPv6 host in brackets.
  final String address;
  final String? security;

  /// The TLS server name (`sni`).
  final String? serverName;
  final String? path;

  /// The link's own uTLS fingerprint.
  final String? fingerprint;

  /// Whether the link's protocol carries a fingerprint the user may change.
  final bool setsFingerprint;

  /// The link's transport (`tcp`, `xhttp`), cut short: it shares a line with
  /// the name.
  final String? transport;
}

/// The protocols whose links carry a `fp` the engines read.
const _fingerprintProtocols = {
  ServerProtocol.vless,
  ServerProtocol.trojan,
  ServerProtocol.vmess,
};

/// The longest a transport name is drawn.
const maximumDisplayedTransport = 24;

/// The transport named in a received server list. A Trojan badge in the
/// saved list has no transport, but the confirmation can show its declaration.
String? incomingServerTransport(ParsedServer server) {
  final transport =
      server.transport ??
      (server.protocol == ServerProtocol.trojan
          ? trimLikeGo(_linkParameters(server)?['type'] ?? '').toLowerCase()
          : null);
  if (transport == null || transport.isEmpty) return null;
  return clampedForDisplay(transport, maximum: maximumDisplayedTransport);
}

/// Reads [raw] on a worker: over [maximumIncomingLinkLength] or not finished is
/// [IncomingRefused].
Future<IncomingLink> readIncomingLink(String raw) async {
  if (raw.length > maximumIncomingLinkLength) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }
  return await parseOnWorker(raw, incomingLinkFrom) ??
      const IncomingRefused(IncomingRefusal.unreadable);
}

/// Only [ownDeepLinkScheme] is answered, so a bare `://` and `happ://` reach
/// nothing here. A payload with several servers is [IncomingConfigs], and one
/// with none that reads is refused.
IncomingLink incomingLinkFrom(String raw) {
  final link = ownSchemeLinkFrom(raw);
  if (link == null || link.length > maximumIncomingLinkLength) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }

  // A link is one line: a newline after an action would turn the rest into a
  // pasted config list.
  if (link.contains('\n') || link.contains('\r')) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }

  // Checked here and not in `importedLinkFrom`, which a paste also reads: a
  // device link must never arrive as a pasted config.
  final invitation = readLinkInvitation(link);
  if (invitation != null) return IncomingDeviceLink(invitation);

  return _incomingFromImported(importedLinkFrom(link));
}

IncomingLink _incomingFromImported(ImportedLink imported) => switch (imported) {
  ImportedSubscription(:final url) => _subscription(url),
  ImportedConfigs(:final blob) => _server(blob),
  ImportedRoutingProfile(:final json) => IncomingRoutingProfile(json),
  ImportedEncrypted() => const IncomingRefused(IncomingRefusal.encrypted),
  ImportedUnreadable() => const IncomingRefused(IncomingRefusal.unreadable),
};

/// Reads text a QR code carried that is not a link in the app's own scheme, as
/// the add stepper reads a paste: a server link, a subscription address or a
/// config opens its confirmation the way an import arrives, and anything that
/// reads as none of them is refused. A device link is never read here.
Future<IncomingLink> readScannedImport(String raw) async {
  if (raw.length > maximumIncomingLinkLength) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }
  return await parseOnWorker(raw, scannedImportFrom) ??
      const IncomingRefused(IncomingRefusal.unreadable);
}

IncomingLink scannedImportFrom(String raw) {
  final text = raw.trim();
  if (text.isEmpty || text.length > maximumIncomingLinkLength) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }
  return _incomingFromImported(importedLinkFrom(text));
}

/// Reads a device transfer on a worker under the config payload limit.
Future<IncomingLink> readReceivedConfig(String text) async =>
    await parseOnWorker(text, receivedConfigFrom) ??
    const IncomingRefused(IncomingRefusal.unreadable);

IncomingLink receivedConfigFrom(String text) {
  final (:config, :wireguardConfigName) = readConfigTransfer(text);
  return wireguardConfigName == null
      ? _incomingFromImported(importedLinkFrom(config))
      : _server(config, wireguardConfigName: wireguardConfigName);
}

IncomingLink _subscription(String url) {
  final address = Uri.tryParse(url.trim());
  if (address == null) return const IncomingRefused(IncomingRefusal.unreadable);

  return IncomingSubscription(
    url: url.trim(),
    warning: SubscriptionAddressWarning.of(address),
    maskedAddress: maskedAddressOf(address),
  );
}

String maskedAddressOf(Uri address) => maskedSubscriptionAddress(
  scheme: address.scheme,
  host: address.host,
  port: address.hasPort ? address.port : null,
);

/// The scheme, host and port of a subscription address, then
/// [subscriptionAddressMask]: what may be shown of an address that is a
/// credential, never its userinfo.
String maskedSubscriptionAddress({
  required String scheme,
  required String host,
  int? port,
}) =>
    '${displayedText('$scheme://${hostAndPort(host, port)}/')}$subscriptionAddressMask';

IncomingLink _server(String blob, {String? wireguardConfigName}) {
  final result = parseConfigBlob(
    blob,
    wireguardConfigName: wireguardConfigName,
  );
  if (result.servers.isEmpty) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }
  if (result.servers.length > 1) {
    return IncomingConfigs(blob, servers: result.servers);
  }

  final server = result.servers.single;
  final params = _linkParameters(server) ?? const <String, String>{};
  final fingerprint = params['fp'];

  final address = displayedText(hostAndPort(server.host, server.port));
  final name = displayedText(server.name);

  return IncomingServer(
    server: server,
    blob: blob,
    wireguardConfigName: wireguardConfigName,
    details: IncomingServerDetails(
      name: name.isEmpty ? address : name,
      address: address,
      security: _parameter(params, 'security'),
      serverName: _parameter(params, 'sni'),
      path: _parameter(params, 'path'),
      fingerprint:
          fingerprint == null || fingerprint.isEmpty
              ? null
              : displayedText(fingerprint),
      transport:
          server.transport == null
              ? null
              : clampedForDisplay(
                server.transport!,
                maximum: maximumDisplayedTransport,
              ),
      setsFingerprint: _fingerprintProtocols.contains(server.protocol),
    ),
  );
}

String? _parameter(Map<String, String> params, String key) {
  final value = params[key];
  if (value == null || value.trim().isEmpty) return null;
  return displayedText(value);
}

/// The settings a link names, under the URI form's keys, for the protocols that
/// carry any.
Map<String, String>? _linkParameters(ParsedServer server) {
  if (!_fingerprintProtocols.contains(server.protocol)) return null;
  if (server.protocol == ServerProtocol.vmess) {
    return readVmessLink(server.rawLink)?.params;
  }

  return firstQueryValues(rawLinkQuery(server.rawLink));
}

/// [rawLink] with its `fp` set to [fingerprint], or dropped when that is null,
/// so the engine takes the setting's. Only the `fp` changes: the rest of the
/// link, key and name included, is kept byte for byte, which is why a URI form
/// is edited as text and not rebuilt.
String linkWithFingerprint(String rawLink, String? fingerprint) {
  final link = rawLink.trim();
  final hash = link.indexOf('#');
  final beforeFragment = hash < 0 ? link : link.substring(0, hash);
  final fragment = hash < 0 ? '' : link.substring(hash);

  if (isVmessJsonLink(link)) {
    return vmessJsonLinkWithFingerprint(link, fingerprint);
  }

  final question = beforeFragment.indexOf('?');
  final base =
      question < 0 ? beforeFragment : beforeFragment.substring(0, question);
  final pairs = [
    if (question >= 0)
      for (final pair in beforeFragment.substring(question + 1).split('&'))
        if (pair.isNotEmpty && !_isFingerprintPair(pair)) pair,
    if (fingerprint != null) 'fp=${Uri.encodeQueryComponent(fingerprint)}',
  ];
  return '$base${pairs.isEmpty ? '' : '?${pairs.join('&')}'}$fragment';
}

bool _isFingerprintPair(String pair) => pair == 'fp' || pair.startsWith('fp=');
