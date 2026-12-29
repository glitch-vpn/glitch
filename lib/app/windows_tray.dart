// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/l10n/failure_text.dart';
import '../data/connect_cause.dart';
import '../core/l10n/proxy_session.dart';
import '../core/utils/untrusted_input.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import '../data/live_session.dart';
import '../data/vpn/service_resume.dart';
import '../data/vpn/windows_kill_switch.dart';
import '../features/home/application/connect_steps.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/application/link_lost.dart';
import '../features/home/application/live_node.dart';
import '../i18n/translations.g.dart';
import 'desktop_window.dart';
import 'quick_actions.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';
import 'windows_tray_settings.dart';

part 'windows_tray.g.dart';

// The same literal is in windows/runner/main.cpp and the plugin's
// glitch_vpn_core_plugin.cpp.
const elevatedConnectArgument = '--glitch-admin-elevated';

// The same literal is the argument of StartAppAfterUpdate in
// installer/inno/glitch_vpn.iss.
const afterUpdateArgument = '--after-update';

bool elevatedConnectLaunch(List<String> arguments) =>
    arguments.contains(elevatedConnectArgument);

bool afterUpdateLaunch(List<String> arguments) =>
    arguments.contains(afterUpdateArgument);

bool startsInWindowsTray(List<String> arguments) =>
    arguments.contains('--tray') &&
    !arguments.contains(elevatedConnectArgument) &&
    arguments.every((argument) => argument.startsWith('-'));

enum WindowsTrayIcon { disconnected, connecting, connected, error }

typedef TrayConnection =
    ({
      ConnectionPhase phase,
      bool reconnecting,
      String? server,
      int? poolSize,
      bool hasServers,
    });

typedef TrayMenu =
    ({
      WindowsTrayIcon icon,
      String status,
      String? killSwitchHolds,
      String tooltip,
      String action,
      bool actionEnabled,
      bool actionDisconnects,
      String showWindow,
      String quit,
      String? serverLine,

      /// Why there is no VPN, under the status.
      String? cause,

      /// The cause's button.
      ConnectStep? step,
    });

/// What the Shell's `szTip` holds before its closing NUL, in UTF-16 units.
const maximumTrayTooltip = 127;

/// [mode] is the one the session's words take and [proxyPort] the running
/// proxy's. A running proxy's status is its mode and address, with the server's
/// bare name under it in `serverLine` (K49).
TrayMenu trayMenu(
  TrayConnection connection,
  Translations translations, {
  ConnectCause? cause,
  ConnectSteps steps = const {},
  ConnectStep? serverStep,
  bool holdsTraffic = false,
  bool tunnelGone = false,
  ConnectionMode mode = ConnectionMode.vpn,
  int? proxyPort,
}) {
  final words = translations.tray;
  final poolSize = connection.poolSize;
  final server =
      connection.server ??
      (poolSize != null
          ? translations.connectionInfo.live.balancing(n: poolSize)
          : translations.serverSelection.auto.title);
  final phase = connection.phase;
  final isProxy = mode != ConnectionMode.vpn;
  final running =
      isProxy
          ? proxySessionLine(
            translations,
            mode: mode,
            port: proxyPort,
            notification: false,
          )
          : words.status.connected(server: server);
  final (icon, status, disconnects, enabled) = switch (phase) {
    ConnectionPhase.connecting when tunnelGone => (
      WindowsTrayIcon.connecting,
      translations.connectionInfo.state.tunnelGone,
      true,
      true,
    ),
    ConnectionPhase.connected when cause is NoNetwork => (
      WindowsTrayIcon.connecting,
      translations.home.status.waitingForNetwork,
      true,
      true,
    ),
    ConnectionPhase.connected ||
    ConnectionPhase.connecting when connection.reconnecting => (
      WindowsTrayIcon.connecting,
      translations.connectionInfo.state.reconnecting,
      true,
      true,
    ),
    ConnectionPhase.connected => (
      WindowsTrayIcon.connected,
      running,
      true,
      true,
    ),
    ConnectionPhase.switching => (
      WindowsTrayIcon.connected,
      words.status.switching(server: server),
      true,
      true,
    ),
    ConnectionPhase.disconnecting => (
      WindowsTrayIcon.connected,
      running,
      false,
      connection.hasServers,
    ),
    ConnectionPhase.connecting => (
      WindowsTrayIcon.connecting,
      words.status.connecting(server: server),
      true,
      true,
    ),
    ConnectionPhase.error => (
      WindowsTrayIcon.error,
      words.status.failed,
      false,
      connection.hasServers,
    ),
    ConnectionPhase.disconnected => (
      WindowsTrayIcon.disconnected,
      isProxy ? proxyNotRunning(translations, mode) : words.status.notConnected,
      false,
      connection.hasServers,
    ),
  };
  final killSwitchLine =
      holdsTraffic ? translations.home.killSwitchHolds : null;
  final serverLine = isProxy && status == running ? server : null;
  final causeLine = cause?.localized(translations);
  final tooltip = words.tooltip(status: status);
  return (
    icon: icon,
    status: status,
    killSwitchHolds: killSwitchLine,
    serverLine: serverLine,
    cause: causeLine,
    step: switch (cause) {
      FailedConnect(step: ConnectStep.changeServer) => serverStep,
      FailedConnect(:final step?)
          when !step.leavesHome || steps.containsKey(step) =>
        step,
      _ => null,
    },
    tooltip: [
      tooltip,
      if (causeLine != null) causeLine,
      if (serverLine != null)
        clippedToLength(
          serverLine,
          maximum: maximumTrayTooltip - tooltip.length - 1,
        ),
      if (killSwitchLine != null) killSwitchLine,
    ].join('\n'),
    action: disconnects ? words.disconnect : words.connect,
    actionEnabled: enabled,
    actionDisconnects: disconnects,
    showWindow: words.showWindow,
    quit: words.quit,
  );
}

@riverpod
TrayConnection trayConnection(Ref ref) {
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final home = ref.watch(homeControllerProvider);
  final selected = selectionIn(groups, home);
  final node = liveNode(
    live:
        ref.watch(endingConnectionProvider) ??
        ref.watch(displayedLiveConnectionProvider),
    selectedProvider: selected.provider,
    selectedServer: selected.server,
    balancerSelected: home.balanced,
  );
  final name = node?.name;
  return (
    phase: ref.watch(statusPhaseProvider),
    reconnecting: ref.watch(linkLostProvider),
    server:
        name == null
            ? null
            : clampedForDisplay(name, maximum: maximumServerNameLine),
    poolSize: node?.poolSize,
    hasServers: anyServers(groups),
  );
}

@Riverpod(keepAlive: true)
Future<bool> windowsTray(Ref ref) async {
  final tray = _WindowsTray(ref);
  ref.onDispose(tray.dispose);
  return tray.start();
}

/// Hiding never enters the exit lifecycle that stops the tunnel and hotspot.
class WindowsCloseRequests {
  WindowsCloseRequests({
    required this.shouldHide,
    required this.hide,
    required this.notify,
    required this.stopTunnel,
    required this.exit,
  });

  final Future<bool> Function() shouldHide;
  final Future<void> Function() hide;
  final Future<void> Function() notify;
  final Future<void> Function() stopTunnel;
  final Future<void> Function() exit;

  Future<void>? _closing;
  Future<void>? _stopping;
  Future<void>? _quitting;
  bool get quitting => _stopping != null;

  Future<void> close() =>
      _quitting ??
      _stopping ??
      (_closing ??= _close().whenComplete(() => _closing = null));

  Future<void> _close() async {
    if (!await shouldHide()) {
      await quit();
      return;
    }
    if (quitting) return;
    await hide();
    if (!quitting) await notify();
  }

  Future<void> quit() => _quitting ??= _quit();

  Future<void> prepareExit() => _stopping ??= Future.sync(stopTunnel);

  Future<void> _quit() async {
    try {
      await prepareExit();
    } finally {
      await exit();
    }
  }
}

class FirstTrayCloseNotice {
  FirstTrayCloseNotice({
    required this.wasNotified,
    required this.show,
    required this.markNotified,
  });

  final Future<bool> Function() wasNotified;
  final Future<bool> Function() show;
  final Future<void> Function() markNotified;

  bool _notified = false;

  Future<void> afterHide() async {
    if (_notified || await wasNotified()) return;
    if (await show()) {
      _notified = true;
      await markNotified();
    }
  }
}

class _WindowsTray {
  _WindowsTray(this._ref);

  final Ref _ref;
  AppLifecycleListener? _exitListener;
  StreamSubscription<AppLocale>? _language;
  TrayMenu? _lastMenu;
  bool _hasIcon = false;

  late final _notice = FirstTrayCloseNotice(
    wasNotified:
        () async =>
            (await _ref.read(
              windowsTrayPreferencesProvider.future,
            )).firstCloseNotified,
    show: () {
      final words = t.tray.firstClose;
      return _showNotice(
        title: words.title,
        body: words.body,
        aboutConnection: false,
      );
    },
    markNotified:
        () => windowsTrayChannel.invokeMethod<void>(
          'setFirstCloseNotified',
          true,
        ),
  );

  var _windowsWasPointed = false;
  var _proxyWasLost = false;

  /// Whether a press on the latest notice leads to Home. Any other brings the
  /// window back as it was.
  var _noticeAboutConnection = false;

  /// With [connects] a press on the notice connects instead of opening the
  /// window.
  Future<bool> _showNotice({
    required String title,
    required String body,
    bool aboutConnection = true,
    bool tunnelGone = false,
    bool connects = false,
  }) async {
    _noticeAboutConnection = aboutConnection;
    return await windowsTrayChannel.invokeMethod<bool>('showNotice', {
          'title': title,
          'body': body,
          'connects': connects,
          if (tunnelGone) 'tunnelGone': true,
        }) ??
        false;
  }

  /// A sign-in that does not connect leaves the kill switch blocking the
  /// internet with no window to say why. The launch is one per sign-in, so is
  /// the notice.
  Future<void> _noticeKillSwitchAtSignIn() async {
    if (!_ref.mounted) return;
    await windowsKillSwitchKnown(_ref);
    if (!_ref.mounted || _ref.read(appOnScreenProvider)()) return;
    if (!_ref.read(windowsKillSwitchHoldsProvider)) return;
    await _showNotice(
      title: t.tray.signInKillSwitch,
      body: t.tray.connect,
      connects: true,
    );
  }

  /// The press on the sign-in notice. A choice of server not yet made is made
  /// in the window.
  Future<void> _connectFromNotice() async {
    await _ref.read(homeControllerProvider.notifier).selectionRestored;
    // Read after the wait: the tray's Connect ends a connect begun meanwhile.
    final phase = _ref.read(trayConnectionProvider).phase;
    if (phase != ConnectionPhase.disconnected &&
        phase != ConnectionPhase.error) {
      return;
    }
    if (_ref.read(homeControllerProvider).selection == null) {
      await revealDesktopWindow();
      return;
    }
    await _connect();
  }

  /// A sign-in launch opens no window, so only the tray can say why the VPN
  /// is off.
  Future<void> _noticeNeedsAdministrator() async {
    if (!_ref.mounted || _ref.read(appOnScreenProvider)()) return;
    await _showNotice(title: '', body: t.tray.signInNeedsAdministrator);
  }

  void _onTunnelGone(bool gone) {
    _refresh();
    if (gone) {
      if (_ref.read(serviceResumeProvider) == ServiceResumeState.notBack ||
          _ref.read(appOnScreenProvider)()) {
        return;
      }
      unawaited(
        _reportErrors(
          () => _showNotice(
            title: t.appName,
            body: t.connectionInfo.state.tunnelGone,
            tunnelGone: true,
          ),
        ),
      );
    } else {
      unawaited(
        _reportErrors(
          () => windowsTrayChannel.invokeMethod<void>('dismissTunnelNotice'),
        ),
      );
    }
  }

  /// A window out of sight shows nobody that a session ended unasked.
  void _noticeUnseenEnd(String body, {String? title}) {
    if (_ref.read(appOnScreenProvider)()) return;
    unawaited(
      _reportErrors(
        () => _showNotice(title: title ?? t.tray.status.failed, body: body),
      ),
    );
  }

  /// Once the phase has told whether a System proxy session went with it, which
  /// has a notice of its own.
  void _noticeUnseenFailure(FailedConnect cause) => scheduleMicrotask(() {
    if (!_ref.mounted || _proxyWasLost) return;
    _noticeUnseenEnd(t.tray.status.failed, title: cause.localized(t));
  });

  /// A System proxy session that ends unasked sends every program direct at
  /// once.
  void _noticeProxyLost(ConnectionPhase phase) {
    switch (phase) {
      case ConnectionPhase.connected:
        _windowsWasPointed =
            _ref.read(runningProxyProvider)?.mode == ConnectionMode.systemProxy;
      case ConnectionPhase.disconnected || ConnectionPhase.error:
        final wasAsked =
            phase == ConnectionPhase.disconnected &&
            _ref.read(vpnServiceProvider).systemProxyEndAsked;
        final lost = _windowsWasPointed && !wasAsked;
        _windowsWasPointed = false;
        _proxyWasLost = lost;
        if (lost) _noticeUnseenEnd(t.proxy.systemNotRunning);
      case ConnectionPhase.connecting ||
          ConnectionPhase.disconnecting ||
          ConnectionPhase.switching:
        break;
    }
  }

  var _windowsSessionEnding = false;
  Future<void>? _sessionStop;

  late final _close = WindowsCloseRequests(
    shouldHide: () async {
      if (!_hasIcon) return false;
      try {
        return (await _ref.read(
          windowsTrayPreferencesProvider.future,
        )).minimizeOnClose;
      } on Object {
        return defaultWindowsTraySettings.minimizeOnClose;
      }
    },
    hide: hideWindow,
    notify: _notice.afterHide,
    stopTunnel: () {
      _endResume();
      return _ref
          .read(vpnServiceProvider)
          .stopForQuit(_ref.read(vpnInitializationProvider.future));
    },
    exit: () => windowsTrayChannel.invokeMethod<void>('finishQuit'),
  );

  void _endResume() =>
      unawaited(_ref.read(serviceResumeProvider.notifier).end());

  Future<bool> start() async {
    windowsTrayChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'windowClose':
          await _reportErrors(_close.close);
        case 'quit':
          await _reportErrors(_close.quit);
        case 'endSession':
          _windowsSessionEnding = true;
          await WidgetsBinding.instance.handleRequestAppExit();
        case 'connect':
          await _reportErrors(_connect);
        case 'disconnect':
          await _reportErrors(_disconnect);
        case 'noticeConnect':
          await _reportErrors(_connectFromNotice);
        case 'noticeOpened':
          if (_noticeAboutConnection) {
            _ref
                .read(shellControllerProvider.notifier)
                .select(ShellDestination.home);
          }
        case 'step':
          // The menu was drawn for the failure of when it was opened.
          if (call.arguments == _lastMenu?.step?.name) {
            _ref.read(connectStepRequestsProvider.notifier).ask();
          }
      }
    });
    _exitListener = AppLifecycleListener(
      onExitRequested: () async {
        if (_windowsSessionEnding) {
          _endResume();
          _sessionStop ??= _ref
              .read(vpnServiceProvider)
              .stopForEndSession(_ref.read(vpnInitializationProvider.future));
          await _reportErrors(() => _sessionStop!);
        } else {
          await _reportErrors(_close.prepareExit);
        }
        return AppExitResponse.exit;
      },
    );
    await _reportErrors(() async {
      await windowsTrayChannel.invokeMethod<void>('listenForWindowClose');
      _language = LocaleSettings.getLocaleStream().listen((_) => _refresh());
      _ref.listen(trayConnectionProvider, (_, _) => _refresh());
      _ref.listen(tunnelGoneProvider, (previous, gone) {
        if (gone || previous == true) _onTunnelGone(gone);
      }, fireImmediately: true);
      _ref.listen(serverGroupsProvider(), weak: true, (_, _) {
        if (_ref.read(connectCauseProvider) case FailedConnect(
          step: ConnectStep.changeServer,
        )) {
          _refresh();
        }
      });
      _ref.listen(
        connectionPhaseProvider,
        (_, phase) => _noticeProxyLost(phase),
      );
      _ref.listen(runningProxyProvider, (_, proxy) {
        if (proxy?.mode == ConnectionMode.proxy) _windowsWasPointed = false;
        _refresh();
      });
      _ref.listen(connectCauseProvider, (_, _) => _refresh());
      _ref.listen(serverRecoveryUpdateProvider, (_, _) => _refresh());
      _ref.listen(standingConnectFailureProvider, (previous, failure) {
        if (previous == null && failure != null) {
          _noticeUnseenFailure(FailedConnect(failure));
        }
      });
      _ref.listen(windowsKillSwitchHoldsProvider, (_, _) => _refresh());
      _ref.listen(statusModeProvider, (_, _) => _refresh());
      await _publish();
      unawaited(
        _ref
            .read(launchNeedsAdministratorProvider)
            .future
            .then((_) => _reportErrors(_noticeNeedsAdministrator)),
      );
      unawaited(
        _ref
            .read(launchSignedInUnconnectedProvider)
            .future
            .then((_) => _reportErrors(_noticeKillSwitchAtSignIn)),
      );
    });
    return _hasIcon;
  }

  void dispose() {
    _exitListener?.dispose();
    windowsTrayChannel.setMethodCallHandler(null);
    unawaited(_language?.cancel());
  }

  void _refresh() => unawaited(_reportErrors(_publish));

  Future<void> _publish() async {
    final cause = _ref.read(connectCauseProvider);
    final holdsTraffic = _ref.read(windowsKillSwitchHoldsProvider);
    final recoveryUpdate = _ref.read(serverRecoveryUpdateProvider);
    final menu = trayMenu(
      _ref.read(trayConnectionProvider),
      t,
      cause: cause,
      steps: _ref.read(connectStepsProvider),
      serverStep:
          cause is FailedConnect && cause.step == ConnectStep.changeServer
              ? serverRecovery(
                _ref.read(serverGroupsProvider()).value ?? const [],
                refreshedServerId:
                    recoveryUpdate?.loading == false
                        ? recoveryUpdate?.serverId
                        : null,
              ).step
              : null,
      holdsTraffic: holdsTraffic,
      tunnelGone: _ref.read(tunnelGoneProvider),
      mode: _ref.read(statusModeProvider),
      proxyPort: _ref.read(runningProxyProvider)?.port,
    );
    if (_hasIcon && _lastMenu == menu) return;
    _lastMenu = menu;
    _hasIcon =
        await windowsTrayChannel.invokeMethod<bool>('update', {
          'icon': menu.icon.name,
          'status': menu.status,
          'killSwitchHolds': menu.killSwitchHolds,
          'tooltip': menu.tooltip,
          'action': menu.action,
          'actionEnabled': menu.actionEnabled,
          'actionDisconnects': menu.actionDisconnects,
          'showWindow': menu.showWindow,
          'quit': menu.quit,
          'serverLine': menu.serverLine,
          'cause': menu.cause,
          'step': menu.step?.name,
          'stepLabel': menu.step?.localized(t),
        }) ??
        false;
  }

  Future<void> _connect() async {
    if (_close.quitting) return;
    final connection = _ref.read(trayConnectionProvider);
    if (connection.phase == ConnectionPhase.connecting ||
        connection.phase == ConnectionPhase.switching) {
      await _disconnect();
      return;
    }
    if (!connection.hasServers ||
        (connection.phase != ConnectionPhase.disconnected &&
            connection.phase != ConnectionPhase.disconnecting &&
            connection.phase != ConnectionPhase.error)) {
      return;
    }
    await _ref.read(homeControllerProvider.notifier).connect();
  }

  Future<void> _disconnect() async {
    if (_close.quitting) return;
    final phase = _ref.read(connectionPhaseProvider);
    if (phase == ConnectionPhase.connected ||
        phase == ConnectionPhase.connecting ||
        phase == ConnectionPhase.switching) {
      await _ref.read(homeControllerProvider.notifier).disconnect();
    }
  }
}

Future<void> _reportErrors(Future<void> Function() action) async {
  try {
    await action();
  } on Object catch (error) {
    debugPrint('Windows tray action failed: ${error.runtimeType}');
  }
}
