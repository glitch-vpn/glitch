// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import 'config_blob.dart';
import 'deep_link_schemes.dart';
import 'flexible_base64.dart';
import 'link_parser.dart' show isRawWireguardConfig, maximumLinkLength;
import 'parse_failure.dart';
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
  const ImportedEncrypted(this.app);

  /// The name of the app the link was made for.
  final String app;
}

/// A `routing/add` or `routing/onadd` link's profile, as the JSON text peeled
/// from it. It imports no server and attaches to no subscription: it is laid
/// against the user's own rules (`planRoutingMerge`), and read by nothing else.
final class ImportedRoutingProfile extends ImportedLink {
  const ImportedRoutingProfile(this.json);

  final String json;
}

/// Several links in one text, of which the user keeps one. [links] are as they
/// were written, one for each thing they lead to; a subscription's is an address
/// that authorises its fetch.
final class ImportedSeveral extends ImportedLink {
  const ImportedSeveral(this.links);

  final List<String> links;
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
/// A lone http(s) address is a subscription, unless its query carries a usable
/// deep link: a bot's button can open web pages only, so it leads to one that opens
/// the app. That address is read as the link inside it, and is never fetched.
/// A deep link is `<scheme>://import|add/<payload>`, the scheme drawn from the set routing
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
      ? _atAddress(lines.single)
      : ImportedConfigs(input);
}

/// What a subscription's [address] turns out to be: the link its query carries,
/// else the subscription.
ImportedLink _atAddress(String address) =>
    _linkInQuery(address, depth: _Depth.link) ?? ImportedSubscription(address);

/// The first link in the query of [address] that can be used, read as it reads
/// on its own, else the first encrypted one, which names its app. A link that
/// leads to one more page is not used: the address shown to the user would then
/// not be the one fetched.
ImportedLink? _linkInQuery(String address, {required _Depth depth}) {
  ImportedEncrypted? encrypted;
  for (final link in _deepLinksInQuery(address)) {
    switch (_fromDeepLink(link, depth: depth)) {
      case null || ImportedUnreadable():
        break;
      case final ImportedEncrypted read:
        encrypted ??= read;
      case final usable:
        return usable;
    }
  }
  return encrypted;
}

/// How far inside what was handed over a link stands, which says what the
/// address it carries may be.
enum _Depth {
  /// Handed over itself: its address may be a page with a link.
  outer,

  /// Found on a page: its address may not be one more page.
  link,

  /// Looked at only to tell whether the address holding it is a page.
  linkInLink,
}

/// The links of [deepLinkSchemes] in the query of [address]. One written
/// unescaped as the whole query keeps the `&` of its own query; any other is a
/// parameter, or its value, percent-encoded once.
Iterable<String> _deepLinksInQuery(String address) sync* {
  final withoutFragment = address.split('#').first;
  final question = withoutFragment.indexOf('?');
  if (question < 0) return;
  final query = withoutFragment.substring(question + 1);
  if (query.length > maximumLinkLength) return;
  if (_isNamedDeepLink(query)) {
    final ampersand = query.indexOf('&');
    final ownQuery = query.indexOf('?');
    final ampersandIsItsOwn = ownQuery >= 0 && ownQuery < ampersand;
    yield ampersand < 0 || ampersandIsItsOwn
        ? query
        : query.substring(0, ampersand);
    return;
  }

  for (final parameter in query.split('&')) {
    final value = parameter.substring(parameter.indexOf('=') + 1);
    yield* {
      percentDecoded(parameter),
      percentDecoded(value),
    }.where(_isNamedDeepLink);
  }
}

/// Whether [text] is one line that names its scheme: a bare `://` says nothing
/// in a query.
bool _isNamedDeepLink(String text) {
  final lower = text.toLowerCase();
  return deepLinkSchemes.any((scheme) => lower.startsWith('$scheme://')) &&
      !text.contains(RegExp(r'[\r\n]'));
}

/// An `http(s)` address is a subscription unless it is also a proxy link with a
/// login or a name, such as `http://user:pass@host:8080#name`.
bool _isSubscriptionAddress(String value) {
  return isFetchableUrl(value) && !namesHttpProxyServer(value);
}

ImportedLink? _fromDeepLink(String value, {_Depth depth = _Depth.outer}) {
  final rest = afterDeepLinkScheme(value);
  if (rest == null) return null;

  final lower = rest.toLowerCase();
  if (_cryptAction.hasMatch(lower)) {
    // A link with no scheme is INCY's form too.
    final fromIncy = RegExp('^(?:incy)?://', caseSensitive: false);
    return ImportedEncrypted(fromIncy.hasMatch(value) ? 'INCY' : 'Happ');
  }

  if (lower.startsWith('routing/') || lower.startsWith('autorouting/')) {
    return switch (routingDeliveryFrom(value)) {
      RoutingProfileDelivered(:final json) when lower.startsWith('routing/') =>
        ImportedRoutingProfile(json),
      _ => const ImportedUnreadable(),
    };
  }

  for (final action in const ['import/', 'add/']) {
    if (lower.startsWith(action)) {
      return _fromPayload(rest.substring(action.length), depth: depth);
    }
  }
  return null;
}

/// The payload is tried as written, then percent-decoded, then as base64 of the
/// decoded text, so a bare address is never fed through the decoder and one that
/// already reads as an address keeps its own `%2F`. Percent-decoding precedes
/// base64 because a link may escape its padding. An address wins over configs
/// because a subscription is the shape both actions were documented for.
ImportedLink _fromPayload(String payload, {required _Depth depth}) {
  ImportedLink fromAddress(String address) => switch (depth) {
    _Depth.outer => _atAddress(address),
    _Depth.link when _linkInQuery(address, depth: _Depth.linkInLink) != null =>
      const ImportedUnreadable(),
    _Depth.link || _Depth.linkInLink => ImportedSubscription(address),
  };

  final written = payload.trim();
  final decoded = percentDecoded(written);

  for (final candidate in {written, decoded}) {
    if (_isSubscriptionAddress(candidate)) {
      return fromAddress(candidate.trim());
    }
    if (_carriesConfig(candidate)) return ImportedConfigs(candidate);
  }

  final text = decodeBase64Flexible(decoded)?.trim();
  if (text == null) return const ImportedUnreadable();
  if (_isSubscriptionAddress(text)) return fromAddress(text);
  return _carriesConfig(text)
      ? ImportedConfigs(text)
      : const ImportedUnreadable();
}

/// Asked of the parser rather than guessed from the text: a payload only counts
/// as configs when at least one entry in it is a server, read or refused as
/// unsupported, so a `file:` or a stray word is refused instead of being handed
/// on as a config that cannot parse.
bool _carriesConfig(String value) {
  final read = parseConfigBlob(value);
  return read.servers.isNotEmpty ||
      read.failures.any((failure) => failure is UnsupportedServer);
}

/// `crypt2/…` and a bare `crypt2` alike, so a truncated link is still named for
/// what it is rather than falling through to "could not be read".
final _cryptAction = RegExp(r'^crypt\d*(?:/|$)');

/// Reads text the user put in the add field. What [importedLinkFrom] can use
/// stands as it is; out of a message with other words around it, such as a
/// bot's, the one link or config it carries is taken. Several servers are one
/// list to add; several links of which one is a subscription or a whole
/// configuration are [ImportedSeveral]; two that lead to one subscription are
/// one; a text that carries nothing is [ImportedUnreadable].
ImportedLink pastedLinkFrom(String text) {
  final whole = importedLinkFrom(text);
  final runsIntoText =
      whole is ImportedSubscription && _runsIntoText(whole.url);
  // A message that begins with a deep link reads whole as that link, broken or
  // encrypted, so those readings do not say the message holds nothing else.
  if (whole is ImportedRoutingProfile ||
      whole is ImportedSubscription && !runsIntoText) {
    return whole;
  }
  if (_isWholeConfiguration(text)) {
    return _carriesConfig(text) ? whole : const ImportedUnreadable();
  }

  final found = <String, ImportedLink>{};
  final addresses = <String>{};
  for (final line in text.split('\n').map((line) => line.trim())) {
    for (final candidate in _linksIn(line)) {
      final link = importedLinkFrom(candidate);
      if (link is ImportedUnreadable) continue;
      if (link is ImportedConfigs && !_carriesConfig(link.blob)) continue;
      if (link is ImportedSubscription &&
          (_isTelegramPage(link.url) || !addresses.add(link.url))) {
        continue;
      }
      found[candidate] = link;
    }
  }

  if (found.isEmpty) {
    if (whole is ImportedEncrypted) return whole;
    return _carriesConfig(text) ? whole : const ImportedUnreadable();
  }
  if (found.length == 1) return found.values.single;
  final servers = [
    for (final link in found.values)
      if (link case ImportedConfigs(
        :final blob,
      ) when !_isWholeConfiguration(blob))
        blob,
  ];
  return servers.length == found.length
      ? ImportedConfigs(servers.join('\n'))
      : ImportedSeveral(found.keys.toList());
}

/// A configuration that would not read once other links stand beside it.
bool _isWholeConfiguration(String text) =>
    parseConfiguration(text) != null || isRawWireguardConfig(text);

/// A line that is a link itself is taken whole, since a server's name may hold
/// spaces. Out of any other line come its links, without the punctuation that
/// closes the sentence or the brackets around them.
Iterable<String> _linksIn(String line) {
  final isLink =
      _isSubscriptionAddress(line)
          ? !_runsIntoText(line)
          : switch (importedLinkFrom(line)) {
            ImportedConfigs(:final blob) => _carriesConfig(blob),
            _ => false,
          };
  if (isLink) return [line];
  return _linkInText
      .allMatches(line)
      .map(
        (match) => _withoutClosing(match[0]!, line.substring(0, match.start)),
      );
}

/// Whether the words after an address were written against it, as in
/// «https://…，请导入»: a full-width mark is escaped in an address, and stands
/// as it is only in the name after `#`.
bool _runsIntoText(String address) =>
    address.split('#').first.contains(RegExp('[$_fullWidthMarks]'));

/// [link] without what closes the sentence it stood in: a full stop and its
/// like, a bracket opened [before] it, and the marks (`*`, `_`) that open right
/// before it. A link's own last characters are often the same ones, so any
/// other stays.
String _withoutClosing(String link, String before) {
  var opened = before;
  var end = link.length;
  while (end > 0) {
    final last = link[end - 1];
    if (_sentenceEnds.contains(last)) {
      end--;
      continue;
    }
    if (_markupPairs.contains(last)) {
      if (!opened.endsWith(last)) break;
      opened = opened.substring(0, opened.length - 1);
      end--;
      continue;
    }
    final opening = _brackets[last];
    if (opening == null) break;
    final own = link.substring(0, end);
    final ownOpened = opening.allMatches(own).length;
    final ownClosed = last.allMatches(own).length;
    final leftOpen =
        opening.allMatches(before).length - last.allMatches(before).length;
    if (ownClosed <= ownOpened || leftOpen < ownClosed - ownOpened) break;
    end--;
  }
  return link.substring(0, end);
}

/// Telegram's own pages hold no server list, and a bot's message links to them
/// beside the subscription.
bool _isTelegramPage(String url) => const {
  't.me',
  'telegram.me',
  'telegram.org',
}.contains(Uri.tryParse(url)?.host);

final _linkInText = RegExp(
  '[a-z][a-z0-9+.\\-]*://'
  '(?:(?!\\]\\()[^\\s<>"«»“”#$_fullWidthMarks])+'
  '(?:#(?:(?!\\]\\()[^\\s<>"«»“”])*)?',
  caseSensitive: false,
);
const _fullWidthMarks = '。，、；：！？…（）［］【】「」『』《》〈〉‘’';
const _sentenceEnds = '.,;:!?。，、；：！？…';
const _markupPairs = "*_`'";
const _brackets = {')': '(', ']': '[', '}': '{'};
