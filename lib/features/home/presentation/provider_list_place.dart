// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'held_page_head.dart';
import 'held_server_order.dart';

part 'provider_list_place.g.dart';

/// Where the person is in the servers a Home lists: the search in the open
/// provider, the server first in sight and the update that failed.
///
/// A tablet's two ways up are two pages, so what must outlive a turn is here
/// and not in their state. `HomeShell` holds it while Home is open, and Home
/// opened again starts anew.
class ProviderListPlace {
  final orderHistory = ServerOrderHistory();

  /// The tile the rest belongs to.
  Object? openId;

  /// The text of the search inside the open provider.
  String search = '';

  /// A refresh can finish after a turn, on a page that no longer draws the warning.
  final failedUpdateId = ValueNotifier<Object?>(null);

  ({Object provider, String query, ListedRows rows, double run})? _shown;

  /// Notes that [rows], listed for [query] in [provider], have run [run] past
  /// their start under what stays over them.
  void show(
    ListedRows? rows, {
    required Object provider,
    required String query,
    required double run,
  }) =>
      _shown =
          rows == null
              ? null
              : (provider: provider, query: query, rows: rows, run: run);

  /// The rows last shown for [query] in [provider], and how far they had run;
  /// null where they stood at their start.
  ({ListedRows rows, double run})? shownOf(Object provider, String query) =>
      switch (_shown) {
        final shown?
            when shown.provider == provider &&
                shown.query == query &&
                shown.run > 0 =>
          (rows: shown.rows, run: shown.run),
        _ => null,
      };

  /// The next list starts at its first server.
  void startOver() => _shown = null;
}

@riverpod
ProviderListPlace providerListPlace(Ref ref) => ProviderListPlace();
