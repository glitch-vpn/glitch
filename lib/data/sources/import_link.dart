// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import 'config_blob.dart';
import 'deep_link_schemes.dart';
import 'flexible_base64.dart';
import 'payload_limit.dart';
import 'routing_delivery.dart';
import 'share_link_server.dart' show namesHttpProxyServer;

/// What a pasted blob or a handed-over deep link turns out to be.
sealed class ImportedLink {
  const ImportedLink();
}

/// An address to fetch a server list from. Carries a URL that authorises that
/// fetch, so it is handed to the repository and never drawn.
final class ImportedSubscription extends ImportedLink {
  const ImportedSubscription(this.url);

  final String url;
}

/// Server configs to store as they are — a deep link can wrap a single link or
/// a whole `.conf` instead of a subscription address.
final class ImportedConfigs extends ImportedLink {
  const ImportedConfigs(this.blob);

  final String blob;
}

/// A `crypt` link: the payload is encrypted with a key the issuing client keeps
/// (`happ://crypt2…` is RSA, `incy://crypt1` is AES-GCM), so no third-party
/// client can read it. Recognised only to say so.
final class ImportedEncrypted extends ImportedLink {
  const ImportedEncrypted();
}

/// A `routing/add` or `routing/onadd` link's profile, as the JSON text peeled
/// from it. It imports no server and attaches to no subscription: it is laid
/// against the user's own rules (`planRoutingMerge`), and read by nothing else.
final class ImportedRoutingProfile extends ImportedLink {
  const ImportedRoutingProfile(this.json);

  final String json;
}

/// A link this app answers for, carrying something it cannot use. Kept apart
/// from [ImportedConfigs] so the address is not handed to the config parser only
/// to come back as an unreadable entry, which would blame the wrong thing.
final class ImportedUnreadable extends ImportedLink {
  const ImportedUnreadable();
}

/// Reads what the user pasted, or what a deep link handed over. Everything gets
/// an answer: text this layer has no claim on is [ImportedConfigs] verbatim, so
/// no caller has to invent a case for it.
///
/// A lone http(s) address is a subscription. A deep link is
/// `<scheme>://import|add/<payload>`, the scheme drawn from the set routing
/// delivery already accepts, and its payload — plain or base64 — is a
/// subscription address when it reads as one and configs when it parses as one,
/// percent-encoded or not. `routing/add|onadd/<base64>` is a routing profile
/// ([ImportedRoutingProfile]) read by the routing delivery's own peeler;
/// `autorouting/` and `routing/off` are not something a link may ask for and read
/// as [ImportedUnreadable].
///
/// Read on a worker and capped as a subscription body is; a payload over the
/// cap, or one the worker could not finish, is [ImportedUnreadable].
Future<ImportedLink> readImportedLink(String input) async =>
    await parseOnWorker(input, importedLinkFrom) ?? const ImportedUnreadable();

ImportedLink importedLinkFrom(String input) {
  final deepLink = _fromDeepLink(input.trim());
  if (deepLink != null) return deepLink;

  final lines = [
    for (final line in input.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  return lines.length == 1 && _isSubscriptionAddress(lines.single)
      ? ImportedSubscription(lines.single)
      : ImportedConfigs(input);
}

/// An `http(s)` address is a subscription unless it is also a proxy link with a
/// login or a name, such as `http://user:pass@host:8080#name`.
bool _isSubscriptionAddress(String value) {
  return isFetchableUrl(value) && !namesHttpProxyServer(value);
}

ImportedLink? _fromDeepLink(String value) {
  final rest = afterDeepLinkScheme(value);
  if (rest == null) return null;

  final lower = rest.toLowerCase();
  if (_cryptAction.hasMatch(lower)) return const ImportedEncrypted();

  if (lower.startsWith('routing/') || lower.startsWith('autorouting/')) {
    return switch (routingDeliveryFrom(value)) {
      RoutingProfileDelivered(:final json) when lower.startsWith('routing/') =>
        ImportedRoutingProfile(json),
      _ => const ImportedUnreadable(),
    };
  }

  for (final action in const ['import/', 'add/']) {
    if (lower.startsWith(action)) {
      return _fromPayload(rest.substring(action.length));
    }
  }
  return null;
}

/// The payload is tried as written, then percent-decoded, then as base64 of the
/// decoded text, so a bare address is never fed through the decoder and one that
/// already reads as an address keeps its own `%2F`. Percent-decoding precedes
/// base64 because a link may escape its padding. An address wins over configs
/// because a subscription is the shape both actions were documented for.
ImportedLink _fromPayload(String payload) {
  final written = payload.trim();
  final decoded = percentDecoded(written);

  for (final candidate in {written, decoded}) {
    if (_isSubscriptionAddress(candidate)) {
      return ImportedSubscription(candidate);
    }
    if (_carriesConfig(candidate)) return ImportedConfigs(candidate);
  }

  final text = decodeBase64Flexible(decoded)?.trim();
  if (text == null) return const ImportedUnreadable();
  if (_isSubscriptionAddress(text)) return ImportedSubscription(text);
  return _carriesConfig(text)
      ? ImportedConfigs(text)
      : const ImportedUnreadable();
}

/// Asked of the parser rather than guessed from the text: a payload only counts
/// as configs when at least one entry in it actually reads as a server, so a
/// `file:` or a stray word is refused instead of being handed on as a config
/// that cannot parse.
bool _carriesConfig(String value) => parseConfigBlob(value).servers.isNotEmpty;

/// `crypt2/…` and a bare `crypt2` alike, so a truncated link is still named for
/// what it is rather than falling through to "could not be read".
final _cryptAction = RegExp(r'^crypt\d+(?:/|$)');
