// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/first_fetch.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/repositories/repository_failure.dart';

import '../../support/results.dart';

typedef _Answer = Result<RefreshOutcome, RepositoryFailure>;

FetchFailure _status(int code) => fetchFailureOf(StatusCode(code));

Duration? _delay(FetchFailure failure, [Duration? retryAfter]) =>
    firstFetchRetryDelay(failure, retryAfter: retryAfter);

_Answer _failed(FetchFailure failure, {Duration? retryAfter}) =>
    Ok(RefreshOutcome(providerId: 1, failure: failure, retryAfter: retryAfter));

const _Answer _landed = Ok(RefreshOutcome(providerId: 1));

FetchFailure? _failureOf(_Answer answer) => valueOf(answer).failure;

void main() {
  group('the kind of a failed fetch', () {
    test('names a server error, a 429 and the other statuses', () {
      expect(_status(503).kind, FetchFailureKind.serverUnavailable);
      expect(_status(503).status, 503);
      expect(_status(500).kind, FetchFailureKind.serverUnavailable);
      expect(_status(429).kind, FetchFailureKind.tooManyRequests);
      expect(_status(404).kind, FetchFailureKind.notFound);
      expect(_status(403).kind, FetchFailureKind.rejected);
      expect(_status(410).kind, FetchFailureKind.rejected);
      expect(_status(302).kind, FetchFailureKind.other);
    });

    test('names a transport failure without a status', () {
      expect(
        fetchFailureOf(const TransportFailed(TransportFailure.timeout)).kind,
        FetchFailureKind.timeout,
      );
      expect(
        fetchFailureOf(const TransportFailed(TransportFailure.tls)).kind,
        FetchFailureKind.tls,
      );
      expect(
        fetchFailureOf(const TransportFailed(TransportFailure.dns)).kind,
        FetchFailureKind.other,
      );
      expect(
        fetchFailureOf(
          const TransportFailed(TransportFailure.unreachable),
        ).status,
        isNull,
      );
    });
  });

  group('whether the loader waits and tries again', () {
    test('a 5xx waits the default wait', () {
      expect(_delay(_status(503)), firstFetchDefaultWait);
      expect(_delay(_status(500)), firstFetchDefaultWait);
    });

    test('a 429 with a few seconds of Retry-After waits that long', () {
      expect(
        _delay(_status(429), const Duration(seconds: 3)),
        const Duration(seconds: 3),
      );
      expect(
        _delay(_status(429), firstFetchLongestWait),
        firstFetchLongestWait,
      );
    });

    test('a 429 without a Retry-After waits the default wait', () {
      expect(_delay(_status(429)), firstFetchDefaultWait);
    });

    test('a 429 asking for minutes is not waited out', () {
      expect(_delay(_status(429), const Duration(minutes: 2)), isNull);
      expect(
        _delay(
          _status(503),
          firstFetchLongestWait + const Duration(seconds: 1),
        ),
        isNull,
      );
    });

    test('a connection that broke waits the default wait, and a timeout only '
        'once', () {
      for (final failure in TransportFailure.values) {
        expect(
          _delay(fetchFailureOf(TransportFailed(failure))),
          firstFetchDefaultWait,
          reason: failure.name,
        );
      }
      expect(
        firstFetchRetryDelay(
          fetchFailureOf(const TransportFailed(TransportFailure.timeout)),
          retries: 1,
        ),
        isNull,
      );
    });

    test('an answer too large is not retried', () {
      expect(_delay(fetchFailureOf(const AnswerTooLarge())), isNull);
    });

    test('a 404 and any other 4xx are not retried', () {
      expect(_delay(_status(404)), isNull);
      expect(_delay(_status(403)), isNull);
      expect(_delay(_status(400)), isNull);
    });
  });

  group('the first fetch under the loader', () {
    final waits = <Duration>[];

    setUp(waits.clear);

    Future<_Answer> run(
      List<_Answer> answers, {
      bool Function()? cancelled,
      void Function()? onAttempt,
    }) {
      var attempts = 0;
      return fetchFirstTime(
        () async {
          onAttempt?.call();
          final at = attempts < answers.length ? attempts : answers.length - 1;
          attempts++;
          return answers[at];
        },
        wait: (delay) async => waits.add(delay),
        cancelled: cancelled ?? () => false,
      );
    }

    test('lands at once without waiting', () async {
      await run([_landed]);

      expect(waits, isEmpty);
    });

    test('tries again after a 503 and lands', () async {
      final result = await run([_failed(_status(503)), _landed]);

      expect(waits, [firstFetchDefaultWait]);
      expect(_failureOf(result), isNull);
    });

    test('stops after the retries and hands the failure back', () async {
      var attempts = 0;
      final result = await run([
        _failed(_status(503)),
      ], onAttempt: () => attempts++);

      expect(attempts, 1 + firstFetchRetries);
      expect(waits, hasLength(firstFetchRetries));
      expect(_failureOf(result)?.status, 503);
    });

    test('does not wait for a 429 asking for minutes', () async {
      await run([
        _failed(_status(429), retryAfter: const Duration(minutes: 5)),
      ]);

      expect(waits, isEmpty);
    });

    test('does not try again once the caller has left', () async {
      var attempts = 0;
      await run(
        [_failed(_status(503))],
        cancelled: () => true,
        onAttempt: () => attempts++,
      );

      expect(attempts, 1);
    });
  });
}
