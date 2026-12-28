// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../app_folders.dart';
import '../data_providers.dart';
import '../db/tables.dart' show UpdateRouteChoice;
import '../live_session.dart';
import '../net/download_routes.dart' show DownloadsOut;
import '../repositories/active_connection.dart' show storedServersOf;
import '../repositories/store_failure.dart';
import '../sources/share_link_server.dart' show carriesPastKillSwitch;
import 'traffic_block.dart';
import 'windows_service_presence.dart';

part 'windows_kill_switch.g.dart';

/// How long the service holds a turn-on before it puts the block back, the
/// same window Windows gives a display change.
const killSwitchKeepSeconds = 15;

/// Unknown state and connecting are not a hold here.
/// [windowsAutomaticTrafficAllowed] is false for both.
@riverpod
bool windowsKillSwitchHolds(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  if (!ref.watch(windowsKillSwitchProvider).on) return false;
  return switch (ref.watch(connectionPhaseProvider)) {
    ConnectionPhase.disconnected || ConnectionPhase.error => true,
    ConnectionPhase.connected => !ref.watch(connectedTunnelProvider),
    _ => false,
  };
}

@riverpod
bool windowsAutomaticTrafficAllowed(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return true;
  final killSwitch = ref.watch(windowsKillSwitchProvider);
  if (!killSwitch.known) return false;
  return !killSwitch.on || ref.watch(connectedTunnelProvider);
}

/// Whether the app may by itself have servers pinged or a relay opened, which
/// goes round the tunnel: under a kill switch that is on, a session whose link
/// is lost counts as none.
@riverpod
bool windowsTrafficPastTunnelAllowed(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return true;
  if (!ref.watch(windowsAutomaticTrafficAllowedProvider)) return false;
  if (!ref.watch(windowsKillSwitchProvider).on) return true;
  return ref.watch(reportedStatsProvider)?.linkUp != false;
}

/// Whether the app's downloads are known to get out. A session under a kill
/// switch that is on has to have carried something first: in its first seconds
/// Auto may lead to a server that is dead, and the core then takes a connection
/// and closes it. It reports no `linkUp` until it knows.
@riverpod
bool windowsDownloadsKnownToPass(Ref ref) {
  if (!ref.watch(windowsTrafficPastTunnelAllowedProvider)) return false;
  return defaultTargetPlatform != TargetPlatform.windows ||
      !ref.watch(windowsKillSwitchProvider).on ||
      ref.watch(reportedStatsProvider)?.linkUp == true;
}

/// Whether the core's service opens relays past the kill switch now: it is on
/// and kept, and no session stands, a dead one included.
@riverpod
bool windowsServiceCarriesRelays(Ref ref) {
  if (defaultTargetPlatform != TargetPlatform.windows) return false;
  final killSwitch = ref.watch(windowsKillSwitchProvider);
  if (!killSwitch.on ||
      !killSwitch.linkRelay ||
      killSwitch.awaitingKeep != null ||
      killSwitch.service != WindowsServicePresence.running) {
    return false;
  }
  return switch (ref.watch(connectionPhaseProvider)) {
    ConnectionPhase.disconnected || ConnectionPhase.error => true,
    _ => false,
  };
}

/// How a download may leave now.
@riverpod
DownloadsOut windowsDownloadsOut(Ref ref) {
  if (ref.watch(windowsTrafficPastTunnelAllowedProvider)) {
    return DownloadsOut.freely;
  }
  if (ref.watch(windowsAutomaticTrafficAllowedProvider)) {
    return DownloadsOut.intoTunnel;
  }
  return ref.watch(windowsServiceCarriesRelaysProvider)
      ? DownloadsOut.throughServers
      : DownloadsOut.none;
}

/// Whether downloads go «Through a server» and the choice holds one that carries
/// them past the kill switch ([carriesPastKillSwitch]) on an engine allowed here.
@Riverpod(keepAlive: true)
Future<bool> chosenServerCarriesPastKillSwitch(Ref ref) async {
  try {
    final (chosen, engineMode) = await ref.watch(
      preferencesProvider.selectAsync(
        (preferences) => (
          preferences.updateRoute == UpdateRouteChoice.server
              ? preferences.updateServer
              : null,
          preferences.engineMode,
        ),
      ),
    );
    if (chosen == null) return false;
    final groups = await ref.watch(configGroupsProvider.future);
    final vpn = ref.watch(vpnServiceProvider);
    final servers = [
      for (final group in storedServersOf(chosen, groups)) ...group.servers,
    ];
    final engines = await vpn.enginesCarrying(
      servers.map((server) => server.rawLink),
      engineMode,
    );
    final carries = servers.any(
      (server) =>
          engines.containsKey(server.rawLink) &&
          carriesPastKillSwitch(server.protocol, server.rawLink),
    );
    if (!carries && ref.mounted) {
      // The core may have refused the check, and answer one asked later.
      final laterCheck = vpn.onLinkVerdicts.listen((_) => ref.invalidateSelf());
      ref.onDispose(laterCheck.cancel);
    }
    return carries;
  } on StoreFailure {
    return false;
  }
}

/// Whether the kill switch holds and downloads go on all the same, through the
/// server chosen for them.
@riverpod
bool windowsChosenServerCarries(Ref ref) =>
    ref.watch(windowsDownloadsOutProvider) == DownloadsOut.throughServers &&
    (ref.watch(chosenServerCarriesPastKillSwitchProvider).value ?? false);

/// Whether the app may download by itself.
@riverpod
bool windowsDownloadsAllowed(Ref ref) =>
    ref.watch(windowsAutomaticTrafficAllowedProvider) ||
    ref.watch(windowsChosenServerCarriesProvider);

/// Whether the kill switch refuses downloads: it holds, and the server chosen
/// for them does not carry them past it.
@riverpod
bool windowsDownloadsHeld(Ref ref) =>
    ref.watch(windowsKillSwitchHoldsProvider) &&
    !ref.watch(windowsChosenServerCarriesProvider);

/// [windowsDownloadsHeld] for a download somebody pressed for: where a server
/// was chosen that can carry it, a stopped service is started first.
Future<bool> windowsHoldsPressedDownload(ProviderContainer container) async {
  if (!container.read(windowsKillSwitchHoldsProvider)) return false;
  final killSwitch = container.read(windowsKillSwitchProvider);
  final isStopped = killSwitch.service == WindowsServicePresence.stopped;
  if (!isStopped && !container.read(windowsServiceCarriesRelaysProvider)) {
    return true;
  }
  // Riverpod pauses the stored choice under a provider nobody listens to.
  final watch = container.listen(
    chosenServerCarriesPastKillSwitchProvider,
    (_, _) {},
  );
  try {
    if (!await container.read(
      chosenServerCarriesPastKillSwitchProvider.future,
    )) {
      return true;
    }
    if (isStopped) {
      await container
          .read(windowsKillSwitchProvider.notifier)
          .startStoppedService();
    }
    return container.read(windowsDownloadsHeldProvider);
  } finally {
    watch.close();
  }
}

/// Runs [stop] each time the way that downloads take past a tunnel ends or
/// becomes another, for as long as [ref]'s provider lives.
void whenDownloadsChangeWay(Ref ref, void Function() stop) {
  final watch = ref.container.listen(windowsDownloadsOutProvider, (before, _) {
    if (before == DownloadsOut.freely ||
        before == DownloadsOut.throughServers) {
      stop();
    }
  });
  ref.onDispose(watch.close);
}

/// Runs [stop] each time [windowsTrafficPastTunnelAllowed] ends, for as long as
/// [ref]'s provider lives. The container listens: Riverpod pauses a provider's
/// own `ref.listen` while nothing listens to that provider.
void whenTrafficPastTunnelEnds(Ref ref, void Function() stop) {
  final watch = ref.container.listen(windowsTrafficPastTunnelAllowedProvider, (
    _,
    allowed,
  ) {
    if (!allowed) stop();
  });
  ref.onDispose(watch.close);
}

/// Completes once [WindowsKillSwitchState.known] is true.
Future<void> windowsKillSwitchKnown(Ref ref) async {
  final known = Completer<void>();
  final watch = ref.listen(windowsKillSwitchProvider, (_, state) {
    if (state.known && !known.isCompleted) known.complete();
  }, fireImmediately: true);
  await known.future;
  watch.close();
}

/// How often a switch that is on is checked: the plugin does not say that the
/// service stopped, and the Start menu's item then takes the block off without a
/// word to the app.
const _blockCheckInterval = Duration(seconds: 5);

/// Past the runner's own limits: only a filtering engine that hangs is given up.
const _blockAnswerLimit = Duration(seconds: 3);

/// The kill switch as event 601 reports it, or as Windows' filters show it
/// while the service is not running, and whether the service is there. The row and the dialog read this, never the request just sent.
class WindowsKillSwitchState {
  const WindowsKillSwitchState({
    this.service,
    this.on = false,
    this.localNetworks = false,
    this.error,
    this.awaitingKeep,
    this.trial,
    this.notKept = false,
    this.linkRelay = false,
    this.reported = false,
    this.startedWithoutReport = false,
  });

  final WindowsServicePresence? service;
  final bool on;
  final bool localNetworks;
  final String? error;
  final int? awaitingKeep;
  final int? trial;
  final bool notKept;

  /// Whether the service that reported can open relays past the switch.
  final bool linkRelay;

  /// A 601 has arrived, so the service is running whatever the service manager
  /// last said.
  final bool reported;

  /// Startup finished and the plugin held no 601, so a running service is not
  /// holding. A later 601 replaces this.
  final bool startedWithoutReport;

  bool get known =>
      reported ||
      startedWithoutReport ||
      service == WindowsServicePresence.absent ||
      service == WindowsServicePresence.stopped;

  bool get shown =>
      service == WindowsServicePresence.stopped ||
      service == WindowsServicePresence.running ||
      (service == WindowsServicePresence.absent && on);

  /// Waiting for the user to keep a turn-on the service is already holding.
  bool get awaitingKeepDecision => on && awaitingKeep != null && trial != null;

  @override
  bool operator ==(Object other) =>
      other is WindowsKillSwitchState &&
      other.service == service &&
      other.on == on &&
      other.localNetworks == localNetworks &&
      other.error == error &&
      other.awaitingKeep == awaitingKeep &&
      other.trial == trial &&
      other.notKept == notKept &&
      other.linkRelay == linkRelay &&
      other.reported == reported &&
      other.startedWithoutReport == startedWithoutReport;

  @override
  int get hashCode => Object.hash(
    service,
    on,
    localNetworks,
    error,
    awaitingKeep,
    trial,
    notKept,
    linkRelay,
    reported,
    startedWithoutReport,
  );
}

@Riverpod(keepAlive: true)
class WindowsKillSwitch extends _$WindowsKillSwitch {
  /// A turn-off the user asked for. The service's not-kept mark on the same
  /// moment is the deadline landing, not a revert the user has to be told
  /// about: they turned it off.
  var _turnedOffByUser = false;

  /// Bumped when a report proves the service is running, so a service-manager
  /// read that started earlier cannot put the row back to stopped over it.
  var _presenceGeneration = 0;

  /// The service-manager read in flight. A newer ask shares it and is read
  /// after this one, so the answer that lands is the latest.
  Future<void>? _presenceRead;

  /// A read was asked for while [_presenceRead] was in flight.
  var _presenceReadAgain = false;

  Timer? _blockCheck;

  /// Ends the wait for Windows' answer with no answer.
  void Function()? _giveUpAsking;

  @override
  WindowsKillSwitchState build() {
    if (ref.watch(portableDataDirectoryProvider) != null) {
      return const WindowsKillSwitchState(
        service: WindowsServicePresence.absent,
      );
    }
    ref.onDispose(() {
      _keepChecking(false);
      _giveUpAsking?.call();
    });
    final vpn = ref.watch(vpnServiceProvider);
    final subscription = vpn.onTrafficBlockChanged.listen(_applyReport);
    ref.onDispose(subscription.cancel);
    if (defaultTargetPlatform == TargetPlatform.windows) {
      // Startup can finish with no 601: the core did not start, the service
      // died while starting, or the pipe refused the client. The plugin then
      // holds no report, and the switch is not holding.
      // Read, not watch: a watch rebuilds when startup finishes, and that
      // return would replace a 601 already applied from the stream.
      ref
          .read(vpnInitializationProvider.future)
          .whenComplete(_noteStartupWithoutReport);
    }
    final current = vpn.trafficBlock;
    if (current != null) {
      final initial = _reportedState(current, notKept: false);
      _keepChecking(initial.on);
      if (current.notKept) {
        // The toast listener attaches after this build.
        Future<void>(() {
          if (ref.mounted && identical(state, initial)) _applyReport(current);
        });
      }
      return initial;
    }
    unawaited(refreshServicePresence());
    return const WindowsKillSwitchState();
  }

  /// Asks the service manager again. One read runs at a time. A read asked
  /// while one is in flight replaces its answer, and a report that lands
  /// during a read wins, because that report already showed the service
  /// running.
  Future<void> refreshServicePresence() {
    if (ref.read(portableDataDirectoryProvider) != null) return Future.value();
    final running = _presenceRead;
    if (running != null) {
      _presenceReadAgain = true;
      return running;
    }
    final run = _readPresenceUntilCurrent();
    _presenceRead = run;
    return run.whenComplete(() {
      if (identical(_presenceRead, run)) _presenceRead = null;
    });
  }

  Future<void> _readPresenceUntilCurrent() async {
    while (ref.mounted) {
      _presenceReadAgain = false;
      final generation = _presenceGeneration;
      final source = ref.read(windowsServicePresenceProvider);
      final value = await source.read();
      if (!ref.mounted) return;
      final serviceRuns = value == WindowsServicePresence.running;
      // A connect into a tunnel tells nothing of the block, and a service that
      // runs reports to every client that attaches.
      final asksWindows = !serviceRuns && !ref.read(connectedTunnelProvider);
      final holds = asksWindows ? await _askWindows(source) : null;
      if (!ref.mounted) return;
      if (_presenceReadAgain || generation != _presenceGeneration) {
        if (_presenceReadAgain) continue;
        return;
      }
      final on = holds ?? state.on;
      _keepChecking(on || !serviceRuns && holds == null);
      if (state.service != value || state.on != on) {
        state = WindowsKillSwitchState(
          service: value,
          on: on,
          localNetworks: state.localNetworks,
          error: state.error,
          awaitingKeep: state.awaitingKeep,
          trial: state.trial,
          notKept: state.notKept,
          linkRelay: state.linkRelay,
          reported: state.reported,
          startedWithoutReport: state.startedWithoutReport,
        );
      }
      if (_presenceReadAgain) continue;
      return;
    }
  }

  /// Null where Windows gives no answer in time, or this notifier ends first.
  Future<bool?> _askWindows(WindowsServicePresenceSource source) {
    final answer = Completer<bool?>();
    late final Timer limit;
    void settle(bool? holds) {
      if (answer.isCompleted) return;
      limit.cancel();
      answer.complete(holds);
    }

    limit = Timer(_blockAnswerLimit, () => settle(null));
    _giveUpAsking = () => settle(null);
    source.blockHolds().then(settle, onError: (_) => settle(null));
    return answer.future;
  }

  void _keepChecking(bool needed) {
    if (needed) {
      _blockCheck ??= Timer.periodic(
        _blockCheckInterval,
        (_) => refreshServicePresence(),
      );
    } else {
      _blockCheck?.cancel();
      _blockCheck = null;
    }
  }

  /// Starts a stopped service whose block still holds, for a download somebody
  /// pressed for: only a service that runs says what it can carry.
  Future<void> startStoppedService() async {
    if (!state.on || state.service != WindowsServicePresence.stopped) return;
    await ref.read(vpnServiceProvider).startServiceBehindBlock();
  }

  Future<TrafficBlockAnswer> turnOn() async {
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: true, keepWithinSeconds: killSwitchKeepSeconds);
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  Future<TrafficBlockAnswer> keep() async {
    final trial = state.trial;
    if (trial == null) return TrafficBlockAnswer.badRequest;
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: true, keepTrial: trial);
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  Future<TrafficBlockAnswer> turnOff() async {
    _turnedOffByUser = true;
    final answer = await ref
        .read(vpnServiceProvider)
        .setTrafficBlock(on: false);
    if (answer == TrafficBlockAnswer.noService) _serviceGone();
    return answer;
  }

  /// Waits for the read under way: until Windows has answered, nothing says that
  /// a block whose service is gone does not hold.
  Future<void> _noteStartupWithoutReport() async {
    try {
      await _presenceRead;
    } on Object catch (_) {
      // A read that fails says nothing, and startup has finished all the same.
    }
    if (!ref.mounted || state.reported || state.startedWithoutReport) return;
    final held = ref.read(vpnServiceProvider).trafficBlock;
    if (held != null) {
      _applyReport(held);
      return;
    }
    state = WindowsKillSwitchState(
      service: state.service,
      on: state.on,
      startedWithoutReport: true,
    );
  }

  void _applyReport(TrafficBlockReport report) {
    _presenceGeneration++;
    final notKept = report.notKept && !_turnedOffByUser;
    if (report.on) _turnedOffByUser = false;
    _keepChecking(report.on);
    state = _reportedState(report, notKept: notKept);
  }

  WindowsKillSwitchState _reportedState(
    TrafficBlockReport report, {
    required bool notKept,
  }) => WindowsKillSwitchState(
    service: WindowsServicePresence.running,
    on: report.on,
    localNetworks: report.localNetworks,
    error: report.error,
    awaitingKeep: report.awaitingKeep,
    trial: report.trial,
    notKept: notKept,
    linkRelay: report.linkRelay,
    reported: true,
  );

  /// The filters outlive the service, so the switch stays as it was until
  /// Windows answers.
  void _serviceGone() {
    _presenceGeneration++;
    _keepChecking(state.on);
    state = WindowsKillSwitchState(
      service: WindowsServicePresence.stopped,
      on: state.on,
      reported: true,
    );
  }
}
