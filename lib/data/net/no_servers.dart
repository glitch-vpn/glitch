// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import '../repositories/notice_repository.dart' show refusalPlainText;
import '../sources/link_parser.dart' show holdsLinkLine;
import '../sources/parse_failure.dart';
import '../sources/subscription_body.dart';
import '../sources/subscription_metadata.dart';
import 'response_policy.dart';

/// Why the last try of a subscription brought no servers, in the order one wins
/// over another. Each is something the answer, or its absence, stated.
enum NoServersReason {
  /// The device has no network at all.
  offline,

  /// The device has a network and the address did not answer on it: no name, a
  /// refused, broken or timed-out connection, a failed handshake.
  unreachable,

  /// The provider's server answered a `5xx`, a `408` or a `429`.
  providerDown,

  /// The panel said that the subscription is on as many devices as it takes.
  deviceLimit,

  /// The subscription has expired.
  ended,

  /// The provider asked for payment without a past end or a spent allowance.
  paymentRequired,

  /// The allowance in this answer has been used up.
  trafficUsed,

  /// Any other `4xx`.
  refused,

  /// The answer lists servers, none of which this app reads.
  unreadable,

  /// The document contains neither server entries nor a list with none.
  noSubscription,

  /// The answer lists none.
  empty,
}

/// What a try that brought no servers came to: the one record every screen
/// reads. The provider's support and account addresses stay on the subscription.
///
/// No `toString`: [providerText] is a stranger's text, which may quote an
/// address, and `debugPrint` survives a release build.
class NoServers {
  const NoServers(
    this.reason, {
    this.failure,
    this.providerText,
    this.expiresAt,
    this.refillAt,
    this.unreadCount = 0,
    this.unreadKinds = const [],
    this.nextTryAt,
    this.scheduledTries = 0,
    this.keepsServers = false,
    this.letThrough = false,
  });

  final NoServersReason reason;

  /// The technical reason, for whoever writes to support; null when the
  /// provider answered as it should and the answer held no servers.
  final FetchFailure? failure;

  /// What the provider wrote with the answer, as plain text of at most
  /// [Subscriptions.announceLimit] characters.
  final String? providerText;

  /// A refusal can date the spent allowance without replacing the saved plan.
  final DateTime? expiresAt;
  final DateTime? refillAt;

  /// How many servers of the answer the app does not read, and their kinds
  /// (`ssr`, `snell`), each once. A kind the answer does not name is left out.
  final int unreadCount;
  final List<String> unreadKinds;

  /// When the app tries again by itself. Null when no hour brings the next try:
  /// with no network, once the provider said `410` to a subscription that had
  /// worked, and while the subscription still holds servers from before, which
  /// keeps its own interval.
  final DateTime? nextTryAt;

  /// How many tries in a row the schedule made since the person, the network or
  /// the app's return last asked for one.
  final int scheduledTries;

  /// The old list is still selectable. Its status line explains this answer
  /// where an empty list has its own explanation.
  final bool keepsServers;

  /// The person let the download past the kill switch, so this says more than
  /// that the kill switch holds.
  final bool letThrough;

  NoServers scheduled({
    required int tries,
    required DateTime? nextTryAt,
    bool keepsServers = false,
    bool letThrough = false,
  }) => NoServers(
    reason,
    failure: failure,
    providerText: providerText,
    expiresAt: expiresAt,
    refillAt: refillAt,
    unreadCount: unreadCount,
    unreadKinds: unreadKinds,
    nextTryAt: nextTryAt,
    scheduledTries: tries,
    keepsServers: keepsServers,
    letThrough: letThrough,
  );
}

/// The waits before the app's own tries of a subscription with no servers. The
/// last one repeats.
const noServersRetryLadder = [
  Duration(minutes: 1),
  Duration(minutes: 5),
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(hours: 1),
];

/// When the next try is, after [scheduledTries] of the schedule's own, never
/// before the moment a `Retry-After` holds the app back to.
DateTime nextNoServersTry(
  DateTime now, {
  required int scheduledTries,
  DateTime? heldUntil,
}) {
  final step =
      noServersRetryLadder[scheduledTries.clamp(
        0,
        noServersRetryLadder.length - 1,
      )];
  final next = now.add(step);
  return heldUntil != null && heldUntil.isAfter(next) ? heldUntil : next;
}

/// List replacement needs every failed line. Only a list contributes entries
/// to the update toast, and only a provider can supply words in their place.
class SubscriptionDocument {
  SubscriptionDocument(String text, this.body, {required bool signed})
    : unread = unreadServerKinds(body, source: text) {
    final message =
        !isList && body.placeholders.isEmpty && body.failures.isNotEmpty;
    isPage = message && (!signed || text.trimLeft().startsWith('<'));
    words =
        message && !isPage && body.metadata == SubscriptionMetadata.empty
            ? refusalWords(text)
            : null;
  }

  final SubscriptionBody body;
  final List<String?> unread;
  bool get isList => body.servers.isNotEmpty || unread.isNotEmpty;
  late final bool isPage;
  late final String? words;
}

/// Why an answer that brought no servers brought none. [offline] is asked of
/// the system and never inferred from a failure. [storedExpiry] is what an
/// earlier answer named, for a refusal that names none.
NoServers noServersIn({
  required FetchStatus status,
  required bool offline,
  required Map<String, String> headers,
  required SubscriptionMetadata metadata,
  required DateTime now,
  SubscriptionDocument? document,
  DateTime? storedExpiry,
  String? refusalText,
}) {
  final code = switch (status) {
    StatusCode(:final value) => value,
    TransportFailed() => null,
  };
  if (code == 304) return const NoServers(NoServersReason.empty);
  final failure =
      code != null && (code < 300 || code == 402)
          ? null
          : fetchFailureOf(status);
  final body = document?.body;
  final unread = document?.unread ?? const <String?>[];
  final refused =
      code != null &&
      code >= 400 &&
      code < 500 &&
      code != 402 &&
      code != 408 &&
      code != 429;

  final traffic = metadata.userinfo;
  final reason = switch (code) {
    null => offline ? NoServersReason.offline : NoServersReason.unreachable,
    >= 500 || 408 || 429 => NoServersReason.providerDown,
    _ when saysDeviceLimit(headers) => NoServersReason.deviceLimit,
    _ when !(traffic?.expiresAt?.isAfter(now) ?? true) => NoServersReason.ended,
    _ when traffic?.isSpentAt(now) ?? false => NoServersReason.trafficUsed,
    402 => NoServersReason.paymentRequired,
    _
        when refused &&
            traffic?.expiresAt == null &&
            !(storedExpiry?.isAfter(now) ?? true) =>
      NoServersReason.ended,
    _ when refused => NoServersReason.refused,
    _ when unread.isNotEmpty => NoServersReason.unreadable,
    _ when document?.isPage ?? false => NoServersReason.noSubscription,
    _ => NoServersReason.empty,
  };

  final placeholders = body?.placeholders ?? const <String>[];
  final words =
      metadata.announce ??
      (placeholders.isEmpty
          ? document?.words ?? refusalText
          : placeholders.join('\n'));
  return NoServers(
    reason,
    failure: failure,
    expiresAt: traffic?.expiresAt,
    refillAt: metadata.refillAt,
    providerText:
        words == null
            ? null
            : clippedToLength(words, maximum: Subscriptions.announceLimit),
    unreadCount: unread.length,
    unreadKinds: {...unread.nonNulls}.toList(),
  );
}

/// Whether a panel refused this device for the number of devices the
/// subscription is on already.
///
/// Remnawave and 3x-ui send `x-hwid-max-devices-reached` with such a refusal
/// and with nothing else. `x-hwid-limit`, the older spelling, is weaker:
/// Remnawave sends it as well when the request named no device, beside
/// `x-hwid-not-supported`, so there it says nothing about the limit.
bool saysDeviceLimit(Map<String, String> headers) {
  bool says(String name) => headers[name]?.trim().toLowerCase() == 'true';
  return says('x-hwid-max-devices-reached') ||
      (says('x-hwid-limit') && !says('x-hwid-not-supported'));
}

/// The kind of each server in [body] that did not read, null where the entry
/// does not name it. A line of no scheme, or an `http(s)` address, is a page's
/// and not a server.
List<String?> unreadServerKinds(SubscriptionBody body, {String? source}) {
  // A URL inside prose or an HTML attribute also has a :// in it.
  late final hasLink = source == null || holdsLinkLine(source);
  return [
    for (final failure in body.failures)
      ...switch (failure) {
        UnsupportedScheme(:final scheme) => switch (scheme.toLowerCase()) {
          '' || 'http' || 'https' => const <String?>[],
          final kind => [kind],
        },
        MalformedLink(hasEntryName: false) when !hasLink => const <String?>[],
        UnsupportedServer(:final entry) ||
        MalformedLink(:final entry) ||
        MissingEndpoint(:final entry) => [_schemeOf(entry)],
      },
  ];
}

/// The scheme of an entry [redactEntry] cut down to it; a Clash proxy's entry
/// is its name and names no kind.
String? _schemeOf(String entry) =>
    entry.endsWith(_redactedTail)
        ? entry.substring(0, entry.length - _redactedTail.length).toLowerCase()
        : null;

const _redactedTail = '://…';

/// What a provider wrote in the body of a refusal, as one plain line of at most
/// [Subscriptions.announceLimit] characters, or null
/// when it wrote nothing of its own: a page of markup is the web server's, and
/// of a JSON answer only the message is text.
String? refusalWords(String body) {
  final text = body.trim();
  if (text.startsWith('#')) return null;
  if (!text.startsWith('{') && !text.startsWith('[')) {
    return _plain(text);
  }
  try {
    final answer = jsonDecode(text);
    if (answer is! Map<String, Object?>) return null;
    for (final key in const ['message', 'detail', 'error']) {
      if (answer[key] case final String message) return _plain(message);
    }
    return null;
  } on FormatException {
    return null;
  }
}

String? _plain(String text) {
  final words = refusalPlainText(text, maximum: Subscriptions.announceLimit);
  return words.isEmpty ? null : words;
}
