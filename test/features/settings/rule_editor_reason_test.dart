// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/application/rule_draft_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_card_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/routing_fixtures.dart';

class _SeededDraftController extends RuleDraftController {
  _SeededDraftController(this._draft);

  final RuleDraft _draft;

  @override
  RuleDraft? build() => _draft;
}

const _source = GeoSourceView(
  url: 'https://example.com/geo.dat',
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: null,
);

class _EmptyGeoSettingsController extends GeoSettingsController {
  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => const GeoSettingsState(geoip: _source, geosite: _source);
}

final _state = RoutingState(
  groups: [
    RoutingGroupView(
      group: const RuleGroup(id: 1, providerId: null, enabled: true),
      label: null,
      rules: [
        RoutingRuleView(
          rule: const RoutingRule(
            id: 1,
            groupId: 1,
            kind: RuleKind.domain,
            value: '.ru',
            outcome: RuleOutcome.direct,
            sortIndex: 1,
          ),
        ),
      ],
    ),
  ],
);

Widget _routingCard() => Builder(
  builder: (context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: GlitchExpandableCard(
        icon: tokens.icons.routing,
        title: context.t.settings.routing.title,
        initiallyExpanded: true,
        child: const RoutingCardBody(),
      ),
    );
  },
);

List<Override> _overrides(RuleDraft draft) => [
  routingControllerProvider.overrideWith(() => StaticRoutingController(_state)),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(_EmptyGeoSettingsController.new),
  ruleDraftControllerProvider.overrideWith(() => _SeededDraftController(draft)),
  offerableKindsProvider.overrideWithValue(const [
    RuleKind.domain,
    RuleKind.regexp,
    RuleKind.ip,
  ]),
  preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
];

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing.invalid;

  Future<void> pumpEditor(WidgetTester tester, RuleDraft draft) async {
    await pumpScreen(
      tester,
      framed(_routingCard()),
      overrides: _overrides(draft),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  for (final (name, draft, reason) in [
    (
      'a comma',
      const RuleDraft(
        editingRuleId: 1,
        kind: RuleKind.domain,
        value: 'a.example,b.example',
        outcome: RuleOutcome.direct,
      ),
      labels.comma,
    ),
    (
      'any other refusal',
      const RuleDraft(
        editingRuleId: 1,
        kind: RuleKind.ip,
        value: '10.0.0.0/33',
        outcome: RuleOutcome.direct,
      ),
      labels.other,
    ),
  ]) {
    testWidgets('the rule editor draws the reason for $name', (tester) async {
      await pumpEditor(tester, draft);

      expect(find.text(reason), findsOneWidget);
      for (final other in [labels.comma, labels.regexpSpace, labels.other]) {
        if (other != reason) expect(find.text(other), findsNothing);
      }
    });
  }

  testWidgets('the rule editor draws no reason for a valid value', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      const RuleDraft(
        editingRuleId: 1,
        kind: RuleKind.domain,
        value: 'example.com',
        outcome: RuleOutcome.direct,
      ),
    );

    for (final reason in [labels.comma, labels.regexpSpace, labels.other]) {
      expect(find.text(reason), findsNothing);
    }
  });
}
