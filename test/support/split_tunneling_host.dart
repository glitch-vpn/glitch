// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/split_tunneling_panel.dart';

import 'advanced_routing_host.dart';
import 'home_harness.dart' show inMemoryStore;
import 'panel_host.dart';

/// A recording repository that also remembers the moves.
class SplitTunnelingRepository extends RecordingRuleRepository {
  SplitTunnelingRepository(super.db);

  final moved = <(int, RuleOutcome?)>[];

  @override
  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    RouteTarget? target,
  }) async {
    moved.add((ruleId, outcome));
    return const Ok(null);
  }
}

class _StaticAppPicker extends AppPickerController {
  @override
  AppPickerState build() =>
      const AppPickerReady(apps: splitTunnelingApps, icons: {});
}

const splitTunnelingApps = [
  PickableApp(
    value: 'com.android.chrome',
    label: 'Google Chrome',
    subtitle: 'com.android.chrome',
    iconKey: 'com.android.chrome',
  ),
  PickableApp(
    value: 'org.telegram.messenger',
    label: 'Telegram',
    subtitle: 'org.telegram.messenger',
    iconKey: 'org.telegram.messenger',
  ),
  PickableApp(
    value: 'com.weather.tracker',
    label: 'Weather Tracker',
    subtitle: 'com.weather.tracker',
    iconKey: 'com.weather.tracker',
  ),
  PickableApp(
    value: 'com.google.android.youtube',
    label: 'YouTube',
    subtitle: 'com.google.android.youtube',
    iconKey: 'com.google.android.youtube',
  ),
];

/// The default group: Chrome goes direct (ticked under Direct), Telegram goes
/// through the VPN (a conflict under Direct), and a hand-typed package the
/// listing lacks goes direct.
RoutingState splitTunnelingState() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.app, 'com.android.chrome', RuleOutcome.direct),
        ruleView(2, RuleKind.app, 'org.telegram.messenger', RuleOutcome.proxy),
        ruleView(3, RuleKind.app, 'com.example.typed', RuleOutcome.direct),
        ruleView(4, RuleKind.domain, 'example.com', RuleOutcome.direct),
      ],
    ),
  ],
);

/// Opens K18 for the default group over a shell host, and answers the
/// repository that records what a tap wrote.
Future<SplitTunnelingRepository> openSplitTunneling(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
}) async {
  final repository = SplitTunnelingRepository(inMemoryStore());
  final List<Override> overrides = [
    ...advancedRoutingOverrides(
      repository: repository,
      state: splitTunnelingState(),
      variant: variant,
    ),
    appPickerControllerProvider.overrideWith(_StaticAppPicker.new),
  ];
  final host = await pumpPanelHost(
    tester,
    mode: mode,
    variant: variant,
    overrides: overrides,
  );
  unawaited(
    showSplitTunneling(
      host.context,
      host.ref,
      splitTunnelingState().groups.single,
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}
