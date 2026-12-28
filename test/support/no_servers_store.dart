// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/data_providers.dart';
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
  Map<int, SubscriptionWithProvider> _current = const {};

  set row(SubscriptionWithProvider row) => rows = {row.providerId: row};

  set rows(Map<int, SubscriptionWithProvider> rows) {
    _current = rows;
    _rows.add(rows);
  }

  set fetching(Set<int> providers) => _fetching.providers = providers;

  List<Override> get overrides => [
    subscriptionsProvider.overrideWith((ref) async* {
      yield _current;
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
