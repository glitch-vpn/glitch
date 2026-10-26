// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/rule_values.dart';
import 'package:glitch_vpn/features/settings/application/rule_draft_controller.dart';

import '../../support/fixtures.dart';

void main() {
  group('a draft the confirm can commit', () {
    test('needs a non-empty, well-formed value', () {
      const empty = RuleDraft(
        kind: RuleKind.domain,
        value: '   ',
        outcome: RuleOutcome.proxy,
      );
      expect(empty.canCommit, isFalse);
      expect(empty.isMalformed, isFalse);
      expect(empty.fault, isNull);

      const good = RuleDraft(
        kind: RuleKind.domain,
        value: 'example.com',
        outcome: RuleOutcome.proxy,
      );
      expect(good.canCommit, isTrue);
      expect(good.fault, isNull);
    });

    test('flags a value the routing core would refuse with its reason', () {
      const prefix = RuleDraft(
        kind: RuleKind.ip,
        value: '10.0.0.0/33',
        outcome: RuleOutcome.direct,
      );
      expect(prefix.isMalformed, isTrue);
      expect(prefix.fault, MatcherFault.other);
      expect(prefix.canCommit, isFalse);

      const comma = RuleDraft(
        kind: RuleKind.domain,
        value: 'a.example,b.example',
        outcome: RuleOutcome.proxy,
      );
      expect(comma.fault, MatcherFault.comma);

      const regexpComma = RuleDraft(
        kind: RuleKind.regexp,
        value: r'a{1, 2}',
        outcome: RuleOutcome.proxy,
      );
      expect(regexpComma.fault, MatcherFault.regexpSpace);
    });

    test('refuses an app rule that rejects', () {
      const draft = RuleDraft(
        kind: RuleKind.app,
        value: 'org.example',
        outcome: RuleOutcome.reject,
      );
      expect(draft.canCommit, isFalse);
    });
  });

  group('the entity affordance', () {
    test('is a picker for app and process, a field otherwise', () {
      const app = RuleDraft(
        kind: RuleKind.app,
        value: '',
        outcome: RuleOutcome.proxy,
      );
      const process = RuleDraft(
        kind: RuleKind.process,
        value: '',
        outcome: RuleOutcome.proxy,
      );
      const domain = RuleDraft(
        kind: RuleKind.domain,
        value: '',
        outcome: RuleOutcome.proxy,
      );
      expect(app.picksEntity, isTrue);
      expect(process.picksEntity, isTrue);
      expect(domain.picksEntity, isFalse);
    });
  });

  group('the controller', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    RuleDraftController controller() =>
        container.read(ruleDraftControllerProvider.notifier);

    test('opens closed', () {
      expect(container.read(ruleDraftControllerProvider), isNull);
    });

    test('starts a new domain draft', () {
      controller().startNew();
      final draft = container.read(ruleDraftControllerProvider)!;
      expect(draft.isNew, isTrue);
      expect(draft.kind, RuleKind.domain);
    });

    test('edits an existing rule in place', () {
      controller().startEdit(
        routingRule(7, RuleKind.geoip, 'ru', RuleOutcome.proxy),
      );
      final draft = container.read(ruleDraftControllerProvider)!;
      expect(draft.editingRuleId, 7);
      expect(draft.value, 'ru');
    });

    test('pulls a reject outcome onto proxy when the kind becomes app', () {
      controller()
        ..startNew()
        ..setOutcome(RuleOutcome.reject)
        ..setKind(RuleKind.app);
      expect(
        container.read(ruleDraftControllerProvider)!.outcome,
        RuleOutcome.proxy,
      );
    });

    test('clears a typed value when the kind becomes app', () {
      controller()
        ..startNew()
        ..setValue('example.com')
        ..setKind(RuleKind.app);
      expect(container.read(ruleDraftControllerProvider)!.value, isEmpty);
    });

    test('cancel closes the draft', () {
      controller()
        ..startNew()
        ..cancel();
      expect(container.read(ruleDraftControllerProvider), isNull);
    });
  });
}
