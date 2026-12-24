// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/connect_steps.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/connect_steps.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/pump_screen.dart';

const _failure = RuleUnbuildable(1);

/// Holds the read of the rules a step waits for.
class _HeldRules implements RuleRepository {
  final answer = Completer<List<RuleGroupWithRules>>();
  var reads = 0;

  @override
  Future<List<RuleGroupWithRules>> loadGroups() {
    reads++;
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('a press on Open waits for the one before it, and tells one that '
      'failed', (tester) async {
    final rules = _HeldRules();
    await pumpScreen(
      tester,
      const Scaffold(),
      overrides: [
        ruleRepositoryProvider.overrideWithValue(rules),
        connectStepsProvider.overrideWith(connectStepsHere),
      ],
    );
    final context = tester.element(find.byType(Scaffold));
    final openRule =
        ProviderScope.containerOf(
          context,
        ).read(connectStepsProvider)[ConnectStep.openRule]!;
    openRule(context, _failure);
    openRule(context, _failure);
    await tester.pump();
    expect(rules.reads, 1);

    rules.answer.completeError(PlatformException(code: 'refused'));
    await pumpFrames(tester);
    expect(
      find.text(AppLocale.en.buildSync().hotspot.state.failed),
      findsOneWidget,
    );
  });
}
