// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart' show ServerProtocol;

import 'fixtures.dart' show xrayCarriedLink;

/// Adds made-up VLESS servers to [providerId], in list order with the list's
/// order as their sort order. Ids run on from the store's last, so from 1 in an
/// empty store.
Future<List<SavedServer>> seedServers(
  AppDatabase store,
  int providerId,
  List<(String name, String? country)> servers,
) async {
  final added = <SavedServer>[];
  for (final (index, (name, country)) in servers.indexed) {
    added.add(
      await store
          .into(store.servers)
          .insertReturning(
            ServersCompanion.insert(
              providerId: providerId,
              rawLink: xrayCarriedLink('vless', name),
              protocol: ServerProtocol.vless,
              name: name,
              host: '$name.example.com',
              port: 443,
              addedAt: DateTime.utc(2026),
              countryCode: Value(country),
              sortIndex: Value(index),
            ),
          ),
    );
  }
  return added;
}
