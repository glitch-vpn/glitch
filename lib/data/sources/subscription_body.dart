// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'clash_document.dart';
import 'config_blob.dart';
import 'flexible_base64.dart';
import 'link_parser.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'subscription_metadata.dart';

typedef SubscriptionBody =
    ({
      List<ParsedServer> servers,
      List<ParseFailure> failures,
      SubscriptionMetadata metadata,
    });

/// Reads a subscription response body in whichever of the four documented
/// shapes it arrived in. Metadata comes back even when nothing parsed, so a
/// body that carries only `#` lines still names and dates the subscription.
SubscriptionBody parseSubscriptionBody(String raw) {
  final body = _decodedWholeBody(raw) ?? raw;

  if (body.contains('[Interface]')) {
    final blob = parseConfigBlob(body);
    return (
      servers: blob.servers,
      failures: blob.failures,
      metadata: SubscriptionMetadata.empty,
    );
  }

  final clash = parseClashProxies(body);
  if (clash != null) {
    return (
      servers: clash.servers,
      failures: clash.failures,
      metadata: SubscriptionMetadata.empty,
    );
  }

  return _readLines(body);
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

  return decoded.contains('://') || decoded.contains('[Interface]')
      ? decoded
      : null;
}

SubscriptionBody _readLines(String body) {
  final servers = <ParsedServer>[];
  final failures = <ParseFailure>[];
  final hashLines = <String>[];

  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('#')) {
      hashLines.add(line);
      continue;
    }

    switch (parseLink(line)) {
      case LinkParsed(:final server):
        servers.add(server);
      case LinkFailed(:final failure):
        failures.add(failure);
    }
  }

  return (
    servers: servers,
    failures: failures,
    metadata: parseMetadataLines(hashLines),
  );
}

final _whitespace = RegExp(r'\s');
