// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';

import 'clash_document.dart' show namesClashProxies;
import 'config_blob.dart';
import 'flexible_base64.dart';
import 'entry_reader.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'payload_limit.dart';
import 'share_link_server.dart' show unreadHttpEntry;
import 'subscription_metadata.dart';

typedef SubscriptionBody =
    ({
      List<ParsedServer> servers,
      List<ParseFailure> failures,
      SubscriptionMetadata metadata,
      List<ParsedServer> signedOnly,
      List<String> placeholders,
    });

/// [body] as a provider that did not vouch for it reads: the `http(s)://`
/// proxy lines, which a captive portal's page can spell too, are unreadable
/// lines and no servers.
SubscriptionBody withoutSignedOnlyServers(SubscriptionBody body) {
  if (body.signedOnly.isEmpty) return body;
  final signedOnly = Set<ParsedServer>.identity()..addAll(body.signedOnly);
  return _withoutPlaceholders((
    servers: [
      for (final server in body.servers)
        if (!signedOnly.contains(server)) server,
    ],
    failures: [
      ...body.failures,
      for (final server in body.signedOnly) unreadHttpEntry(server.rawLink),
    ],
    metadata: body.metadata,
    signedOnly: const [],
    placeholders: body.placeholders,
  ));
}

/// Reads a subscription response body in whichever of the documented
/// shapes it arrived in. Metadata comes back even when nothing parsed, so a
/// body that carries only `#` lines still names and dates the subscription.
/// 3x-ui's notes are told from servers by what came with them, [headers]. A list
/// is read up to the first server past [maximumAnsweredServers].
SubscriptionBody parseSubscriptionBody(
  String raw, {
  SubscriptionMetadata headers = SubscriptionMetadata.empty,
  DateTime? now,
}) {
  final body = _readBody(raw);
  final told = mergeMetadata(headers, body.metadata);
  return _withoutPlaceholders(
    body,
    isOver: told.userinfo?.isSpentAt(now ?? DateTime.now()) ?? false,
    announce: told.announce,
  );
}

/// A panel that gives no servers may put its words in their place: a list of
/// links to nowhere, each named by a line of the text. A list of nothing else
/// holds no server, and the names go to `placeholders`. Beside a real server
/// such a line stays, as the provider's own row of facts.
SubscriptionBody _withoutPlaceholders(
  SubscriptionBody body, {
  bool isOver = false,
  String? announce,
}) {
  bool isBlocked(ParseFailure failure) =>
      failure is BlockingConfiguration && failure.entry == announce;
  final placeholders = [
    for (final server in body.servers)
      if (server.isNote || isOver && server.isLocalNote) server.name,
  ];
  if (placeholders.length < body.servers.length) return body;
  return (
    servers: const [],
    failures: body.failures.whereNot(isBlocked).toList(),
    metadata: body.metadata,
    signedOnly: const [],
    placeholders: [
      ...placeholders,
      for (final failure in body.failures.where(isBlocked)) failure.entry,
    ],
  );
}

SubscriptionBody _readBody(String raw) {
  final body = _decodedWholeBody(raw) ?? raw;

  final document =
      isRawWireguardConfig(body)
          ? parseConfigBlob(body)
          : parseConfiguration(body);
  if (document != null) {
    return (
      servers: document.servers,
      failures: document.failures,
      metadata: SubscriptionMetadata.empty,
      signedOnly: _httpServers(document.servers),
      placeholders: const [],
    );
  }

  if (_isEngineConfig(body)) {
    return (
      servers: const [],
      failures: const [UnsupportedScheme('<JSON config>', 'json')],
      metadata: SubscriptionMetadata.empty,
      signedOnly: const [],
      placeholders: const [],
    );
  }

  return _readLines(body);
}

List<ParsedServer> _httpServers(List<ParsedServer> servers) => [
  for (final server in servers)
    if (server.protocol == ServerProtocol.http) server,
];

/// A whole engine configuration that no reader took: sing-box's, one that names
/// no outbound, or broken JSON.
bool _isEngineConfig(String body) {
  final text = body.trimLeft();
  return (text.startsWith('{') || text.startsWith('[')) &&
      text.contains('"outbounds"') &&
      !holdsLinkLine(text);
}

/// A base64 body is the whole body, so it is decoded before anything else
/// reads it; a body that is not base64 falls through untouched. Line breaks go
/// first because panels wrap the payload and `base64.decode` refuses them.
///
/// Decoding is only accepted when it produced something that could be a body:
/// short plain text is valid base64 surprisingly often.
String? _decodedWholeBody(String raw) {
  final packed = raw.replaceAll(_whitespace, '');
  if (packed.isEmpty) return null;

  final decoded = decodeBase64Flexible(packed);
  if (decoded == null) return null;

  return decoded.contains('://') ||
          isRawWireguardConfig(decoded) ||
          _isEngineConfig(decoded) ||
          namesClashProxies(decoded)
      ? decoded
      : null;
}

SubscriptionBody _readLines(String body) {
  final reader = EntryReader();
  final hashLines = <String>[];
  final exportBudget = ImportExpansionBudget();

  for (final line in splitBlobEntries(body)) {
    if (reader.servers.length > maximumAnsweredServers) break;
    if (line.startsWith('#')) {
      hashLines.add(line);
      continue;
    }
    if (!_namesServer(line)) {
      reader.failures.add(const UnsupportedScheme('<unrecognised input>', ''));
      continue;
    }

    reader.read(
      () => parseLinkEntries(line, exportBudget: exportBudget),
      MalformedLink(redactEntry(line), 'unreadable link'),
    );
  }

  // Beside no server a line that sets nothing is not known to say there is none.
  if (reader.servers.isEmpty &&
      reader.failures.isEmpty &&
      hashLines.any(
        (line) => parseMetadataLines([line]) == SubscriptionMetadata.empty,
      )) {
    reader.failures.add(const UnsupportedScheme('#', ''));
  }

  return (
    servers: reader.servers,
    failures:
        reader.servers.isEmpty && namesClashProxies(body)
            ? const [
              MalformedLink('<unrecognised input>', 'unreadable configuration'),
            ]
            : reader.failures,
    metadata: parseMetadataLines(hashLines),
    signedOnly: _httpServers(reader.servers),
    placeholders: const [],
  );
}

/// Whether [line] of a list can be a server. Prose with an address in it, the
/// markup of a page and a link to a provider's bot cannot.
bool _namesServer(String line) =>
    isRawWireguardConfig(line) ||
    holdsLinkLine(line) && !line.startsWith(_telegramLink);

final _telegramLink = RegExp('tg://', caseSensitive: false);

final _whitespace = RegExp(r'\s');
