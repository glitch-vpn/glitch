// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/no_servers.dart';

import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

void main() {
  final harness = SubscriptionHarness(secure: true);

  test(
    'a redirect from https to http is told as one and not followed',
    () async {
      final plain = await ScriptedServer.start();
      addTearDown(plain.close);
      harness.server.script(ScriptedResponse.redirect(302, '${plain.url()}'));
      final id = await harness.create();

      final outcome = valueOf(await harness.refresher().refresh(id));

      expect(outcome.noServers?.reason, NoServersReason.insecureRedirect);
      expect(plain.requests, isEmpty);
    },
  );

  group('a link that leads to plain http, with a backup', () {
    late ScriptedServer backup;
    late int id;

    setUp(() async {
      final plain = await ScriptedServer.start();
      addTearDown(plain.close);
      harness.server.script(ScriptedResponse.redirect(302, '${plain.url()}'));
      backup = await harness.extraServer();
      id = await harness.create();
      await harness.setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value('${backup.url()}')),
      );
    });

    test('keeps its own reason when the backup answers 503', () async {
      backup.script(ScriptedResponse.empty(503));

      final outcome = valueOf(await harness.refresher().refresh(id));

      expect(backup.requests, hasLength(1));
      expect(outcome.noServers?.reason, NoServersReason.insecureRedirect);
    });

    test('takes the servers the backup brings', () async {
      backup.script(
        ScriptedResponse.text(200, 'vless://uuid@a.example.com:443'),
      );

      final outcome = valueOf(await harness.refresher().refresh(id));

      expect(outcome.noServers, isNull);
      expect(await harness.hostsOf(id), {'a.example.com'});
    });
  });
}
