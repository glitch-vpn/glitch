// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_section.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/features/settings/presentation/advanced_routing.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/geo_settings_host.dart';
import '../../support/routing_fixtures.dart';
import '../../support/tab_order.dart';

RoutingRuleView _rule(int id, String value) => RoutingRuleView(
  rule: RoutingRule(
    id: id,
    groupId: 1,
    kind: RuleKind.domain,
    value: value,
    outcome: RuleOutcome.proxy,
    sortIndex: id,
    fromAppList: false,
  ),
);

final _routing = RoutingState(
  groups: [
    RoutingGroupView(
      group: RuleGroup(
        providerContentEdited: false,
        id: 1,
        isDefault: true,
        enabled: true,
        droppedEntryCount: 0,
        scopedToServerGroups: false,
        position: 0,
      ),
      rules: [_rule(1, '.ru'), _rule(2, '.com'), _rule(3, '.org')],
    ),
  ],
);

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await pumpFrames(tester, frames: 12);
}

/// The phone's Routing screen stands under its own 56 header, outside the page's
/// scroll.
const _pushedScreenHeader = Rect.fromLTWH(0, 0, 390, 56);

/// Presses Tab through the page the screen shows, from its end, and returns the
/// stops that had no ring on screen and every stop reached.
Future<({List<String> hidden, List<FocusNode> stops})> _walk(
  WidgetTester tester,
) async {
  final scroller = find.byType(SingleChildScrollView).first;
  // Routing's desktop columns scroll apart. The groups column is a
  // SingleChildScrollView and the rules column a CustomScrollView, so a stop
  // is on screen when any of the page's scrollers holds it.
  final viewports = [
    for (final finder in [
      find.byType(SingleChildScrollView),
      find.byType(CustomScrollView),
    ])
      for (final element in finder.evaluate())
        tester.getRect(find.byWidget(element.widget)),
  ];
  // The desktop's tab strip stands above the page, outside its scroll.
  final strips = find.byWidgetPredicate((widget) => widget is GlitchTabStrip);
  final strip =
      strips.evaluate().isEmpty ? Rect.zero : tester.getRect(strips.first);
  bool onScreen(FocusNode node) => viewports.any(
    (viewport) =>
        viewport.contains(node.rect.center) &&
        viewport.contains(node.rect.topLeft + const Offset(1, 1)),
  );

  // The page rests at its end, as it does after the user read down it, and
  // focus arrives from outside it.
  await tester.drag(scroller, const Offset(0, -5000));
  await pumpFrames(tester);

  final stops = <FocusNode>[];
  final hidden = <String>[];
  FocusNode? previous;
  for (var press = 0; press < 80; press++) {
    await _tab(tester);
    final node = FocusManager.instance.primaryFocus!;
    if (node == previous) break;
    if (stops.contains(node)) break;
    stops.add(node);
    previous = node;
    if (!onScreen(node) &&
        !strip.contains(node.rect.center) &&
        !_pushedScreenHeader.contains(node.rect.center)) {
      hidden.add('stop $press at ${node.rect}');
    }
  }
  return (hidden: hidden, stops: stops);
}

/// A page longer than its frame scrolls as Tab walks it, so its rows are read
/// at two offsets and one stop's box seems to hold another's: the phone's
/// Settings home and Routing are drawn on a frame that holds all of them.
Size? _frameHoldingThePage(ShellMode shell) =>
    shell == ShellMode.mobile ? Size(ShellMode.mobile.frame.width, 1600) : null;

/// The block a stop sits in: its settings group or section, else a block of its
/// own, since a control outside every block is not part of one.
List<Object> _blockOwners(List<TabStop> stops) => [
  for (final (index, stop) in stops.indexed)
    stop.elementOf<GlitchSettingsGroup>() ??
        stop.elementOf<GlitchSection>() ??
        'loose $index',
];

// A golden shows the screen at rest. Whether Tab reaches every control with
// its ring on screen is a property of the focus order, which a picture misses.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(WidgetTester tester, ShellMode shell, {Size? size}) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: shell,
      size: size,
      overrides: [
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(_routing),
        ),
        geoSettingsControllerProvider(
          groupId: 1,
          geoipUrl: null,
          geositeUrl: null,
        ).overrideWith(
          () => StaticGeoSettingsController(emptyGeoSettingsState),
        ),
        // A drift stream outlives the tree; the section it feeds is not under test.
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(
            preferences(desktopAdvanced: shell == ShellMode.desktopAdvanced),
          ),
        ),
        standardRoutingProvider.overrideWith(
          (ref) => Stream.value(
            StandardProjection.read(
              groups: [
                ruleGroupWithRules(
                  rules: [
                    routingRule(
                      1,
                      RuleKind.domain,
                      'sberbank.ru',
                      RuleOutcome.direct,
                    ),
                  ],
                ),
                ruleGroupWithRules(id: 2, provider: true, position: 1),
              ],
              mode: CatchAll.proxyAll,
              appKind: RuleKind.app,
            ),
          ),
        ),
      ],
      // The screen shows its loader until the preferences stream emits, and
      // the Tab presses scroll the page on live tickers.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  for (final shell in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    testWidgets('Tab finishes each block of the ${shell.name} home in turn', (
      tester,
    ) async {
      // The desktop's General now stands its tiles inline and outgrows its
      // 730 frame, which a scrolling page reads at two offsets.
      await pump(
        tester,
        shell,
        size: Size(
          shell.frame.width,
          _frameHoldingThePage(shell)?.height ?? 1200,
        ),
      );

      final stops = await tabRound(tester);

      expectEachOwnerFinished(_blockOwners(stops));
      expectContainedStopsFollow(stops);
    });

    testWidgets('Tab finishes each block of Routing on ${shell.name}', (
      tester,
    ) async {
      await pump(tester, shell, size: _frameHoldingThePage(shell));

      final labels = tester.element(find.byType(SettingsScreen)).t.settings;
      await tester.tap(find.text(labels.routing.title));
      await pumpFrames(tester);

      final stops = await tabRound(tester);

      expectEachOwnerFinished(_blockOwners(stops));
      expectContainedStopsFollow(stops);

      if (shell == ShellMode.desktopAdvanced) {
        // The groups' column is done before the open group's column begins.
        final column = AdvancedRouting.groupsColumn + 24 + 12;
        expectEachOwnerFinished([
          for (final stop in stops)
            stop.elementOf<GlitchTabStrip>() != null
                ? 'tabs'
                : stop.rect.left < column
                ? 'groups'
                : 'content',
        ]);
      }
    });
    testWidgets('Tab reaches every control of the ${shell.name} home', (
      tester,
    ) async {
      await pump(tester, shell);

      final walk = await _walk(tester);

      expect(walk.hidden, isEmpty, reason: 'stops with no ring on screen');
      expect(walk.stops.length, greaterThanOrEqualTo(8));
    });

    testWidgets('Tab reaches every control of Routing on ${shell.name}', (
      tester,
    ) async {
      await pump(tester, shell);

      final labels = tester.element(find.byType(SettingsScreen)).t.settings;
      await tester.tap(find.text(labels.routing.title));
      await pumpFrames(tester);

      final walk = await _walk(tester);

      expect(walk.hidden, isEmpty, reason: 'stops with no ring on screen');
      // Advanced: the groups' rules, the geo addresses and the DNS fields.
      // Standard: the toolbar, the lists, the providers and the DNS choices.
      expect(
        walk.stops.length,
        greaterThanOrEqualTo(shell == ShellMode.desktopAdvanced ? 20 : 12),
      );
    });
  }
}
