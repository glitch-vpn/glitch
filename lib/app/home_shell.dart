// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/connect_cause.dart';
import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/failure_reporter.dart';
import '../core/ui/glitch_toast.dart';
import '../core/ui/subscription_status_bar.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import '../data/live_session.dart';
import '../data/vpn/autostart_permissions.dart';
import '../data/vpn/session_geo.dart' show GeoWarning;
import '../data/vpn/system_proxy_session.dart';
import '../data/vpn/vpn_service.dart'
    show EngineRefused, ProxyPortInUse, SystemProxyRefused;
import '../features/connection_info/application/connection_info.dart';
import '../features/connection_info/presentation/connection_info_page.dart';
import '../features/connection_info/presentation/tablet_info.dart';
import '../features/connection_info/presentation/tv/tv_info_links.dart';
import '../features/connection_info/presentation/tv/tv_info_main.dart';
import '../features/diagnostics/presentation/diagnostics_panel.dart';
import '../features/diagnostics/presentation/tv/tv_diagnostics_screen.dart';
import '../features/home/application/connect_steps.dart';
import '../features/home/application/empty_subscription.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/application/live_node.dart';
import '../features/home/application/subscription_status.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/home/presentation/arrived_servers_listener.dart';
import '../features/home/presentation/connect_press.dart';
import '../features/home/presentation/home_cause.dart';
import '../features/home/presentation/home_play_button.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/permission_flow.dart';
import '../features/home/presentation/stopped_tunnel_notice.dart';
import '../features/home/presentation/taken_tunnel_notice.dart';
import '../features/home/presentation/play_home.dart';
import '../features/home/presentation/provider_list_place.dart';
import '../features/home/presentation/provider_servers.dart' show isNarrowPhone;
import '../features/home/presentation/subscription_status_host.dart';
import '../features/home/presentation/tablet/tablet_home.dart';
import '../features/home/presentation/tv/tv_add_config.dart';
import '../features/home/presentation/tv/tv_home.dart';
import '../features/hotspot/presentation/hotspot_screen.dart';
import '../features/notifications/application/notices.dart';
import '../features/notifications/presentation/notice_toast.dart';
import '../features/notifications/presentation/notice_toast_listener.dart';
import '../features/notifications/presentation/notification_centre.dart';
import '../features/settings/application/settings_section.dart';
import '../features/settings/presentation/routing_changes.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/tablet_settings.dart';
import '../features/settings/presentation/tv/tv_settings_screen.dart';
import '../features/settings/presentation/tv/tv_settings_sections.dart';
import '../i18n/translations.g.dart';
import 'app_update_listener.dart';
import 'app_update_window.dart';
import 'desktop_window.dart';
import 'home_style.dart';
import 'incoming_link_router.dart';
import 'launcher_disguise.dart';
import 'play_home.dart';
import 'qr_scanner_panel.dart';
import 'quick_actions.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';
import 'route_observer.dart';
import 'shell/glitch_shell.dart';
import 'shell/hotspot_destination.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';
import 'shell/tablet_shell.dart';
import 'shell/tv_shell.dart';
import 'tapped_notice_listener.dart';
import 'tv_settings_notifications.dart';

const _sessionGeoTopic = 'session geo';

class HomeShell extends ConsumerWidget {
  const HomeShell({this.animate = true, super.key});

  /// False holds Connect's motion still.
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppUpdateListener(
    child: TappedNoticeListener(
      onTapped: (noticeId) => _openTappedNotice(context, ref, noticeId),
      child: NoticeToastListener(
        onTapped: (noticeId) => _openTappedNotice(context, ref, noticeId),
        refusalTold:
            (providerId) async =>
                await ref
                    .read(openAddConfigProvider)
                    .flow
                    ?.tellsTriesOf(providerId) ??
                false,
        child: HeldRoutingListener(
          routeObserver: ref.watch(appRouteObserverProvider),
          child: TakenTunnelNotice(
            child: StoppedTunnelNotice(
              child: ArrivedServersListener(child: _shell(context, ref)),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _shell(BuildContext context, WidgetRef ref) {
    final shell = ref.watch(shellControllerProvider);
    final controller = ref.read(shellControllerProvider.notifier);
    final desktopScope = context.shellMode.isDesktopScope;
    const disguise = LauncherDisguise();

    ref.listen(connectStepRequestsProvider, (_, _) {
      final cause = ref.read(connectCauseProvider);
      if (cause is! FailedConnect) return;
      controller.select(ShellDestination.home);
      connectCauseAction(
        cause,
        context,
        ref,
        serversOnPage: false,
      )?.onPressed();
    });

    void dismissUpdate(int id, {required bool includeEntries}) {
      final toasts = GlitchToastMessenger.maybeOf(context);
      toasts?.dismissTopic(updateFailureTopic(id));
      if (includeEntries) toasts?.dismissTopic(updateEntriesTopic(id));
    }

    // A retry can finish without changing the row, or in another process.
    ref.listen(fetchingSubscriptionsProvider, (previous, trying) {
      for (final id in previous ?? const <int>{}) {
        if (trying.contains(id)) continue;
        final answer = ref.read(refreshSchedulerProvider).lastAnswer(id);
        if (answer != null && answer.failure == null) {
          dismissUpdate(id, includeEntries: true);
        }
      }
    });
    ref.listen(subscriptionsProvider, (previous, next) {
      final before = previous?.value;
      final rows = next.value;
      if (before == null || rows == null) return;
      for (final entry in before.entries) {
        final row = rows[entry.key];
        if (row == null ||
            (row.state == SubscriptionState.ok ||
                    row.state == SubscriptionState.paymentRequired) &&
                (entry.value.state != row.state ||
                    entry.value.lastSuccessAt != row.lastSuccessAt)) {
          // This write can be the success that brought the unreadable entries.
          dismissUpdate(entry.key, includeEntries: row == null);
        }
      }
    });

    // Home says why a connect failed. Anywhere else a toast does.
    ref.listen(standingConnectFailureProvider, (_, standing) {
      if (standing == null ||
          ref.read(shellControllerProvider).destination ==
              ShellDestination.home) {
        return;
      }
      toastStandingFailure(context, standing);
    });

    // A tile or shortcut press that needs Android's consent opened the app to
    // connect, or a launch lacked it: the disclosure and Android's question are
    // Home's own.
    ref.listen(quickConnectRequestsProvider, (_, next) {
      if (next.hasValue) unawaited(connectAsAskedByQuickAction(context, ref));
    });

    // A press decides in its own tap whether the consent is there.
    ref.listen(vpnConsentProvider, (_, _) {});

    ref.listen(
      preferencesProvider.select(
        (preferences) => preferences.value?.connectionMode,
      ),
      (previous, chosen) {
        if (previous == null || chosen == null || previous == chosen) return;
        applyChosenMode(context, ref, chosen);
      },
    );

    // The notifications' rationale stands at the first Connected, once the
    // tunnel is there to notify about.
    ref.listen(connectionPhaseProvider, (previous, next) {
      if (next == ConnectionPhase.connected &&
          previous != ConnectionPhase.connected) {
        // A change refused over a session goes back to Connected as well, and
        // why it did not take hold is still true there.
        if (previous != ConnectionPhase.switching) {
          dismissEndedConnectFailures(context);
        }
        unawaited(offerNotificationRationale(context, ref));
      }
    });

    // The core refuses a start after the connect has returned Ok, and ends a
    // session with nothing asked, so no connect result carries it. Only the
    // kind is logged: `debugPrint` survives a release build and the detail can
    // quote a link or an address.
    ref.listen(engineRefusalsProvider, (_, next) {
      final refusal = next.value;
      if (refusal == null) return;
      final kind = switch (refusal) {
        EngineRefused(:final kind) => kind.name,
        ProxyPortInUse() => 'proxy port in use',
        SystemProxyRefused() => systemProxyRefusedReason,
      };
      debugPrint('Engine error: $kind');
    });

    // What a session lacks of its geo rules is toasted from the shell, which
    // outlives the home body the connect was pressed on, and goes once a session
    // lacks nothing.
    ref.listen(sessionGeoWarningProvider, (_, raised) {
      final toasts = GlitchToastMessenger.maybeOf(context)
        ?..dismissTopic(_sessionGeoTopic);
      if (raised == null) return;
      toasts?.show(
        type: GlitchToastType.warning,
        topic: _sessionGeoTopic,
        message: switch (raised.warning) {
          GeoWarning.sitesGoDirect =>
            ref.read(activeConnectionProvider).proxy == null
                ? context.t.geo.sitesBypassVpn
                : context.t.geo.sitesBypassProxy,
          GeoWarning.notEnoughStorage =>
            context.t.connectFailure.notEnoughStorage,
          GeoWarning.filesDamaged => context.t.geo.filesDamaged,
          GeoWarning.preparationFailed => context.t.geo.prepFailed,
        },
      );
    });

    final hotspotShown = ref.watch(hotspotShownProvider);
    final destinations = ShellDestination.of(
      context.shellMode,
      hotspotShown: hotspotShown,
    );
    final destination =
        destinations.contains(shell.destination)
            ? shell.destination
            : ShellDestination.home;

    final playLayout =
        ref.watch(homeStyleProvider) == HomeStyle.list
            ? PlayHomeLayout.of(context)
            : null;
    // On a narrow phone Play would float over the words of an empty
    // subscription with nothing to connect (LM46), or to stop.
    final playsInBar =
        (playLayout?.playsInBottomBar ?? false) &&
        !(isNarrowPhone(context) &&
            !watchSessionLive(ref) &&
            ref.watch(
              serverGroupsProvider().select(
                (groups) =>
                    emptySubscriptionOfHome(groups.value ?? const []) != null,
              ),
            ));

    // Simple draws the bar on its two destinations, once a subscription exists;
    // advanced replaces it with tables, and the phone puts it under the server.
    final statusBar =
        context.shellMode == ShellMode.desktopSimple &&
                ref.watch(
                      statusBarSubscriptionProvider(beforeNodeIsNamed: true),
                    ) !=
                    null
            ? SubscriptionStatusHost(
              mode: context.shellMode,
              underProviderHead:
                  playLayout != null && destination == ShellDestination.home,
            )
            : null;

    // Held over the pages of Home, of which a tablet's turn draws another.
    if (destination == ShellDestination.home) {
      ref.watch(providerListPlaceProvider);
    }

    if (context.shellMode.isTelevision) {
      final unread = ref.watch(hasUnreadNoticeProvider);
      return TvShell(
        destinations: destinations,
        selected: destination,
        onSelected: controller.select,
        unreadNotifications: unread,
        home: TvHome(
          destinations: destinations,
          selected: destination,
          onSelected: controller.select,
          onAddConfig: () => pushTvAddConfig(context, ref),
          animate: animate,
          unreadNotifications: unread,
        ),
        lead: switch (destination) {
          ShellDestination.settings => TvSettingsSections(
            unreadNotifications: unread,
          ),
          ShellDestination.info => const TvInfoLinks(),
          ShellDestination.home || ShellDestination.hotspot => null,
        },
        body: _body(context, ref, destination, disguise, playLayout: null),
      );
    }

    if (context.shellMode == ShellMode.tablet) {
      return TabletShell(
        destinations: destinations,
        selected: destination,
        onSelected: controller.select,
        onAdd: () => showAddConfig(context, ref),
        onScanQr: () => showQrScanner(context, ref),
        onNotifications: () => _openNotices(context, ref),
        unreadNotifications: ref.watch(hasUnreadNoticeProvider),
        page: switch (destination) {
          ShellDestination.home => TabletHome(
            animate: animate,
            onAddConfig: () => showAddConfig(context, ref),
          ),
          ShellDestination.settings => TabletPage(
            lead: const TabletSettingsSections(),
            main: TabletSettingsDetail(
              readLauncherIdentity: disguise.supported ? disguise.read : null,
              selectLauncherIdentity:
                  disguise.supported ? disguise.select : null,
              onCollectDiagnostics: () => showDiagnosticsPanel(context),
              onReceiveFromTv: () => showReceiveFromTv(context),
            ),
          ),
          ShellDestination.info => TabletPage(
            lead: TabletInfoLead(selection: _connectionSelection(ref)),
            main: const TabletInfoMain(),
          ),
          ShellDestination.hotspot => const SizedBox.shrink(),
        },
      );
    }

    return GlitchShell(
      selected: destination,
      play: playsInBar ? const HomePlayButton() : null,
      fullWidthBody:
          (playLayout?.playsInBottomBar ?? false) &&
          destination == ShellDestination.home,
      homeFillsItsPlace: playLayout == PlayHomeLayout.desktop,
      statusBar: statusBar,
      hotspotShown: hotspotShown,
      statusBarHeight:
          SubscriptionStatusBar.height * context.tokens.metrics.scale,
      onSelected: (next) {
        if (!context.shellMode.isTelevision &&
            next == ShellDestination.settings &&
            next != destination) {
          ref.read(requestedSettingsSectionProvider.notifier).request(null);
        }
        controller.select(next);
      },
      onToggleTheme: () async {
        final report = repositoryFailureReporter(context);
        report(await controller.toggleTheme());
      },
      onAdd: () => showAddConfig(context, ref),
      onScanQr: () => showQrScanner(context, ref),
      onNotifications: () => _openNotices(context, ref),
      unreadNotifications: ref.watch(hasUnreadNoticeProvider),
      onDragWindow: desktopScope ? startWindowDrag : null,
      onMinimize: desktopScope ? minimizeWindow : null,
      onClose: desktopScope ? closeWindow : null,
      body: _body(context, ref, destination, disguise, playLayout: playLayout),
    );
  }

  void _openNotices(BuildContext context, WidgetRef ref) => unawaited(
    showNotificationCentre(
      context,
      ref,
      onSettings: () => _openNotificationSettings(ref),
      onUpdate: (entry) => _openNoticeUpdate(context, ref, entry),
    ),
  );

  void _openTappedNotice(BuildContext context, WidgetRef ref, int noticeId) =>
      unawaited(
        openTappedNotice(
          context,
          ref,
          noticeId,
          isInUse: () => isTransferInUse(ref),
          onSettings: () => _openNotificationSettings(ref),
          onUpdate: (entry) => _openNoticeUpdate(context, ref, entry),
        ),
      );

  void _openNotificationSettings(WidgetRef ref) {
    ref
        .read(requestedSettingsSectionProvider.notifier)
        .request(SettingsSection.notifications);
    ref
        .read(shellControllerProvider.notifier)
        .select(ShellDestination.settings);
  }

  void _openNoticeUpdate(
    BuildContext context,
    WidgetRef ref,
    NoticeEntry entry,
  ) {
    if (entry.version case final version?) {
      unawaited(
        showAppUpdateWindowForNotice(
          context,
          ref,
          version: version,
          security: entry.security,
          storedNotes: entry.releaseNotes,
        ),
      );
    }
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    ShellDestination destination,
    LauncherDisguise disguise, {
    required PlayHomeLayout? playLayout,
  }) => switch (destination) {
    ShellDestination.home =>
      playLayout == null
          ? HomeScreen(animate: animate)
          : PlayHome(layout: playLayout),
    ShellDestination.settings =>
      context.shellMode.isTelevision
          ? TvSettingsScreen(
            onCollectDiagnostics: () => pushTvDiagnostics(context),
            notificationCentre: tvSettingsNotifications(),
          )
          : SettingsScreen(
            readLauncherIdentity: disguise.supported ? disguise.read : null,
            selectLauncherIdentity: disguise.supported ? disguise.select : null,
            onCollectDiagnostics: () => showDiagnosticsPanel(context),
            onReceiveFromTv: () => showReceiveFromTv(context),
          ),
    ShellDestination.info =>
      context.shellMode.isTelevision
          ? TvInfoMain(selection: _connectionSelection(ref))
          : ConnectionInfoPage(selection: _connectionSelection(ref)),
    ShellDestination.hotspot => const HotspotScreen(),
  };
}

/// What the home has selected, which names the node on the Info destination
/// until the core's first report. Read here, since a feature never imports
/// another.
ConnectionSelection _connectionSelection(WidgetRef ref) {
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final home = ref.watch(homeControllerProvider);
  final (:provider, :server) = selectionIn(groups, home);
  return ConnectionSelection(
    provider: provider,
    server: server,
    balancerSelected: home.balanced,
  );
}
