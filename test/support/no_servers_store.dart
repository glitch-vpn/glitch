// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';

/// The store's rows and the scheduler's open fetches as step 3.1 reads them, in
/// a test's hands.
class NoServersStore {
  NoServersStore([SubscriptionWithProvider? row]) {
    if (row != null) this.row = row;
  }

  final _rows =
      StreamController<Map<int, SubscriptionWithProvider>>.broadcast();
  final _fetching = _Fetching();
  SubscriptionWithProvider? _row;

  set row(SubscriptionWithProvider row) {
    _row = row;
    _rows.add({row.providerId: row});
  }

  /// Refuses every read from here on.
  bool fails = false;

  set fetching(Set<int> providers) => _fetching.providers = providers;

  List<Override> get overrides => [
    subscriptionsProvider.overrideWith((ref) async* {
      if (fails) throw const StoreUnreadable();
      yield {if (_row case final row?) row.providerId: row};
      yield* _rows.stream;
    }),
    fetchingSubscriptionsProvider.overrideWith(() => _fetching),
  ];
}

class _Fetching extends FetchingSubscriptions {
  @override
  Set<int> build() => const {};

  set providers(Set<int> providers) => state = providers;
}
