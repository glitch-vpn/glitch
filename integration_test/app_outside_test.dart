// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/vpn/engine_support.dart';

import '../test/support/results.dart';
import 'support/scenario.dart';

/// The user in whose name a page is opened from outside the app.
const _anotherApp = 'com.android.shell';

void main() {
  scenario(
    'An app sent past the VPN opens the internet and not the site '
    'behind the server, and once its rule names another app the other way round',
    (glitch) async {
      final [harbor] = await glitch.startServers(['Harbor 01']);
      await glitch.openForTheFirstTime();
      await glitch.addSubscription();
      await glitch.finishFirstRun();
      // The other scenarios run on xray.
      await glitch.set((settings) => settings.setEngineMode(EngineMode.mihomo));
      final rules = glitch.app.read(ruleRepositoryProvider);
      final group = await rules.defaultGroupId();
      valueOf(
        await rules.addRule(
          groupId: group,
          kind: RuleKind.app,
          value: _anotherApp,
          outcome: RuleOutcome.direct,
        ),
      );

      await glitch.connect();
      expect(
        await glitch.open(outside) ?? await glitch.open(outside),
        isNotNull,
      );
      expect(await glitch.open(site), isNull);
      await glitch.disconnect();

      final stored = await rules.loadGroups();
      final rule = stored.expand((group) => group.rules).single;
      valueOf(await rules.updateRule(rule.id, value: 'com.android.settings'));
      await glitch.connect();
      expect(await glitch.open(site), harbor.page);
      expect(await glitch.open(outside), isNull);
    },
  );
}
