// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/sources/subscription_body.dart';
import 'package:glitch/data/sources/subscription_metadata.dart';

void main() {
  final now = DateTime.utc(2026, 12, 24, 12);

  NoServers why(
    int? status, {
    TransportFailure transport = TransportFailure.timeout,
    bool offline = false,
    Map<String, String> headers = const {},
    String? body,
    DateTime? storedExpiry,
  }) {
    final read = body == null ? null : parseSubscriptionBody(body);
    return noServersIn(
      status: status == null ? TransportFailed(transport) : StatusCode(status),
      offline: offline,
      headers: headers,
      metadata: mergeMetadata(
        parseMetadataHeaders(headers),
        read?.metadata ?? SubscriptionMetadata.empty,
      ),
      now: now,
      document:
          read == null
              ? null
              : SubscriptionDocument(
                body!,
                read,
                signed: headers.isNotEmpty,
                paymentRequired: false,
                asked: const [],
              ),
      storedExpiry: storedExpiry,
    );
  }

  String userinfo({int down = 0, int total = 0, DateTime? expiresAt}) =>
      'upload=0; download=$down; total=$total'
      '${expiresAt == null ? '' : '; expire=${expiresAt.millisecondsSinceEpoch ~/ 1000}'}';

  group('why there are no servers', () {
    test('no network is told from an address that does not answer', () {
      expect(why(null, offline: true).reason, NoServersReason.offline);
      for (final failure in TransportFailure.values) {
        final noServers = why(null, transport: failure);
        expect(noServers.reason, NoServersReason.unreachable);
        expect(noServers.failure, isNotNull);
      }
    });

    test("a server's trouble is told from a refusal", () {
      for (final status in [500, 503, 408, 429]) {
        expect(why(status).reason, NoServersReason.providerDown);
      }
      for (final status in [400, 401, 403, 404, 410]) {
        expect(why(status).reason, NoServersReason.refused);
      }
      expect(why(404).failure!.status, 404);
    });

    test('Remnawave at its device limit: an empty 200 and its headers', () {
      final noServers = why(
        200,
        headers: const {
          'x-hwid-active': 'true',
          'x-hwid-max-devices-reached': 'true',
          'x-hwid-limit': 'true',
          'announce': 'Remove a device in the bot',
        },
        body: '',
      );

      expect(noServers.reason, NoServersReason.deviceLimit);
      expect(noServers.failure, isNull);
      expect(noServers.providerText, 'Remove a device in the bot');
    });

    test('3x-ui at its device limit: a 404 and the header', () {
      expect(
        why(404, headers: const {'x-hwid-max-devices-reached': 'true'}).reason,
        NoServersReason.deviceLimit,
      );
    });

    test('an outage goes before the header of a device limit', () {
      for (final status in [408, 429, 503]) {
        expect(
          why(
            status,
            headers: const {'x-hwid-max-devices-reached': 'true'},
          ).reason,
          NoServersReason.providerDown,
        );
      }
    });

    test('a request that named no device is not over the limit', () {
      expect(
        why(
          200,
          headers: const {
            'x-hwid-not-supported': 'true',
            'x-hwid-limit': 'true',
          },
          body: '',
        ).reason,
        NoServersReason.empty,
      );
    });

    test('an exhausted allowance differs from payment or expiry', () {
      final past = now.subtract(const Duration(days: 1));
      expect(why(402, body: '').reason, NoServersReason.paymentRequired);
      expect(
        why(
          200,
          headers: {'subscription-userinfo': userinfo(expiresAt: past)},
          body: '',
        ).reason,
        NoServersReason.ended,
      );
      expect(
        why(
          200,
          headers: {'subscription-userinfo': userinfo(down: 10, total: 10)},
          body: '',
        ).reason,
        NoServersReason.trafficUsed,
      );
      expect(why(403, storedExpiry: past).reason, NoServersReason.ended);
      expect(why(503, storedExpiry: past).reason, NoServersReason.providerDown);
    });

    test('servers the app does not read are counted, their kinds once', () {
      final noServers = why(
        200,
        body: 'ssr://a\nssr://b\nsnell://c\nhttps://example.com\nhello',
      );

      expect(noServers.reason, NoServersReason.unreadable);
      expect(noServers.unreadCount, 3);
      expect(noServers.unreadKinds, ['ssr', 'snell']);
    });

    test('a server with no name of its own has none to show', () {
      for (final body in [
        'proxies: [{type: ss, server: a.example.com}]',
        'proxies: none',
        '[{"outbounds": [{"protocol": "vless"}]}]',
      ]) {
        final failures = parseSubscriptionBody(body).failures;
        expect(failures, isNotEmpty, reason: body);
        expect(
          failures.where((failure) => failure.hasEntryName),
          isEmpty,
          reason: body,
        );
      }
    });

    test('a whole engine configuration is one it does not read', () {
      final noServers = why(200, body: '{\n"log": {},\n"outbounds": []\n}');

      expect(noServers.reason, NoServersReason.unreadable);
      expect(noServers.unreadKinds, ['json']);
    });

    test("a page is no subscription and supplies no provider words", () {
      final noServers = why(200, body: '<html>\n<body>Welcome</body>\n</html>');

      expect(noServers.reason, NoServersReason.noSubscription);
      expect(noServers.unreadCount, 0);
      expect(noServers.providerText, isNull);
    });

    test("links to nowhere are the panel's words and no servers", () {
      final noServers = why(
        200,
        body:
            'vless://00000000-0000-0000-0000-000000000000@0.0.0.0:1'
            '?type=tcp&security=none#Limit%20of%20devices\n'
            'socks://192.0.2.1:1#Contact%20support',
      );

      expect(noServers.reason, NoServersReason.empty);
      expect(noServers.providerText, 'Limit of devices\nContact support');
    });
  });

  group('a link to nowhere', () {
    const zeros = '00000000-0000-0000-0000-000000000000';

    test('is one the panels write, and no other', () {
      for (final (link, isPlaceholder) in [
        ('vless://$zeros@0.0.0.0:1?security=none#Words', true),
        ('socks://192.0.2.1:1#Words', true),
        ('vless://$zeros@0.0.0.0:443?security=none#Words', false),
        // Remnawave writes the same into Xray JSON, where no text tells it.
        ('vless://uuid@0.0.0.0:1?security=none#Words', true),
        ('vless://$zeros@[::]:1?security=none#Words', false),
        ('trojan://secret@0.0.0.0:1#Words', false),
        ('socks://192.0.2.1:1080#Words', false),
        ('socks://0.0.0.0:1#Words', false),
        ('http://user:pass@0.0.0.0:1#Words', false),
      ]) {
        final body = parseSubscriptionBody(link);
        expect(body.placeholders, isPlaceholder ? ['Words'] : isEmpty);
        expect(body.servers, hasLength(isPlaceholder ? 0 : 1), reason: link);
      }
    });

    test('is known once the lines nobody signed are out of the list', () {
      final body = withoutSignedOnlyServers(
        parseSubscriptionBody(
          'http://user:pass@proxy.example.com:8080#A\n'
          'vless://$zeros@0.0.0.0:1?security=none#Words',
        ),
      );

      expect(body.servers, isEmpty);
      expect(body.placeholders, ['Words']);
    });
  });

  group('what the body of a refusal says', () {
    String? wordsOf(String body) => refusalWords(body, asked: const []);

    test('plain text, or the message of a JSON answer', () {
      expect(wordsOf('No such user\n'), 'No such user');
      expect(
        wordsOf('{"detail":"Device limit reached"}'),
        'Device limit reached',
      );
    });

    test('up to three hundred characters', () {
      expect(wordsOf('a' * 300), 'a' * 300);
      expect(wordsOf('a' * 301), hasLength(300));
    });

    test("nothing when it is the web server's page or holds no message", () {
      expect(wordsOf('<html><h1>404 Not Found</h1></html>'), isNull);
      expect(wordsOf('{"status":404}'), isNull);
      expect(wordsOf('{"detail":'), isNull);
      expect(wordsOf(' '), isNull);
    });
  });

  test('a Retry-After longer than the wait moves the next try', () {
    expect(
      nextNoServersTry(
        now,
        scheduledTries: 0,
        heldUntil: now.add(const Duration(minutes: 10)),
      ),
      now.add(const Duration(minutes: 10)),
    );
    expect(
      nextNoServersTry(
        now,
        scheduledTries: 9,
        heldUntil: now.add(const Duration(minutes: 10)),
      ),
      now.add(const Duration(hours: 1)),
    );
  });
}
