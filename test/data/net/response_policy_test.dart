// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/response_policy.dart';

FetchOutcome _outcome(
  int status, {
  ResponseBody body = ResponseBody.servers,
  Duration? retryAfter,
}) =>
    outcomeFor(status: StatusCode(status), body: body, retryAfter: retryAfter);

FetchOutcome _failed(TransportFailure failure) =>
    outcomeFor(status: TransportFailed(failure), body: ResponseBody.empty);

void main() {
  group('a successful response', () {
    test('replaces the server list', () {
      expect(_outcome(200), isA<ApplyBody>());
    });

    test('reads a body the client can only partly parse the same way', () {
      expect(_outcome(200, body: ResponseBody.servers), isA<ApplyBody>());
    });

    test('raises no payment notice', () {
      final outcome = _outcome(200) as ApplyBody;

      expect(outcome.paymentRequired, isFalse);
    });

    test('clears the notice a payment-required response raised', () {
      final paid = _outcome(402) as ApplyBody;
      final settled = _outcome(200) as ApplyBody;

      expect(paid.paymentRequired, isTrue);
      expect(settled.paymentRequired, isFalse);
    });
  });

  group('an unchanged subscription', () {
    test('keeps the current list', () {
      expect(_outcome(304, body: ResponseBody.empty), isA<NotModified>());
    });
  });

  group('a response serving no servers', () {
    test('a body of unreadable links clears the list', () {
      expect(_outcome(200, body: ResponseBody.empty), isA<ClearServers>());
    });

    test('an empty body with no provider headers keeps the list', () {
      final outcome = _outcome(200, body: ResponseBody.unsignedEmpty);

      expect(outcome, isA<Transient>());
      expect(shouldTryFallback(outcome: outcome, triedFallback: false), isTrue);
    });

    test('unreadable lines with no provider headers keep the list', () {
      final outcome = _outcome(200, body: ResponseBody.unsignedUnreadable);

      expect(outcome, isA<Transient>());
      expect(shouldTryFallback(outcome: outcome, triedFallback: false), isTrue);
    });

    test('an empty 402 is still the provider speaking', () {
      final outcome = _outcome(402, body: ResponseBody.unsignedEmpty);

      expect(outcome, isA<ClearServers>());
      expect((outcome as ClearServers).paymentRequired, isTrue);
    });

    test('an unreadable 402 keeps the list and raises the notice', () {
      final outcome = _outcome(402, body: ResponseBody.unsignedUnreadable);

      expect(outcome, isA<ApplyBody>());
      expect((outcome as ApplyBody).paymentRequired, isTrue);
    });

    test('metadata lines without links clear it too', () {
      expect(
        _outcome(200, body: ResponseBody.metadataOnly),
        isA<ClearServers>(),
      );
    });

    test('204 with a subscription header clears it', () {
      expect(_outcome(204, body: ResponseBody.empty), isA<ClearServers>());
      expect(_outcome(204, body: ResponseBody.servers), isA<ClearServers>());
    });

    test('204 with none keeps it', () {
      expect(_outcome(204, body: ResponseBody.unsignedEmpty), isA<Transient>());
    });

    test('none of the three ends the subscription', () {
      for (final body in const [
        ResponseBody.empty,
        ResponseBody.metadataOnly,
      ]) {
        expect(
          (_outcome(200, body: body) as ClearServers).paymentRequired,
          isFalse,
        );
      }
    });

    test('a body whose links are all unsupported keeps the previous list', () {
      final outcome = _outcome(200, body: ResponseBody.unsupportedOnly);

      expect(outcome, isA<ApplyBody>());
      expect(outcome, isNot(isA<ClearServers>()));
    });
  });

  group('payment required', () {
    test('reads the usual list and raises the notice', () {
      final outcome = _outcome(402, body: ResponseBody.servers);

      expect(outcome, isA<ApplyBody>());
      expect((outcome as ApplyBody).paymentRequired, isTrue);
    });

    test('an empty body clears the servers and raises the notice', () {
      final outcome = _outcome(402, body: ResponseBody.empty);

      expect(outcome, isA<ClearServers>());
      expect((outcome as ClearServers).paymentRequired, isTrue);
    });

    test('is not a failure', () {
      expect(_outcome(402), isNot(isA<Transient>()));
      expect(_outcome(402), isNot(isA<Rejected>()));
    });
  });

  group('a rejected subscription', () {
    test('401 is retried and never stops', () {
      final outcome = _outcome(401) as Rejected;

      expect(outcome.stopsImmediately, isFalse);
    });

    test('403 is retried and never stops', () {
      final outcome = _outcome(403) as Rejected;

      expect(outcome.stopsImmediately, isFalse);
    });

    test('404 is retried and never stops', () {
      final outcome = _outcome(404) as Rejected;

      expect(outcome.stopsImmediately, isFalse);
    });

    test('410 stops at once', () {
      final outcome = _outcome(410) as Rejected;

      expect(outcome.stopsImmediately, isTrue);
    });

    test('the body it came with changes nothing', () {
      for (final body in ResponseBody.values) {
        expect(_outcome(403, body: body), isA<Rejected>());
      }
    });
  });

  group('a transient failure', () {
    test('408 is retried', () {
      expect(_outcome(408), isA<Transient>());
    });

    test('429 carries its Retry-After', () {
      final outcome =
          _outcome(429, retryAfter: const Duration(seconds: 120)) as Transient;

      expect(outcome.retryAfter, const Duration(seconds: 120));
    });

    test('every server error is retried', () {
      for (final status in const [500, 502, 503, 504, 599]) {
        expect(_outcome(status), isA<Transient>(), reason: '$status');
      }
    });

    test('an unrecognised code does not end the subscription', () {
      for (final status in const [201, 206, 300, 400, 418, 599, 999]) {
        expect(_outcome(status), isA<Transient>(), reason: '$status');
      }
    });

    test('a request that never reached a status is one too', () {
      for (final failure in TransportFailure.values) {
        expect(_failed(failure), isA<Transient>(), reason: failure.name);
      }
    });

    test('a request that never reached a status carries no hint', () {
      expect(
        (_failed(TransportFailure.timeout) as Transient).retryAfter,
        isNull,
      );
    });
  });

  group('a Retry-After hint', () {
    test('is capped at a day', () {
      final outcome =
          _outcome(429, retryAfter: const Duration(days: 30)) as Transient;

      expect(outcome.retryAfter, const Duration(days: 1));
    });

    test('is kept when it is under a day', () {
      final outcome =
          _outcome(503, retryAfter: const Duration(hours: 6)) as Transient;

      expect(outcome.retryAfter, const Duration(hours: 6));
    });

    test('an elapsed or absent one is no hint at all', () {
      expect((_outcome(429) as Transient).retryAfter, isNull);
      expect(
        (_outcome(429, retryAfter: Duration.zero) as Transient).retryAfter,
        isNull,
      );
      expect(
        (_outcome(429, retryAfter: const Duration(seconds: -30)) as Transient)
            .retryAfter,
        isNull,
      );
    });
  });

  group('the fallback address', () {
    bool tried(FetchOutcome outcome, {bool triedFallback = false}) =>
        shouldTryFallback(outcome: outcome, triedFallback: triedFallback);

    test('is tried on every failed fetch', () {
      expect(tried(_failed(TransportFailure.unreachable)), isTrue);
      expect(tried(_outcome(503)), isTrue);
      for (final status in const [401, 403, 404, 410]) {
        expect(tried(_outcome(status)), isTrue, reason: '$status');
      }
    });

    test('is not tried on an answer', () {
      expect(tried(_outcome(200)), isFalse);
      expect(tried(_outcome(200, body: ResponseBody.empty)), isFalse);
      expect(tried(_outcome(304)), isFalse);
      expect(tried(_outcome(402)), isFalse);
      expect(tried(_outcome(402, body: ResponseBody.empty)), isFalse);
    });

    test('is not tried a second time on the fallback of a fallback', () {
      expect(tried(_outcome(503), triedFallback: true), isFalse);
      expect(tried(_outcome(404), triedFallback: true), isFalse);
    });
  });
}
