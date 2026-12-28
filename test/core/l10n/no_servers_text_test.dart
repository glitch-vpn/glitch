// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/no_servers_text.dart';
import 'package:glitch/data/db/tables.dart' show UpdateRouteChoice;
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';

void main() {
  final now = DateTime(2026, 8, 1);
  final t = AppLocale.en.buildSync();

  NoServersWords wordsOf(
    NoServersReason reason, {
    FetchFailure? failure,
    DateTime? expiresAt,
    DateTime? refillAt,
    NoServersReason? reasonOnceRefilled,
  }) => noServersWords(
    t,
    NoServers(
      reason,
      reasonOnceRefilled: reasonOnceRefilled,
      failure: failure,
      expiresAt: expiresAt,
      refillAt: refillAt,
    ),
    subscription: subscriptionWithProvider(subscriptionHost: 'spellbox.io'),
    now: now,
  );

  test('a payment request becomes expiry only when its date comes', () {
    const reason = NoServersReason.paymentRequired;
    final later = now.add(const Duration(hours: 1));
    expect(wordsOf(reason).title, 'Payment required');
    expect(wordsOf(reason, expiresAt: later).title, 'Payment required');
    expect(wordsOf(reason, expiresAt: now).title, 'Subscription expired');
  });

  test('an address that does not answer names its host and what is known', () {
    NoServersWords unreachable(FetchFailureKind kind) =>
        wordsOf(NoServersReason.unreachable, failure: FetchFailure(kind));

    expect(unreachable(FetchFailureKind.timeout), (
      title: 'Address unreachable',
      detail: 'spellbox.io, timed out',
    ));
    expect(
      unreachable(FetchFailureKind.tls).detail,
      'spellbox.io · TLS handshake failed',
    );
    expect(unreachable(FetchFailureKind.other).detail, 'spellbox.io');
  });

  test('an address that does not answer names the route the person chose, and '
      'a provider that did does not', () {
    String? detail(NoServersReason reason, FetchFailure failure) =>
        wordsOf(reason, failure: failure).detail;

    expect(
      detail(
        NoServersReason.unreachable,
        const FetchFailure(
          FetchFailureKind.timeout,
          chosenRoute: UpdateRouteChoice.proxy,
        ),
      ),
      'spellbox.io, timed out · Through my proxy',
    );
    expect(
      detail(
        NoServersReason.providerDown,
        const FetchFailure(
          FetchFailureKind.serverUnavailable,
          status: 503,
          chosenRoute: UpdateRouteChoice.proxy,
        ),
      ),
      isNull,
    );
  });

  test('a provider that failed is named with its status', () {
    String title(FetchFailureKind kind, int status) =>
        wordsOf(
          NoServersReason.providerDown,
          failure: FetchFailure(kind, status: status),
        ).title;

    expect(
      title(FetchFailureKind.serverUnavailable, 503),
      'Server unavailable (503)',
    );
    expect(title(FetchFailureKind.rejected, 408), 'Server unavailable (408)');
    expect(
      title(FetchFailureKind.tooManyRequests, 429),
      'Too many requests (429)',
    );
  });

  test('spent traffic names its reset, and an ended plan goes before it', () {
    final reset = DateTime(2026, 8, 12);
    expect(wordsOf(NoServersReason.trafficUsed, refillAt: reset), (
      title: 'Traffic used up',
      detail: 'Resets 12.08',
    ));
    expect(
      wordsOf(
        NoServersReason.trafficUsed,
        refillAt: reset,
        expiresAt: DateTime(2026, 7, 1),
      ),
      (title: 'Subscription expired', detail: null),
    );
    expect(wordsOf(NoServersReason.ended).title, 'Subscription expired');
  });

  test('a refusal does not call the traffic spent once its reset has come', () {
    expect(
      wordsOf(
        NoServersReason.trafficUsed,
        reasonOnceRefilled: NoServersReason.refused,
        refillAt: now,
        failure: const FetchFailure(FetchFailureKind.rejected, status: 410),
      ),
      (title: 'Rejected by the provider (410)', detail: null),
    );
  });
}
