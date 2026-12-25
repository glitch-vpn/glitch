// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../core/time/clock.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/check_client.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/diagnostics.dart';
import '../../../data/vpn/diagnostics_report.dart';
import '../../../data/vpn/diagnostics_servers.dart';
import '../../../data/vpn/engine_support.dart' show EngineMode;
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import 'diagnostics_starter.dart';
import 'os_description.dart';

part 'diagnostics_controller.g.dart';

/// Where the wizard stands: choosing, running, or holding the result.
sealed class DiagnosticsState {
  const DiagnosticsState();
}

/// Step 1: nothing runs.
final class DiagnosticsSteps extends DiagnosticsState {
  const DiagnosticsSteps();
}

/// Step 2: a run is going over [serversToCheck] servers of [provider]'s.
/// [progress] is null for the moment before it has said anything.
final class DiagnosticsRunning extends DiagnosticsState {
  const DiagnosticsRunning({
    required this.provider,
    required this.serversToCheck,
    this.progress,
  });

  final ProviderWithServers provider;
  final int serversToCheck;
  final DiagnosticsProgress? progress;
}

/// Step 3: the run has ended, finished or stopped. [handedOver] is set once the report went to a file or a share
/// target.
final class DiagnosticsFinished extends DiagnosticsState {
  const DiagnosticsFinished({
    required this.provider,
    required this.progress,
    required this.report,
    this.handedOver = false,
  });

  final ProviderWithServers provider;
  final DiagnosticsProgress progress;
  final DiagnosticsReport report;
  final bool handedOver;

  DiagnosticsFinished handOver() => DiagnosticsFinished(
    provider: provider,
    progress: progress,
    report: report,
    handedOver: true,
  );
}

/// The diagnostics wizard's state. A run checks through relays and leaves the
/// user's connection alone; this controller only starts it and stops it. A run
/// does not outlive the wizard: disposing the controller stops it.
@riverpod
class DiagnosticsController extends _$DiagnosticsController {
  DiagnosticsRun? _run;
  StreamSubscription<DiagnosticsProgress>? _progress;

  @override
  DiagnosticsState build() {
    ref.onDispose(() {
      unawaited(_progress?.cancel());
      final run = _run;
      _run = null;
      if (run != null) unawaited(run.stop());
    });
    // The service pings past the kill switch, a run begun over a VPN too.
    whenTrafficPastTunnelEnds(ref, () => unawaited(stop()));
    return const DiagnosticsSteps();
  }

  /// Starts a run over [provider]'s servers with the user's check list.
  /// [providerName] is what the report calls the provider. Where the kill switch
  /// would stop a run under way, none starts: [KillSwitchHolding].
  Future<Result<void, KillSwitchHolding>> run(
    ProviderWithServers provider, {
    required String providerName,
  }) async {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      await windowsKillSwitchKnown(ref);
      if (!ref.mounted) return const Ok(null);
    }
    if (!ref.read(windowsTrafficPastTunnelAllowedProvider)) {
      return const Err(KillSwitchHolding());
    }
    switch (state) {
      case DiagnosticsRunning() || DiagnosticsFinished():
        return const Ok(null);
      case DiagnosticsSteps():
        break;
    }
    final preferences = ref.read(preferencesProvider).value;
    if (preferences == null || preferences.checkAddresses.isEmpty) {
      return const Ok(null);
    }

    final vpn = ref.read(vpnServiceProvider);
    final servers = diagnosticsServersOf(
      provider,
      selectedServerId: preferences.selection?.pinnedServerId,
      parse: ref.read(storedLinkCacheProvider).parse,
      available: ref.read(availableEnginesProvider).value ?? const {},
      mode: preferences.engineMode,
      verdicts: vpn.linkVerdicts,
      globalFingerprint: preferences.tlsFingerprint,
    );
    final serversToCheck = servers.length;
    state = DiagnosticsRunning(
      provider: provider,
      serversToCheck: serversToCheck,
    );
    final run = ref.read(diagnosticsStarterProvider)(
      vpn: vpn,
      client: CheckClient(),
      servers: servers,
      checkAddresses: preferences.checkAddresses,
      preferences: preferences,
      now: ref.read(clockProvider),
    );
    _run = run;

    DiagnosticsProgress? last;
    _progress = run.progress.listen(
      (progress) {
        last = progress;
        state = DiagnosticsRunning(
          provider: provider,
          serversToCheck: serversToCheck,
          progress: progress,
        );
      },
      onDone:
          () => unawaited(
            _finish(
              provider: provider,
              progress: last,
              providerName: providerName,
              checkAddresses: preferences.checkAddresses,
              engineMode: preferences.engineMode,
              routingMode: routingDepthOf(preferences),
            ),
          ),
    );
    return const Ok(null);
  }

  /// Ends the run at once; the result follows with what was collected. Does
  /// nothing when no run is going.
  Future<void> stop() async => _run?.stop();

  void markHandedOver() {
    if (state case final DiagnosticsFinished finished) {
      state = finished.handOver();
    }
  }

  Future<void> _finish({
    required ProviderWithServers provider,
    required DiagnosticsProgress? progress,
    required String providerName,
    required List<String> checkAddresses,
    required EngineMode engineMode,
    required RoutingDepth routingMode,
  }) async {
    if (progress == null) return;
    _run = null;
    CoreVersions? versions;
    try {
      versions = await ref.read(coreVersionsProvider.future);
    } on Object {
      // A core that reports no versions leaves them out of the report.
    }
    final os = await describeOperatingSystem();
    if (!ref.mounted) return;

    final report = DiagnosticsReport.of(
      progress,
      ReportContext(
        createdAt: DateTime.now().toUtc(),
        appVersion: ref.read(appVersionProvider),
        coreVersion: versions?.core,
        engines: {
          if (versions?.xrayCore case final version?)
            VpnEngine.xray.name: version,
          if (versions?.mihomo case final version?)
            VpnEngine.mihomo.name: version,
        },
        os: os,
        engineMode: engineMode,
        routingMode: routingMode,
        providerName: providerName,
        providerServerCount: provider.servers.length,
        checkAddresses: checkAddresses,
      ),
    );
    state = DiagnosticsFinished(
      provider: provider,
      progress: progress,
      report: report,
    );
  }
}
