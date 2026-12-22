// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';

void main() {
  test('marks a stored rule whose value the form would refuse', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final groupId =
        await container.read(ruleRepositoryProvider).defaultGroupId();
    for (final value in ['010.0.0.0/8', '10.0.0.0/8']) {
      await db
          .into(db.rules)
          .insert(
            RulesCompanion.insert(
              groupId: groupId,
              kind: RuleKind.ip,
              value: value,
              outcome: RuleOutcome.reject,
            ),
          );
    }

    container.listen(routingControllerProvider, (_, _) {});
    final state = await container.read(routingControllerProvider.future);

    expect(
      {
        for (final view in state.defaultGroup!.rules)
          view.rule.value: view.isInvalid,
      },
      {'010.0.0.0/8': true, '10.0.0.0/8': false},
    );
  });
}
