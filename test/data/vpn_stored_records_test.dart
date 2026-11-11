// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../support/provider_container.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('the service knows every stored server and subscription', () async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: Value(providerId),
            url: 'https://sub.provider-example.org/feed/secret',
          ),
        );
    await db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            providerId: providerId,
            rawLink: 'vless://uuid@node.example.net:443#Frankfurt%20Premium',
            protocol: ServerProtocol.vless,
            name: 'Frankfurt Premium',
            host: 'node.example.net',
            port: 443,
            addedAt: DateTime.utc(2026),
          ),
        );
    final container = makeContainer(db);
    final service = container.read(vpnServiceProvider);
    container.read(vpnStoredRecordsProvider);

    final redactor = await Stream.periodic(
      const Duration(milliseconds: 20),
      (_) => service.recordRedactor,
    ).firstWhere(
      (redactor) =>
          redactor.text('Frankfurt Premium').value != 'Frankfurt Premium',
    );

    final line = redactor.text(
      'GET sub.provider-example.org then node.example.net via Frankfurt Premium',
    );
    expect(line.value, 'GET <server> then <server> via <proxy>');
  });
}
