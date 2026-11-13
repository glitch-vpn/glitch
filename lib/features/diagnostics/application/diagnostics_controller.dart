// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine, VpnNotificationTexts;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/net/check_client.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/settings_repository.dart'
    show AppPreferences;
import '../../../data/repositories/store_failure.dart';
import '../../../data/vpn/diagnostics.dart';
import '../../../data/vpn/diagnostics_report.dart';
import '../../../data/vpn/engine_support.dart' show EngineMode;
import '../../../data/vpn/routing_plan.dart';
import '../../../data/vpn/session_geo.dart';
import 'diagnostics_restore.dart';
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

/// Step 2: a run is going. [progress] is null for the moment before it has
/// said anything.
final class DiagnosticsRunning extends DiagnosticsState {
  const DiagnosticsRunning({required this.provider, this.progress});

  final ProviderWithServers provider;
  final DiagnosticsProgress? progress;
}

/// Step 3: the run has ended, finished or stopped, and the user's connection has
/// been put back. [handedOver] is set once the report went to a file or a share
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

/// Ends a run still going in [container] and waits for its clean-up: the
/// session is disconnected, the log level restored and the user's connection
/// put back. The app calls it before its process ends, since a session left up
/// in the core is reattached on the next launch as if it were the user's. It
/// does not build a controller that is not there.
Future<void> stopDiagnosticsRun(ProviderContainer container) async {
  if (!container.exists(diagnosticsControllerProvider)) return;
  await container.read(diagnosticsControllerProvider.notifier).stop();
}

/// The diagnostics wizard's state. Starting a run takes the user's connection
/// down and the run itself puts it back (`startDiagnostics`); this controller
/// only starts the run and stops it, so it never reconnects by itself. A run
/// does not outlive the wizard: disposing the controller, hiding the app or the
/// desktop window closing (`stopDiagnosticsRun`) stops it.
@riverpod
class DiagnosticsController extends _$DiagnosticsController {
  DiagnosticsRun? _run;
  StreamSubscription<DiagnosticsProgress>? _progress;

  @override
  DiagnosticsState build() {
    final lifecycle = AppLifecycleListener(onHide: () => unawaited(stop()));
    ref.onDispose(() {
      lifecycle.dispose();
      unawaited(_progress?.cancel());
      final run = _run;
      _run = null;
      if (run != null) unawaited(run.stop());
    });
    return const DiagnosticsSteps();
  }

  /// Starts a run over [provider]'s servers with the user's check list.
  /// [providerName] is what the report calls the provider.
  Future<void> run(
    ProviderWithServers provider, {
    required VpnNotificationTexts notification,
    required String providerName,
  }) async {
    switch (state) {
      case DiagnosticsRunning() || DiagnosticsFinished():
        return;
      case DiagnosticsSteps():
        break;
    }
    final preferences = ref.read(preferencesProvider).value;
    if (preferences == null || preferences.checkAddresses.isEmpty) return;

    final geoAssetsDir = await _geoAssetsDirectory(preferences);
    if (!ref.mounted || state is! DiagnosticsSteps) return;

    state = DiagnosticsRunning(provider: provider);
    final run = ref.read(diagnosticsStarterProvider)(
      vpn: ref.read(vpnServiceProvider),
      client: CheckClient(),
      provider: provider,
      checkAddresses: preferences.checkAddresses,
      preferences: preferences,
      geoAssetsDir: geoAssetsDir,
      restore: ref.read(diagnosticsRestoreProvider),
      notification: notification,
    );
    _run = run;

    DiagnosticsProgress? last;
    _progress = run.progress.listen(
      (progress) {
        last = progress;
        state = DiagnosticsRunning(provider: provider, progress: progress);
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
  }

  /// The geo files the user's own session reads, which xray reloads from this
  /// folder when the run's sessions start. Empty when the store cannot be read.
  Future<String> _geoAssetsDirectory(AppPreferences preferences) async {
    if (preferences.selection == null) return '';
    try {
      return await sessionGeoDirectory(
        selection: preferences.selection,
        providers: await ref.read(configRepositoryProvider).loadProviders(),
        ruleGroups: await ref.read(ruleRepositoryProvider).loadGroups(),
        depth: routingDepthOf(preferences),
        pipeline: () => ref.read(geoPipelineProvider),
      );
    } on StoreFailure {
      return '';
    }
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
