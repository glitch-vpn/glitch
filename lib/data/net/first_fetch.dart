// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../repositories/repository_failure.dart';
import 'response_policy.dart';
import 'subscription_refresher.dart';

typedef RefreshAttempt =
    Future<Result<RefreshOutcome, RepositoryFailure>> Function();

/// A new subscription's first fetch: [attempt] again while the failure is one
/// [firstFetchRetryDelay] calls worth waiting out, at most [firstFetchRetries]
/// times, so a few seconds of a provider's trouble stay under the loader.
/// [cancelled] ends the wait early when the caller left.
Future<Result<RefreshOutcome, RepositoryFailure>> fetchFirstTime(
  RefreshAttempt attempt, {
  required Future<void> Function(Duration delay) wait,
  bool Function() cancelled = _never,
}) async {
  var result = await attempt();
  for (var retry = 0; retry < firstFetchRetries; retry++) {
    if (result case Err()) return result;
    final outcome = (result as Ok<RefreshOutcome, RepositoryFailure>).value;
    final failure = outcome.failure;
    if (failure == null) return result;

    final delay = firstFetchRetryDelay(failure, retryAfter: outcome.retryAfter);
    if (delay == null) return result;

    await wait(delay);
    if (cancelled()) return result;
    result = await attempt();
  }
  return result;
}

bool _never() => false;
