// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import 'flexible_base64.dart';

/// What `subscription-userinfo` carried.
///
/// [hidden] is the documented `0` form. Merging has to tell it apart from a
/// response that did not carry the field at all: the first says "draw no
/// traffic block", the second lets the body fill the field in.
class TrafficInfo {
  const TrafficInfo({
    this.up = 0,
    this.down = 0,
    this.total = 0,
    this.expiresAt,
  }) : hidden = false;

  const TrafficInfo.hidden()
    : up = 0,
      down = 0,
      total = 0,
      expiresAt = null,
      hidden = true;

  final int up;
  final int down;

  /// `0` is unlimited rather than exhausted, and the bar renders as unmetered.
  final int total;
  final DateTime? expiresAt;
  final bool hidden;

  bool isSpentAt(DateTime now) =>
      !(expiresAt?.isAfter(now) ?? true) || total > 0 && up + down >= total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrafficInfo &&
          other.up == up &&
          other.down == down &&
          other.total == total &&
          other.expiresAt == expiresAt &&
          other.hidden == hidden;

  @override
  int get hashCode => Object.hash(up, down, total, expiresAt, hidden);

  @override
  String toString() =>
      hidden
          ? 'TrafficInfo.hidden()'
          : 'TrafficInfo(up: $up, down: $down, total: $total, '
              'expires: $expiresAt)';
}

/// Everything a subscription says about itself, from the response headers or
/// from `#` lines in the body. Every field is optional: a response carries what
/// it wants to and the reader states what the last fetch said.
///
/// No `toString`: [newUrl] and [fallbackUrl] authorise a fetch exactly as the
/// stored subscription address does, and `debugPrint` survives a release build.
class SubscriptionMetadata {
  const SubscriptionMetadata({
    this.title,
    this.updateIntervalHours,
    this.supportUrl,
    this.webPageUrl,
    this.routing,
    this.routingEnabled,
    this.perAppProxyMode,
    this.perAppProxyList,
    this.newUrl,
    this.newDomain,
    this.fallbackUrl,
    this.userinfo,
    this.refillAt,
    this.announce,
  });

  static const empty = SubscriptionMetadata();

  final String? title;

  /// Whole hours, and positive. Clamping to a range the client accepts belongs
  /// to the repository, which owns the fallback interval.
  final int? updateIntervalHours;
  final String? supportUrl;
  final String? webPageUrl;

  /// Base64 or a link, left as it arrived: the routing profile parser owns it.
  final String? routing;

  /// `routing-enable`, the other spelling of the same request: false is the
  /// provider taking its rules back.
  final bool? routingEnabled;

  /// `per-app-proxy-mode` and `per-app-proxy-list` as they arrived: the list is
  /// untrusted text, read by `providerAppListFrom`.
  final String? perAppProxyMode;
  final String? perAppProxyList;
  final String? newUrl;
  final String? newDomain;
  final String? fallbackUrl;
  final TrafficInfo? userinfo;

  /// When the traffic quota next resets. Its own header rather than a
  /// `subscription-userinfo` field.
  final DateTime? refillAt;

  DateTime? nextRefillAfter(DateTime now) =>
      refillAt?.isAfter(now) ?? false ? refillAt : null;

  /// The provider's `announce`, as plain text clamped to
  /// [Subscriptions.announceLimit].
  final String? announce;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionMetadata &&
          other.title == title &&
          other.updateIntervalHours == updateIntervalHours &&
          other.supportUrl == supportUrl &&
          other.webPageUrl == webPageUrl &&
          other.routing == routing &&
          other.routingEnabled == routingEnabled &&
          other.perAppProxyMode == perAppProxyMode &&
          other.perAppProxyList == perAppProxyList &&
          other.newUrl == newUrl &&
          other.newDomain == newDomain &&
          other.fallbackUrl == fallbackUrl &&
          other.userinfo == userinfo &&
          other.refillAt == refillAt &&
          other.announce == announce;

  @override
  int get hashCode => Object.hash(
    title,
    updateIntervalHours,
    supportUrl,
    webPageUrl,
    routing,
    routingEnabled,
    perAppProxyMode,
    perAppProxyList,
    newUrl,
    newDomain,
    fallbackUrl,
    userinfo,
    refillAt,
    announce,
  );
}

SubscriptionMetadata parseMetadataHeaders(Map<String, String> headers) {
  final fields = <String, String>{};
  for (final header in headers.entries) {
    final key = header.key.trim().toLowerCase();
    if (key.isNotEmpty) fields[key] = header.value;
  }
  return _read(fields);
}

/// The `#` is optional so a caller may hand over the line as it stood in the
/// body or the key it already stripped.
SubscriptionMetadata parseMetadataLines(Iterable<String> hashLines) {
  final fields = <String, String>{};

  for (final line in hashLines) {
    final text = line.trim();
    final body = text.startsWith('#') ? text.substring(1).trim() : text;

    final colon = body.indexOf(':');
    if (colon <= 0) continue;

    final key = body.substring(0, colon).trim().toLowerCase();
    if (key.isNotEmpty) fields[key] = body.substring(colon + 1);
  }

  return _read(fields);
}

/// The header wins over the body field by field, so a body line fills in only
/// what the response left out.
SubscriptionMetadata mergeMetadata(
  SubscriptionMetadata header,
  SubscriptionMetadata body,
) => SubscriptionMetadata(
  title: header.title ?? body.title,
  updateIntervalHours: header.updateIntervalHours ?? body.updateIntervalHours,
  supportUrl: header.supportUrl ?? body.supportUrl,
  webPageUrl: header.webPageUrl ?? body.webPageUrl,
  routing: header.routing ?? body.routing,
  routingEnabled: header.routingEnabled ?? body.routingEnabled,
  perAppProxyMode: header.perAppProxyMode ?? body.perAppProxyMode,
  perAppProxyList: header.perAppProxyList ?? body.perAppProxyList,
  newUrl: header.newUrl ?? body.newUrl,
  newDomain: header.newDomain ?? body.newDomain,
  fallbackUrl: header.fallbackUrl ?? body.fallbackUrl,
  userinfo: header.userinfo ?? body.userinfo,
  refillAt: header.refillAt ?? body.refillAt,
  announce: header.announce ?? body.announce,
);

SubscriptionMetadata _read(Map<String, String> fields) {
  String? value(String key) => fields[key]?.trim().nullIfEmpty;

  return SubscriptionMetadata(
    title: _title(fields),
    updateIntervalHours: _wholeHours(value('profile-update-interval')),
    supportUrl: value('support-url'),
    webPageUrl: value('profile-web-page-url') ?? value('homepage'),
    routing: value('routing'),
    routingEnabled: _onOff(value('routing-enable')),
    perAppProxyMode: value('per-app-proxy-mode'),
    perAppProxyList: value('per-app-proxy-list'),
    newUrl: value('new-url'),
    newDomain: value('new-domain'),
    fallbackUrl: value('fallback-url'),
    userinfo: _userinfo(value('subscription-userinfo')),
    refillAt: _epochDate(value('subscription-refill-date')),
    announce: _announce(value('announce')),
  );
}

/// Text the provider wrote, reduced to one plain line. A `base64:` value is
/// decoded the way a title is.
String? _announce(String? value) {
  if (value == null) return null;
  final text = clampedForDisplay(
    _decoded(value),
    maximum: Subscriptions.announceLimit,
  );
  return text.isEmpty ? null : text;
}

String? _title(Map<String, String> fields) {
  final named =
      fields['profile-title']?.trim().nullIfEmpty ??
      fields['subscription-name']?.trim().nullIfEmpty;
  if (named != null) return _decoded(named);

  final disposition = fields['content-disposition']?.trim().nullIfEmpty;
  return disposition == null ? null : _filename(disposition);
}

/// A `base64:` value that does not decode is the title itself, prefix and all —
/// a name may legitimately start with the word.
String _decoded(String value) {
  const marker = 'base64:';
  if (!value.toLowerCase().startsWith(marker)) return value;

  return decodeBase64Flexible(
        value.substring(marker.length),
      )?.trim().nullIfEmpty ??
      value;
}

/// `attachment; filename="My VPN.txt"`, and the RFC 5987 form panels send when
/// the name is not ASCII. The extension is a transport artefact, not part of
/// the name a user reads.
String? _filename(String disposition) {
  String? encoded;
  String? plain;

  for (final part in disposition.split(';')) {
    final equals = part.indexOf('=');
    if (equals <= 0) continue;

    final key = part.substring(0, equals).trim().toLowerCase();
    final value = part.substring(equals + 1).trim();
    if (key == 'filename*') encoded = value;
    if (key == 'filename') plain = value;
  }

  final name = (encoded == null ? null : _extendedValue(encoded)) ?? plain;
  if (name == null) return null;

  final unquoted = _unquoted(name);
  final dot = unquoted.lastIndexOf('.');
  if (dot <= 0) return unquoted.nullIfEmpty;

  final extension = unquoted.substring(dot + 1).toLowerCase();
  return (_fileExtensions.contains(extension)
          ? unquoted.substring(0, dot)
          : unquoted)
      .nullIfEmpty;
}

/// Null where the escapes do not decode as UTF-8, the ISO-8859-1 form RFC 5987
/// also allows among them.
String? _extendedValue(String value) {
  final quote = value.indexOf("''");
  if (quote < 0) return value;

  try {
    return Uri.decodeComponent(value.substring(quote + 2));
  } on ArgumentError {
    return null;
  } on FormatException {
    return null;
  }
}

String _unquoted(String value) =>
    value.length >= 2 && value.startsWith('"') && value.endsWith('"')
        ? value.substring(1, value.length - 1).trim()
        : value;

int? _wholeHours(String? value) {
  final hours = value == null ? null : int.tryParse(value);
  return hours != null && hours > 0 ? hours : null;
}

/// The spellings panels write a switch in, and nothing else: a value neither
/// list recognises leaves the field unset rather than reading as off.
bool? _onOff(String? value) => switch (value?.toLowerCase()) {
  '0' || 'false' || 'off' => false,
  '1' || 'true' || 'on' => true,
  _ => null,
};

TrafficInfo? _userinfo(String? value) {
  if (value == null) return null;
  if (value == '0') return const TrafficInfo.hidden();

  final numbers = <String, int>{};
  for (final pair in value.split(';')) {
    final equals = pair.indexOf('=');
    if (equals <= 0) continue;

    final number = int.tryParse(pair.substring(equals + 1).trim());
    if (number != null) {
      numbers[pair.substring(0, equals).trim().toLowerCase()] = number;
    }
  }

  if (!numbers.keys.any(_userinfoKeys.contains)) return null;

  return TrafficInfo(
    up: numbers['upload'] ?? 0,
    down: numbers['download'] ?? 0,
    total: numbers['total'] ?? 0,
    expiresAt: _epochInstant(numbers['expire']),
  );
}

/// Panels disagree on the unit and send both. The documented cutoff decides: a
/// value above it is centuries away in seconds, so it was milliseconds. One
/// outside the plausible window is refused rather than thrown, because this
/// reads inside a refresh whose only handler is for a store failure.
///
/// `int.tryParse` also takes `0x` and a sign, either of which reaches the same
/// range, so only decimal digits are handed to it.
DateTime? _epochDate(String? value) =>
    value != null && _decimal.hasMatch(value)
        ? _epochInstant(int.tryParse(value))
        : null;

DateTime? _epochInstant(int? epoch) {
  if (epoch == null || epoch <= 0) return null;

  final seconds = epoch > _millisecondsAbove ? epoch ~/ 1000 : epoch;
  return seconds > _secondsAt2100
      ? null
      : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

final _decimal = RegExp(r'^\d+$');
const _millisecondsAbove = 32000000000;
const _secondsAt2100 = 4102444800;
const _userinfoKeys = {'upload', 'download', 'total', 'expire'};
const _fileExtensions = {'txt', 'yaml', 'yml', 'json', 'conf', 'dat', 'b64'};

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
