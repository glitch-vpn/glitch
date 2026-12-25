// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/rule_support.dart';
import 'package:glitch/features/settings/presentation/geo_file_wait_line.dart';
import 'package:glitch/features/settings/presentation/what_applies_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnDnsMode;

import '../../support/advanced_routing_host.dart';
import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/panel_host.dart';

/// The goldens show a few planned rules, so they cannot see that a long plan
/// builds only the rows inside the panel.
const _count = 5000;

String _value(int index) => 'd${index.toString().padLeft(4, '0')}.example';

RoutingState _rules({String? first}) => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        for (var index = 0; index < _count; index++)
          ruleView(
            index + 1,
            RuleKind.domain,
            index == 0 && first != null ? first : _value(index),
            RuleOutcome.direct,
          ),
      ],
    ),
  ],
);

class _HeldRouting extends RoutingController {
  _HeldRouting(this._state);

  RoutingState _state;
  StreamController<RoutingState>? _extra;

  @override
  Stream<RoutingState> build() {
    final extra = StreamController<RoutingState>();
    _extra = extra;
    ref.onDispose(extra.close);
    return Stream.multi((listener) {
      listener.add(_state);
      extra.stream.listen(listener.add, onDone: listener.close);
    });
  }

  void replace(RoutingState next) {
    _state = next;
    _extra?.add(next);
  }
}

void main() {
  testWidgets(
    'What applies builds the planned rules in view, and Tab from the server button leaves them',
    (tester) async {
      final held = _HeldRouting(_rules());
      final host = await pumpPanelHost(
        tester,
        overrides: [
          routingControllerProvider.overrideWith(() => held),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(
              preferences(
                desktopAdvanced: true,
                selection: const SelectedAllProviders(),
              ),
            ),
          ),
          configGroupsProvider.overrideWith(
            (ref) => Stream.value(sampleProviders()),
          ),
          linkVerdictsProvider.overrideWith((ref) async => LinkVerdicts.empty),
        ],
      );
      unawaited(showWhatApplies(host.context));
      await _untilRules(tester);

      _expectRulesFit(tester);
      held.replace(_rules(first: 'renamed.example'));
      await tester.pump();
      _expectRulesFit(tester);

      expect(find.text('renamed.example'), findsOneWidget);
      expect(find.text(_value(_count - 1)), findsNothing);

      await jumpUntilVisible(tester, _position(tester), _value(_count - 1));
      expect(find.text(_value(_count - 1)), findsOneWidget);
      _expectRulesFit(tester);

      await retreatPastCache(tester, _ruleTexts);
      expect(find.text(_value(_count - 1)), findsNothing);
      _position(tester).jumpTo(0);
      await tester.pump();

      final server = find.text(
        AppLocale.en.translations.serverSelection.auto.title,
      );
      final serverFocus = Focus.of(tester.element(server));
      serverFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (var pump = 0; pump < 12; pump++) {
        await tester.pump();
        expect(_focusedRule(), isNull);
      }
      expect(FocusManager.instance.primaryFocus, serverFocus);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('What applies says of a rule that its list could not be read', (
    tester,
  ) async {
    final groups = [
      ruleGroupWithRules(
        geositeUrl: typedGeositeUrl,
        rules: [
          routingRule(1, RuleKind.geosite, 'mix', RuleOutcome.reject),
          routingRule(2, RuleKind.geosite, 'mix@ads', RuleOutcome.reject),
        ],
      ),
    ];
    final downloads =
        GeoDownloads()..setUnread({'1 geosite:mix@ads': typedGeositeUrl});
    final host = await pumpPanelHost(
      tester,
      overrides: [
        whatAppliesPlanProvider(const SelectedAllProviders()).overrideWith(
          (ref) => RoutingPlan(
            groups: groups,
            dns: const PlannedDns(mode: VpnDnsMode.normal),
            rules: {
              RuleOutcome.reject: [
                for (final rule in groups.single.rules)
                  PlannedRule(rule: rule, from: groups.single),
              ],
            },
            catchAll: CatchAll.proxyAll,
          ),
        ),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(
              desktopAdvanced: true,
              selection: const SelectedAllProviders(),
            ),
          ),
        ),
        configGroupsProvider.overrideWith(
          (ref) => Stream.value(sampleProviders()),
        ),
        linkVerdictsProvider.overrideWith((ref) async => LinkVerdicts.empty),
        geoFileWaitsOverride(groups, downloads),
      ],
    );
    unawaited(showWhatApplies(host.context));
    for (
      var frame = 0;
      frame < 30 && find.text('mix@ads').evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tester.pump();

    final said = find.byType(GeoFileWaitLine);
    expect(said, findsOneWidget);
    expect(
      tester.getTopLeft(said).dy,
      greaterThan(tester.getTopLeft(find.text('mix@ads')).dy),
    );
    expect(
      tester.getTopLeft(find.text('mix')).dy,
      lessThan(tester.getTopLeft(find.text('mix@ads')).dy),
    );
  });
}

Future<void> _untilRules(WidgetTester tester) async {
  for (var frame = 0; frame < 30 && _built(tester) == 0; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

int _built(WidgetTester tester) => _ruleTexts.evaluate().length;

void _expectRulesFit(WidgetTester tester) => expectRowsFitTheViewport(
  tester,
  rows: _ruleTexts,
  total: _count,
  rowsOfSlack: 8,
  strideOf:
      (row) =>
          (row.renderObject! as RenderBox).size.height +
          row.tokens.metrics.spacingSm,
);

ScrollPosition _position(WidgetTester tester) =>
    scrollPositionOf(tester, _ruleTexts);

Finder get _ruleTexts => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.data?.endsWith('.example') ?? false),
);

String? _focusedRule() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? value;
  void take(Text text) {
    if (text.data?.endsWith('.example') ?? false) value = text.data;
  }

  void visit(Element element) {
    final widget = element.widget;
    if (widget is Text) take(widget);
    if (value == null) element.visitChildren(visit);
  }

  visit(context as Element);
  return value;
}
