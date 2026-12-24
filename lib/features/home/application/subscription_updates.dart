// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'home_notifier.dart';
import 'kill_switch_step.dart';
import 'let_through_offer.dart';

part 'subscription_updates.g.dart';

/// The last update of a subscription, where it went past the kill switch with
/// [leave] and brought nothing.
@immutable
class LetThroughUpdate {
  const LetThroughUpdate(this.leave, this.end);

  final FetchLeave leave;

  /// Null where the subscription's own reason says why.
  final LetThroughEnd? end;
}

/// The updates of stored subscriptions that a person asks for, and what those
/// let past the kill switch came to, by subscription. It is told until the next
/// try of that subscription, the app's own included.
@Riverpod(keepAlive: true)
class SubscriptionUpdates extends _$SubscriptionUpdates {
  final _running = <int, FetchLeave>{};

  @override
  Map<int, LetThroughUpdate> build() {
    ref.listen(fetchingSubscriptionsProvider, (before, fetching) {
      _forget(
        fetching.difference(before ?? const {}).difference({..._running.keys}),
      );
    });
    ref.listen(subscriptionsProvider, (_, rows) {
      final stored = rows.value;
      if (stored == null) return;
      for (final MapEntry(key: providerId, value: leave) in _running.entries) {
        if (!stored.containsKey(providerId)) leave.cancel();
      }
      _forget({
        for (final providerId in state.keys)
          if (!stored.containsKey(providerId)) providerId,
      });
    });
    return const {};
  }

  void _forget(Set<int> providerIds) {
    if (!providerIds.any(state.containsKey)) return;
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (!providerIds.contains(key)) key: value,
    };
  }

  /// An ordinary update, which the kill switch refuses while it holds.
  Future<Result<RefreshRefusals, RepositoryFailure>> update(int providerId) {
    if (!_running.containsKey(providerId)) _forget({providerId});
    return ref
        .read(homeControllerProvider.notifier)
        .refreshSubscription(providerId);
  }

  /// One update past the kill switch, with the person's [leave]. A second press
  /// while one runs does nothing.
  Future<Result<RefreshRefusals, RepositoryFailure>> letThrough(
    int providerId,
    FetchLeave leave,
  ) async {
    if (_running.containsKey(providerId)) {
      return const Ok(RefreshRefusals.empty);
    }
    _running[providerId] = leave;
    try {
      final result = await ref
          .read(homeControllerProvider.notifier)
          .refreshSubscription(providerId, letThrough: leave);
      if (!ref.mounted) return result;
      switch (result) {
        case Ok(:final value) when value.fetchFailed && !leave.isCancelled:
          state = {
            ...state,
            providerId: LetThroughUpdate(leave, value.letThroughEnd),
          };
        case Ok() || Err():
          _forget({providerId});
      }
      return result;
    } finally {
      _running.remove(providerId);
    }
  }
}

HeldDownload _heldUpdateOf(
  SubscriptionWithProvider subscription, {
  required LetThroughUpdate? letThrough,
  required bool holds,
  required bool unanswered,
}) => HeldDownload(
  ownOrigin: letThroughOriginOf(
    Uri(
      scheme: subscription.subscriptionScheme,
      host: subscription.subscriptionHost,
      port: subscription.subscriptionPort,
    ).toString(),
  ),
  refused: holds && letThrough == null,
  unanswered: unanswered,
  leave: letThrough?.leave,
  end: letThrough?.end,
);

/// What the kill switch leaves an update of a subscription to do: where it
/// stands, and the leave a press gives.
typedef UpdatePastKillSwitch = ({KillSwitchStep step, FetchLeave? leave});

UpdatePastKillSwitch? _pastKillSwitch(
  HeldDownload update,
  KillSwitchStep? step,
) =>
    step == null || step is HoldEnded
        ? null
        : (step: step, leave: update.nextLeave);

/// Null where the kill switch has nothing to do with [subscription], which has
/// brought no servers.
UpdatePastKillSwitch? watchUpdatePastKillSwitch(
  WidgetRef ref,
  SubscriptionWithProvider subscription,
) {
  final update = _heldUpdateOf(
    subscription,
    letThrough: ref.watch(
      subscriptionUpdatesProvider.select(
        (updates) => updates[subscription.providerId],
      ),
    ),
    holds: ref.watch(windowsKillSwitchHoldsProvider),
    unanswered: subscription.noServers?.reason == NoServersReason.unreachable,
  );
  return _pastKillSwitch(update, watchKillSwitchStep(ref, update));
}

/// The subscriptions read anew, since a move can be committed before the stream
/// has delivered the new host; null where the store does not answer. It listens
/// while it reads: a stream no screen on view watches is paused.
Future<Map<int, SubscriptionWithProvider>?> _storedSubscriptions(
  ProviderContainer container,
) async {
  final failed = Completer<Map<int, SubscriptionWithProvider>?>();
  container.invalidate(subscriptionsProvider);
  final hold = container.listen(subscriptionsProvider, (_, rows) {
    // The provider's own retries outlast the person's wait.
    if (rows.retrying && !failed.isCompleted) failed.complete();
  });
  try {
    return await Future.any([
      container.read(subscriptionsProvider.future),
      failed.future,
    ]);
  } on StoreFailure {
    return null;
  } finally {
    hold.close();
  }
}

/// The same once, after an update of [providerId] that ended just now;
/// [unanswered] where it went as any other and the address did not answer.
Future<UpdatePastKillSwitch?> readUpdatePastKillSwitch(
  ProviderContainer container,
  int providerId, {
  bool unanswered = false,
}) async {
  if (defaultTargetPlatform != TargetPlatform.windows) return null;
  final rows = await _storedSubscriptions(container);
  final holds = container.read(windowsKillSwitchHoldsProvider);
  if (rows == null) {
    return holds ? (step: const DownloadHeld(), leave: null) : null;
  }
  final subscription = rows[providerId];
  if (subscription == null) return null;
  if (holds || unanswered) {
    await container.read(fetchPassSupportedProvider.future);
  }
  final update = _heldUpdateOf(
    subscription,
    letThrough: container.read(subscriptionUpdatesProvider)[providerId],
    holds: holds,
    unanswered: unanswered,
  );
  return _pastKillSwitch(
    update,
    update.step(
      offered: container.read(
        letThroughOfferedProvider(afterFailedFetch: !update.refused),
      ),
      holds: holds,
    ),
  );
}
