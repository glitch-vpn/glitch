// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_rule_validation.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

typedef _RowCase =
    ({
      String name,
      RoutingRuleView view,
      RuleSupportState support,
      VpnEngine? engine,
      String? appLabel,
    });

const _longAppPackage = 'com.example.bank.business';
const _longAppLabel = 'Example Bank Business Payments & Cards';
const _shortAppPackage = 'a';
const _shortAppLabel = 'X';

List<_RowCase> _cases() => [
  (
    name: 'long domain',
    view: ruleView(
      1,
      RuleKind.domain,
      'static-assets.cdn.some-long-provider-name.example',
      RuleOutcome.direct,
    ),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'one-letter domain',
    view: ruleView(2, RuleKind.domain, 'a', RuleOutcome.proxy),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'long full domain with engine reason',
    view: ruleView(
      3,
      RuleKind.full,
      'very-long-subdomain.internal.service.corp.example.com',
      RuleOutcome.reject,
    ),
    support: RuleSupportState.notCarried,
    engine: VpnEngine.xray,
    appLabel: null,
  ),
  (
    name: 'short keyword',
    view: ruleView(4, RuleKind.keyword, 'ads', RuleOutcome.reject),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'long regexp',
    view: ruleView(
      5,
      RuleKind.regexp,
      r'^https?://([a-z0-9-]+\.)+analytics\.tracker\.example/v[0-9]+/.*$',
      RuleOutcome.reject,
    ),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'long geosite with missing geo file reason',
    view: ruleView(
      6,
      RuleKind.geosite,
      'category-public-tracker-and-advertising-domains',
      RuleOutcome.direct,
    ),
    support: RuleSupportState.geoFileMissing,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'invalid geosite',
    view: ruleView(
      7,
      RuleKind.geosite,
      'unknown-tag',
      RuleOutcome.direct,
      geoStatus: GeoRuleStatus.tagMissing,
    ),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'short geoip',
    view: ruleView(8, RuleKind.geoip, 'ru', RuleOutcome.direct),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'windows process path with left-out reason',
    view: ruleView(
      9,
      RuleKind.process,
      r'C:\Program Files\Some Vendor\Product Name\bin\updater-service.exe',
      RuleOutcome.reject,
    ),
    support: RuleSupportState.notCarried,
    engine: VpnEngine.xray,
    appLabel: null,
  ),
  (
    name: 'short process',
    view: ruleView(10, RuleKind.process, 'a', RuleOutcome.direct),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'app with long name',
    view: ruleView(11, RuleKind.app, _longAppPackage, RuleOutcome.direct),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: _longAppLabel,
  ),
  (
    name: 'app with one-letter name and reason',
    view: ruleView(12, RuleKind.app, _shortAppPackage, RuleOutcome.proxy),
    support: RuleSupportState.notCarried,
    engine: VpnEngine.mihomo,
    appLabel: _shortAppLabel,
  ),
  (
    name: 'ipv6 range',
    view: ruleView(
      13,
      RuleKind.ip,
      '2001:0db8:85a3:0000:0000:8a2e:0370:7334/64',
      RuleOutcome.proxy,
    ),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'short ipv4',
    view: ruleView(14, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
    support: RuleSupportState.supported,
    engine: null,
    appLabel: null,
  ),
  (
    name: 'routed to chain with engine reason',
    view: ruleView(
      15,
      RuleKind.domain,
      'work.internal.example.com',
      RuleOutcome.route,
      target: const RouteTarget.chain([
        RouteHop(serverId: 101, label: 'Amsterdam'),
        RouteHop(serverId: 102, label: 'Frankfurt'),
      ]),
    ),
    support: RuleSupportState.notCarried,
    engine: VpnEngine.mihomo,
    appLabel: null,
  ),
  (
    name: 'routed to missing server',
    view: ruleView(
      16,
      RuleKind.domain,
      'old-endpoint.example.com',
      RuleOutcome.route,
      target: const RouteTarget.server(serverId: null, name: 'Oslo'),
    ),
    support: RuleSupportState.targetMissing,
    engine: null,
    appLabel: null,
  ),
];

// Holds RuleRow.measureHeight to the row's laid-out height across shells and
// text scales; goldens cannot see a measurement drifting from layout.
void main() {
  setUpAll(loadAppFonts);

  final cases = _cases();
  final providers = routeProviders();
  final shells = [
    (mode: ShellMode.mobile, width: 358.0, checkboxes: [false, true]),
    (mode: ShellMode.tablet, width: 880.0, checkboxes: [false, true]),
    (mode: ShellMode.desktopAdvanced, width: 772.0, checkboxes: [true]),
  ];

  for (final shell in shells) {
    for (final textScale in [1.0, 1.5]) {
      for (final showCheckbox in shell.checkboxes) {
        testWidgets('measured height matches laid-out height on ${shell.mode} '
            'at text scale $textScale (checkbox: $showCheckbox)', (
          tester,
        ) async {
          final measured = <String, double>{};
          final cache = RuleRowHeightCache();
          final keys = {for (final entry in cases) entry.name: GlobalKey()};

          await pumpScreen(
            tester,
            MediaQuery(
              data: MediaQueryData(
                size: shell.mode.frame,
                textScaler: TextScaler.linear(textScale),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: shell.width,
                      child: Builder(
                        builder: (context) {
                          measured.clear();
                          for (final entry in cases) {
                            measured[entry.name] = RuleRow.measureHeight(
                              context: context,
                              view: entry.view,
                              support: entry.support,
                              engine: entry.engine,
                              showCheckbox: showCheckbox,
                              availableWidth: shell.width,
                              appLabel: entry.appLabel,
                              providers: providers,
                              cache: cache,
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final entry in cases)
                                RuleRow(
                                  key: keys[entry.name],
                                  view: entry.view,
                                  support: entry.support,
                                  engine: entry.engine,
                                  appLabel: entry.appLabel,
                                  checked: false,
                                  showCheckbox: showCheckbox,
                                  onToggle: () {},
                                  onLongPress: () {},
                                  onTap: () {},
                                  onDelete: () {},
                                  onEdit: () {},
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            mode: shell.mode,
            overrides: [
              configGroupsProvider.overrideWith(
                (ref) => Stream.value(providers),
              ),
              installedAppIconProvider(
                _longAppPackage,
              ).overrideWith((ref) async => null),
              installedAppIconProvider(
                _shortAppPackage,
              ).overrideWith((ref) async => null),
            ],
            // Riverpod needs tickers to deliver stream overrides; pump a
            // bounded count rather than waiting on settle.
            settle: false,
            tickersEnabled: true,
          );
          await pumpFrames(tester, frames: 8);

          for (final entry in cases) {
            final actual = tester.getSize(find.byKey(keys[entry.name]!)).height;
            expect(
              measured[entry.name],
              closeTo(actual, 0.01),
              reason:
                  '${entry.name} on ${shell.mode} at scale $textScale '
                  '(checkbox: $showCheckbox)',
            );
          }
        });
      }
    }
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    testWidgets(
      'an app rule on $mode stays as tall as its label when the label arrives late',
      (tester) async {
        final arrived = Completer<Map<String, String>>();
        final errors = <FlutterErrorDetails>[];
        final previous = FlutterError.onError;
        FlutterError.onError = errors.add;
        addTearDown(() => FlutterError.onError = previous);

        await pumpScreen(
          tester,
          framed(advancedRoutingPage()),
          mode: mode,
          overrides: [
            ...advancedRoutingOverrides(
              repository: recordingRuleRepository(),
              state: _lateLabelState(),
            ),
            installedAppLabelsProvider.overrideWith((ref) => arrived.future),
            installedAppIconProvider(
              _lateLongPackage,
            ).overrideWith((ref) async => null),
            installedAppIconProvider(
              _lateShortPackage,
            ).overrideWith((ref) async => null),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester, frames: 8);
        FlutterError.onError = previous;

        _expectExtentMatchesLabel(tester, 1, null);
        _expectExtentMatchesLabel(tester, 2, null);

        FlutterError.onError = errors.add;
        arrived.complete({
          _lateLongPackage: _lateShortLabel,
          _lateShortPackage: _lateLongLabel,
        });
        await pumpFrames(tester, frames: 8);
        FlutterError.onError = previous;

        expect(find.text(_lateShortLabel), findsOneWidget);
        expect(find.text(_lateLongLabel), findsOneWidget);
        _expectExtentMatchesLabel(
          tester,
          1,
          _lateShortLabel,
          requireDifference: mode == ShellMode.mobile,
        );
        _expectExtentMatchesLabel(
          tester,
          2,
          _lateLongLabel,
          requireDifference: mode == ShellMode.mobile,
        );
        expect(
          errors.where(
            (details) => details.exceptionAsString().contains('overflowed'),
          ),
          isEmpty,
        );
      },
    );
  }
}

const _lateLongPackage =
    'com.google.android.apps.maps.navigation.offline.tiles';
const _lateShortLabel = 'Maps';
const _lateShortPackage = 'a.b';
const _lateLongLabel =
    'Example Bank Business Payments and Cards International Edition Plus';

RoutingState _lateLabelState() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(
          1,
          RuleKind.app,
          _lateLongPackage,
          RuleOutcome.direct,
          groupId: 1,
        ),
        ruleView(
          2,
          RuleKind.app,
          _lateShortPackage,
          RuleOutcome.direct,
          groupId: 1,
        ),
        ruleView(
          3,
          RuleKind.domain,
          'example.com',
          RuleOutcome.direct,
          groupId: 1,
        ),
      ],
    ),
  ],
);

/// The sliver forces the row to the height it measured. [label] is the name
/// the row is showing: null while the lookup is still pending.
void _expectExtentMatchesLabel(
  WidgetTester tester,
  int id,
  String? label, {
  bool requireDifference = false,
}) {
  final finder = find.byWidgetPredicate(
    (widget) => widget is RuleRow && widget.view.rule.id == id,
  );
  final row = tester.widget<RuleRow>(finder);
  expect(row.appLabel, label, reason: 'rule $id');
  final size = tester.getSize(finder);
  final forLabel = RuleRow.measureHeight(
    context: tester.element(finder),
    view: row.view,
    support: row.support,
    engine: row.engine,
    showCheckbox: row.showCheckbox,
    availableWidth: size.width,
    appLabel: label,
  );
  if (label != null && requireDifference) {
    final forPackage = RuleRow.measureHeight(
      context: tester.element(finder),
      view: row.view,
      support: row.support,
      engine: row.engine,
      showCheckbox: row.showCheckbox,
      availableWidth: size.width,
    );
    expect(
      forLabel,
      isNot(closeTo(forPackage, 0.01)),
      reason: 'rule $id label and package need different heights',
    );
  }
  expect(size.height, closeTo(forLabel, 0.01), reason: 'rule $id');
}
