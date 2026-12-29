// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import '../../core/format/deadline.dart' show hasEnded, hasRefilled;
import '../../core/utils/untrusted_input.dart';
import '../db/tables.dart';
import '../repositories/notice_repository.dart' show refusalPlainText;
import '../sources/parse_failure.dart';
import '../sources/share_link_server.dart' show isBareHttpAddress;
import '../sources/subscription_body.dart';
import '../sources/subscription_metadata.dart';
import 'response_policy.dart';

/// Why the last try of a subscription brought no servers, in the order one wins
/// over another. Each is something the answer, or its absence, stated.
enum NoServersReason {
  /// The device has no network at all.
  offline,

  /// The device has a network and the address did not answer on it: no name, a
  /// refused, broken or timed-out connection, a failed handshake. So is told an
  /// answer the app does not take, too large or one it could not finish reading.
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

  /// The address redirects from `https` to plain `http`.
  insecureRedirect,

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
    this.reasonOnceRefilled,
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

  /// What else the answer stated, for spent traffic whose reset has come.
  final NoServersReason? reasonOnceRefilled;

  /// The technical reason, for whoever writes to support; null when the
  /// provider answered as it should and the answer held no servers.
  final FetchFailure? failure;

  /// What the provider wrote with the answer, as plain text of at most
  /// [Subscriptions.announceLimit] characters.
  final String? providerText;

  /// The end of the plan as this answer named it.
  final DateTime? expiresAt;

  /// When the allowance comes back, a time still ahead as the answer came.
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

  /// Whether the reset that the answer named has come and the plan still runs:
  /// the allowance is no longer what stands in the way.
  bool isRefilledAt(DateTime now) =>
      hasRefilled(refillAt, now) &&
      (expiresAt == null || !hasEnded(expiresAt!, now));

  NoServersReason reasonAt(DateTime now) =>
      reason == NoServersReason.trafficUsed && isRefilledAt(now)
          ? reasonOnceRefilled ?? reason
          : reason;

  /// [reason] where it is one that is kept and told beside the servers from
  /// before.
  RefusalReason? get refusalReason => switch (reason) {
    NoServersReason.deviceLimit => RefusalReason.deviceLimit,
    NoServersReason.trafficUsed => RefusalReason.trafficUsed,
    NoServersReason.ended => RefusalReason.ended,
    NoServersReason.insecureRedirect => RefusalReason.insecureRedirect,
    _ => null,
  };

  NoServers scheduled({
    required int tries,
    required DateTime? nextTryAt,
    bool keepsServers = false,
    bool letThrough = false,
  }) => NoServers(
    reason,
    reasonOnceRefilled: reasonOnceRefilled,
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

/// The body of an answer that may hold servers, told apart: a list, a page, or
/// the provider's [words]. Markup is a page whatever stands on its lines. So is
/// anything else that is no list, unless a provider vouches for it, as it does
/// for one [signed], or a request for payment explains it.
class SubscriptionDocument {
  SubscriptionDocument(
    String text,
    SubscriptionBody read, {
    required bool signed,
    required bool paymentRequired,
    required List<Uri> asked,
  }) : isWebPage = text.trimLeft().startsWith('<') {
    body =
        isWebPage
            ? (
              servers: const [],
              failures: const [],
              metadata: read.metadata,
              signedOnly: const [],
              placeholders: const [],
            )
            : signed
            ? read
            : withoutSignedOnlyServers(read);
    final isMessage =
        !isList && body.placeholders.isEmpty && body.failures.isNotEmpty;
    isPage = isWebPage || isMessage && !signed && !paymentRequired;
    words =
        isMessage &&
                !isPage &&
                body.metadata == SubscriptionMetadata.empty &&
                !_listsServers(read)
            ? _providerWords(text, asked)
            : null;
  }

  late final SubscriptionBody body;
  late final List<String?> unread = unreadServerKinds(body);
  bool get isList => body.servers.isNotEmpty || unread.isNotEmpty;
  late final bool isPage;

  /// Markup, whose headers a web server in front of the panel can have added.
  final bool isWebPage;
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
    TransportFailed() || InsecureRedirect() || AnswerTooLarge() => null,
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
  NoServersReason reasonWhen({required bool isSpent}) => switch (code) {
    null when status is InsecureRedirect => NoServersReason.insecureRedirect,
    null => offline ? NoServersReason.offline : NoServersReason.unreachable,
    >= 500 || 408 || 429 => NoServersReason.providerDown,
    200 when document?.isWebPage ?? false => NoServersReason.noSubscription,
    _ when saysDeviceLimit(headers) => NoServersReason.deviceLimit,
    _ when !(traffic?.expiresAt?.isAfter(now) ?? true) => NoServersReason.ended,
    _ when isSpent => NoServersReason.trafficUsed,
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

  final reason = reasonWhen(isSpent: traffic?.isSpentAt(now) ?? false);
  final placeholders = body?.placeholders ?? const <String>[];
  final words =
      metadata.announce ??
      (placeholders.isEmpty
          ? document?.words ?? refusalText
          : placeholders.join('\n'));
  return NoServers(
    reason,
    reasonOnceRefilled:
        reason == NoServersReason.trafficUsed
            ? reasonWhen(isSpent: false)
            : null,
    failure: failure,
    expiresAt: traffic?.expiresAt,
    refillAt: metadata.nextRefillAfter(now),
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
List<String?> unreadServerKinds(SubscriptionBody body) => [
  for (final failure in body.failures)
    ...switch (failure) {
      UnsupportedScheme(:final scheme) => switch (scheme.toLowerCase()) {
        '' || 'http' || 'https' => const <String?>[],
        final kind => [kind],
      },
      UnsupportedServer(:final entry) ||
      MalformedLink(:final entry) ||
      MissingEndpoint(:final entry) => [_schemeOf(entry)],
    },
];

/// The scheme of an entry [redactEntry] cut down to it; a Clash proxy's entry
/// is its name and names no kind.
String? _schemeOf(String entry) =>
    entry.endsWith(_redactedTail)
        ? entry.substring(0, entry.length - _redactedTail.length).toLowerCase()
        : null;

const _redactedTail = '://…';

/// Whether [read] is a list or a configuration, whose text is keys. A web
/// address with a port reads as a proxy too, and a message may hold one.
bool _listsServers(SubscriptionBody read) =>
    read.placeholders.isNotEmpty ||
    unreadServerKinds(read).isNotEmpty ||
    read.servers.any((server) => !isBareHttpAddress(server.rawLink));

/// What a provider wrote in the body of a refusal, as one plain line of at most
/// [Subscriptions.announceLimit] characters, or null when it wrote nothing of
/// its own: a page of markup is the web server's, of a JSON answer only the
/// message is text, and a path in [asked] is only repeated.
String? refusalWords(String body, {required List<Uri> asked}) {
  final read = parseSubscriptionBody(body);
  final isMetadata =
      read.metadata != SubscriptionMetadata.empty &&
      body.trimLeft().startsWith('#');
  return isMetadata || _listsServers(read) ? null : _providerWords(body, asked);
}

String? _providerWords(String body, List<Uri> asked) {
  final text = body.trim();
  if (!text.startsWith('{') && !text.startsWith('[')) {
    return _plain(text, asked);
  }
  final Object? answer;
  try {
    answer = jsonDecode(text);
  } on FormatException {
    // A message may open with its code: `[403] ...`.
    return text.startsWith('[') ? _plain(text, asked) : null;
  }
  if (answer is! Map<String, Object?>) return null;
  for (final key in const ['message', 'detail', 'error']) {
    if (answer[key] case final String message) return _plain(message, asked);
  }
  return null;
}

String? _plain(String text, List<Uri> asked) {
  // Whole, since a cut could leave a part of the path that nothing recognises.
  final words = refusalPlainText(text, maximum: text.length);
  if (words.isEmpty || _repeatsPath(words, asked)) return null;
  return clippedToLength(words, maximum: Subscriptions.announceLimit);
}

/// Whether a server repeats in [words] the path it was asked for, as in `Cannot
/// GET /sub/token`. In a link the path is the provider's own word.
bool _repeatsPath(String words, List<Uri> asked) {
  final paths = [
    for (final address in asked)
      if (address.path case final path when path.length > 1) path,
  ];
  return words.split(' ').any((word) {
    final start = word.indexOf('/');
    if (start < 0) return false;
    if (start > 0 && word.startsWith(_wordCharacter, start - 1)) return false;
    return paths.any(
      (path) =>
          word.startsWith(path, start) &&
          !word.startsWith(_wordCharacter, start + path.length),
    );
  });
}

final _wordCharacter = RegExp(r'[\w-]');
