// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/main.dart' as app;

import '../../tool/fake_provider/vless_server.dart';

/// The app as a person who already uses it left it, for installed.Tests.ps1:
/// the subscription of the provider beside it is added, then either the VPN is
/// on with Connect on launch and Kill switch, or System proxy is chosen.
///
/// Arguments: a [ConnectionMode]'s name, an [EngineMode]'s, the file that says
/// how it went, and `open` for a VPN without Kill switch.
Future<void> main(List<String> arguments) async {
  final [mode, engine, record, ...rest] = arguments;
  await app.main(const []);
  await withSystemStartContainer((container) async {
    var outcome = 'ready';
    String? killSwitchOnAt;
    try {
      await _seed(
        container,
        ConnectionMode.values.byName(mode),
        EngineMode.values.byName(engine),
        killSwitch: !rest.contains('open'),
        onKillSwitchOn: () => killSwitchOnAt = '${DateTime.now()}',
      );
    } on Object catch (error) {
      outcome = 'failed: $error';
    }
    final logs = container.read(vpnServiceProvider).recentLogs;
    File(record).writeAsStringSync(
      [
        for (final line in logs)
          '${line.at} ${line.level.name} ${line.component} ${line.message}',
        if (killSwitchOnAt != null) 'Kill switch on at $killSwitchOnAt',
        outcome,
      ].join('\n'),
    );
  });
}

Future<void> _seed(
  ProviderContainer container,
  ConnectionMode mode,
  EngineMode engine, {
  required bool killSwitch,
  required void Function() onKillSwitchOn,
}) async {
  final settings = container.read(settingsRepositoryProvider);
  final vpn = container.read(vpnServiceProvider);
  final home = container.read(homeControllerProvider.notifier);
  await container.read(vpnInitializationProvider.future);
  await vpn.setLogLevel(LogLevelChoice.debug);

  _done(await settings.markFirstRunDone());
  _done(await settings.setProbeAddress('http://$pingBehindServer'));
  _done(await settings.setConnectionMode(mode));
  _done(await settings.setEngineMode(engine));
  _done(await settings.setConnectOnLaunch(mode == ConnectionMode.vpn));
  if (mode == ConnectionMode.vpn) {
    // GitHub asks its runner every minute whether the job still runs, and
    // cancels one it cannot reach. The person's rule keeps that way open.
    final rules = container.read(ruleRepositoryProvider);
    _done(
      await rules.addRule(
        groupId: await rules.defaultGroupId(),
        kind: RuleKind.domain,
        value: 'actions.githubusercontent.com',
        outcome: RuleOutcome.direct,
      ),
    );
  }
  final added = _done(
    await home.addSubscription('http://127.0.0.1:18580/sub/live'),
  );
  if (added is! FirstFetchLanded) throw StateError('$added');
  if (mode != ConnectionMode.vpn) {
    // Its window's close is the app's end here.
    final tray = container.read(windowsTrayPreferencesProvider.notifier);
    _done(await tray.set(WindowsTraySwitch.minimizeOnClose, false));
    return;
  }

  if (killSwitch) {
    final block = container.read(windowsKillSwitchProvider.notifier);
    _applied(await block.turnOn());
    onKillSwitchOn();
    while (!container.read(windowsKillSwitchProvider).awaitingKeepDecision) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    _applied(await block.keep());
  }
  _done(await automaticConnect(container, null, connectionMode: mode));
}

T _done<T>(Result<T, Object> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('$failure'),
};

void _applied(TrafficBlockAnswer answer) {
  if (answer != TrafficBlockAnswer.applied) throw StateError('$answer');
}
