// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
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

/// What the add stepper confirms and then adds: a subscription or one server.
sealed class IncomingImport extends IncomingLink {
  const IncomingImport();
}

/// A subscription address. [url] is a credential, so it goes to the repository
/// and nowhere else; [maskedAddress] is what may be shown.
final class IncomingSubscription extends IncomingImport {
  const IncomingSubscription({
    required this.url,
    required this.maskedAddress,
    this.insecure = false,
  });

  final String url;

  /// The address is http or on the user's own network: the confirmation warns
  /// as a pasted address does, and Add still goes on.
  final bool insecure;

  /// The scheme and host the address names, then [subscriptionAddressMask].
  final String maskedAddress;

  @override
  String toString() => 'IncomingSubscription($maskedAddress)';
}

/// One server config. [server] keeps the link, which holds the server's key, so
/// only [details] is drawn.
final class IncomingServer extends IncomingImport {
  const IncomingServer({required this.server, required this.details});

  final ParsedServer server;
  final IncomingServerDetails details;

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

/// Several servers in one link. The add stepper holds [blob] itself and shows
/// [servers] by name, protocol and host; [blob] holds their keys, so it is
/// stored on Add exactly as a paste of it would be and never drawn.
final class IncomingConfigs extends IncomingLink {
  const IncomingConfigs({required this.blob, required this.servers});

  final String blob;
  final List<IncomingServerEntry> servers;

  @override
  String toString() => 'IncomingConfigs(${servers.length})';
}

/// One server of [IncomingConfigs] as it is drawn: each field cut and cleaned,
/// and no key among them.
class IncomingServerEntry {
  const IncomingServerEntry({
    required this.name,
    required this.protocol,
    required this.address,
    this.transport,
  });

  final String name;
  final ServerProtocol protocol;
  final String address;
  final String? transport;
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

/// The longest a field of a server link is drawn.
const maximumDisplayedLinkValue = 256;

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

  return switch (importedLinkFrom(link)) {
    ImportedSubscription(:final url) => _subscription(url),
    ImportedConfigs(:final blob) => _server(blob),
    ImportedRoutingProfile(:final json) => IncomingRoutingProfile(json),
    ImportedEncrypted() => const IncomingRefused(IncomingRefusal.encrypted),
    ImportedUnreadable() => const IncomingRefused(IncomingRefusal.unreadable),
  };
}

IncomingLink _subscription(String url) {
  final address = Uri.tryParse(url.trim());
  if (address == null) return const IncomingRefused(IncomingRefusal.unreadable);

  return IncomingSubscription(
    url: url.trim(),
    insecure: address.scheme == 'http' || isLocalHost(address.host),
    maskedAddress: maskedSubscriptionAddress(
      scheme: address.scheme,
      authority: _hostAndPort(
        address.host,
        address.hasPort ? address.port : null,
      ),
    ),
  );
}

/// The scheme and host of a subscription address, then
/// [subscriptionAddressMask]: what may be shown of an address that is a
/// credential. [authority] is the host with its port, never userinfo.
String maskedSubscriptionAddress({
  required String scheme,
  required String authority,
}) => '${_forDisplay('$scheme://$authority/')}$subscriptionAddressMask';

IncomingLink _server(String blob) {
  final result = parseConfigBlob(blob);
  if (result.servers.isEmpty) {
    return const IncomingRefused(IncomingRefusal.unreadable);
  }
  if (result.servers.length > 1) {
    return IncomingConfigs(
      blob: blob,
      servers: [
        for (final server in result.servers)
          IncomingServerEntry(
            name: _forDisplay(server.name),
            protocol: server.protocol,
            address: _forDisplay(_hostAndPort(server.host, server.port)),
            transport:
                server.transport == null
                    ? null
                    : clampedForDisplay(
                      server.transport!,
                      maximum: maximumDisplayedTransport,
                    ),
          ),
      ],
    );
  }

  final server = result.servers.single;
  final params = _linkParameters(server) ?? const <String, String>{};
  final fingerprint = params['fp'];

  return IncomingServer(
    server: server,
    details: IncomingServerDetails(
      name: _forDisplay(server.name),
      address: _forDisplay(_hostAndPort(server.host, server.port)),
      security: _parameter(params, 'security'),
      serverName: _parameter(params, 'sni'),
      path: _parameter(params, 'path'),
      fingerprint:
          fingerprint == null || fingerprint.isEmpty
              ? null
              : _forDisplay(fingerprint),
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
  return _forDisplay(value);
}

String _forDisplay(String value) =>
    clampedForDisplay(value, maximum: maximumDisplayedLinkValue);

String _hostAndPort(String host, int? port) {
  final shown = host.contains(':') ? '[$host]' : host;
  return port == null ? shown : '$shown:$port';
}

/// The settings a link names, under the URI form's keys, for the protocols that
/// carry any.
Map<String, String>? _linkParameters(ParsedServer server) {
  if (!_fingerprintProtocols.contains(server.protocol)) return null;
  if (server.protocol == ServerProtocol.vmess) {
    return readVmessLink(server.rawLink)?.params;
  }

  final link = server.rawLink;
  final question = link.indexOf('?');
  if (question < 0) return null;
  final hash = link.indexOf('#', question);
  return firstQueryValues(
    link.substring(question + 1, hash < 0 ? link.length : hash),
  );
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
