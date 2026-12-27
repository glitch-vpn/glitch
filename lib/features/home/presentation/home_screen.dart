// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/connect_look_provider.dart';
import '../../../app/reduce_motion.dart';
import '../../../app/shell/play_bar.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/cause_notice.dart';
import '../../../core/ui/connect_look.dart';
import '../../../core/ui/connect_looks/mascot_look.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../data/connect_cause.dart';
import '../../../core/format/units.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/glitch_tap_reach.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../core/ui/selection_server_button.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/live_session.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import '../../../data/server_choice.dart';
import '../application/subscription_status.dart';
import 'add_config_panel.dart';
import 'advanced_home.dart';
import 'connect_press.dart';
import 'empty_subscription_layout.dart';
import 'empty_subscription_row.dart';
import 'home_cause.dart';
import 'home_connect.dart';
import 'home_status_line.dart';
import 'no_servers_notice.dart';
import 'phone_home_layout.dart';
import 'server_selection_panel.dart';
import 'subscription_status_host.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({this.animate = true, super.key});

  /// False holds Connect's motion still.
  final bool animate;

  /// The phone's status line, or null when the subscription has nothing for it
  /// to say, so no room is held under the select button.
  Widget? _phoneStatusBar(BuildContext context, WidgetRef ref) {
    final subscription = watchStatusSubscription(ref, context.shellMode);
    if (subscription == null) return null;
    // Which words the deadline takes turns with the time, not whether it is.
    final deadline = deadlineOf(
      subscription,
      DeadlineSlot.note,
      ref.watch(clockProvider)(),
    );
    final status = statusOf(subscription, context.t.subscription, deadline);
    if (!status.hasPhoneLine) return null;
    return SubscriptionStatusHost(mode: context.shellMode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (context.shellMode == ShellMode.desktopAdvanced) {
      return AdvancedHome(animate: animate);
    }

    final groups = ref.watch(serverGroupsProvider());
    final tokens = context.tokens;

    Widget connectIn(double? room) => _ConnectSection(
      onAddConfig: () => showAddConfig(context, ref),
      animate: animate,
      room: room,
    );
    final connect = connectIn(null);
    final hasServers = anyServers(groups.value ?? const []);
    final empty = emptySubscriptionOfHome(groups.value ?? const []);
    if (empty != null && !groups.hasError) {
      return _EmptySubscriptionHome(
        providerId: empty.provider!.id,
        oneOfSeveral: groups.requireValue.where(isEmptySubscription).length > 1,
        connect: connect,
        animate: animate,
      );
    }
    // A stream that fails before its first value leaves the provider loading
    // with the error attached, which `when` reads as loading and never draws.
    final list = switch (groups) {
      AsyncValue(:final error?) => StoreFailureCard(error: error),
      AsyncValue(:final value?) when !anyServers(value) => const _EmptyHome(),
      _ => const SizedBox.shrink(),
    };

    if (context.shellMode.isDesktopScope) {
      // The simple shell's `_DrawerStrip` reads this padding as the room the
      // content keeps from the body's edge when it slides.
      final padding = EdgeInsets.all(tokens.metrics.spacingMd);
      final centred =
          ref.watch(connectLookChoiceProvider) == ConnectLookChoice.powerComet;
      final stack = Column(
        mainAxisAlignment:
            centred ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          connect,
          if (hasServers) ...[
            SizedBox(height: tokens.metrics.spacingLg),
            const _SelectionColumn(),
          ],
          SizedBox(height: tokens.metrics.spacingMd),
          list,
        ],
      );
      // K40: on the simple desktop with Power Comet the stack stands in the
      // middle of the body, in place of the mascot's offset from the top.
      if (!centred) {
        return SingleChildScrollView(padding: padding, child: stack);
      }
      return LayoutBuilder(
        builder:
            (context, constraints) => SingleChildScrollView(
              padding: padding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - padding.vertical,
                ),
                child: stack,
              ),
            ),
      );
    }

    // The saved servers set the phone's layout, and the mascot stands in its
    // place from the first frame it is drawn: until they are read nothing is
    // drawn, rather than a loader and a mascot that moves when they arrive.
    if (!groups.hasValue && !groups.hasError) return const SizedBox.shrink();

    if (hasServers) {
      final statusBar = _phoneStatusBar(context, ref);
      return PhoneHomeLayout(
        hero: connectIn,
        heroRestsAtEnd: ref.watch(connectCauseProvider) != null,
        selectButton: const _SelectionColumn(),
        statusBar: statusBar,
        note:
            statusBar == null
                ? watchGeoFilesInUse(ref, context, namesUnderPool: true)
                : null,
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.metrics.spacingMd,
        tokens.metrics.spacingMd,
        tokens.metrics.spacingMd,
        BottomBarPlayScope.clearanceOf(context),
      ),
      children: [
        Center(child: connect),
        SizedBox(height: tokens.metrics.spacingMd),
        list,
      ],
    );
  }
}

class _ConnectSection extends ConsumerWidget {
  const _ConnectSection({
    required this.onAddConfig,
    required this.animate,
    this.room,
  });

  /// The least a mascot gives way to a cause (SM102).
  static const _narrowSlot = 152.0;

  /// The height the section has, where it is known.
  final double? room;

  final VoidCallback onAddConfig;
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(connectionPhaseProvider);
    final reconnecting = ref.watch(linkLostProvider);
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    final translations = context.t;
    final metrics = context.tokens.metrics;

    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final hasServers = anyServers(groups);
    // While collecting the mascot rests, dimmed and not pressable, and the
    // line says so (K9 `collecting`, SM9).
    final collecting = ref.watch(homeCollectingProvider);
    final statusLine = watchHomeStatusLine(ref, translations);
    final (provider: selectedProvider, server: selected) = selectionIn(
      groups,
      home,
    );
    final node = liveNode(
      live: ref.watch(displayedLiveConnectionProvider),
      selectedProvider: selectedProvider,
      selectedServer: selected,
      balancerSelected: home.balanced,
    );

    final cause =
        hasServers ? watchHomeCause(context, ref, serversOnPage: false) : null;
    final slotWidth = switch ((cause, room)) {
      (final cause?, final room?) => _slotOver(
        context,
        ref.watch(connectLookProvider),
        cause,
        room,
      ),
      _ => MascotLook.defaultWidth,
    };

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeConnect(
          phase: ref.watch(connectControlPhaseProvider),
          animate: animate,
          slotWidth: slotWidth,
          dimmed: !(hasServers || watchSessionLive(ref)) || collecting,
          onPressed:
              collecting || !watchConnectPressable(ref)
                  ? null
                  : () => pressConnect(context, ref, onAddConfig: onAddConfig),
        ),
        SizedBox(height: metrics.spacingLg),
        ConnectionStatus(
          mode: context.shellMode,
          killSwitchHolds: watchHomeKillSwitchHolds(ref),
          collecting: collecting,
          still: collecting && ref.watch(reduceMotionProvider),
          status: statusLine.status,
          cause: cause,
          modeWord: statusLine.modeWord,
          address: statusLine.address,
          onAddress: () => showProxyAccess(context),
          reconnecting: reconnecting,
          isError: phase == ConnectionPhase.error,
          location: _location(
            phase: phase,
            node: node,
            translations: translations,
          ),
          session: _session(ref, phase, translations),
        ),
      ],
    );
    return GlitchTapReach(child: column);
  }

  /// The widest slot that leaves [cause] whole in [room], the mascot's own at
  /// most.
  double _slotOver(
    BuildContext context,
    ConnectLook look,
    CauseWords cause,
    double room,
  ) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final typography = tokens.typography;
    final width = MediaQuery.sizeOf(context).width - 2 * metrics.spacingLg;
    final title = TextPainter(
      text: TextSpan(text: cause.title, style: typography.headline),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final words =
        metrics.spacingLg +
        lineHeightOf(context, typography.bodyS) +
        metrics.spacingXs +
        title.height +
        (cause.action == null ? 0 : metrics.spacingSm + metrics.iconButtonHit);
    title.dispose();
    double heightAt(double slot) {
      final layout = look.layout(slotWidth: slot, scale: metrics.scale);
      return layout.art.height + 2 * layout.verticalPadding;
    }

    const step = 8.0;
    var slot = MascotLook.defaultWidth;
    while (slot > _narrowSlot && heightAt(slot) + words > room) {
      slot = math.max(_narrowSlot, slot - step);
    }
    return slot;
  }
}

SessionFigures? _session(
  WidgetRef ref,
  ConnectionPhase phase,
  Translations translations,
) {
  if (!phase.carriesSession) return null;
  final stats = ref.watch(reportedStatsProvider);
  if (stats == null) return null;
  final units = translations.notification.units;

  return SessionFigures(
    duration: formatDuration(stats.durationMs),
    downloaded: formatBytes(stats.downloadBytes, units),
    uploaded: formatBytes(stats.uploadBytes, units),
  );
}

/// K9's location line: the node the tunnel is on, or the one selected while
/// it is coming up.
String? _location({
  required ConnectionPhase phase,
  required LiveNode? node,
  required Translations translations,
}) {
  if (phase == ConnectionPhase.disconnected) return null;

  return switch (node) {
    null => null,
    LiveNode(balancer: true) => translations.home.balancer,
    LiveNode(:final name) => name,
  };
}

/// Home while a subscription is in and no provider has a server: Connect at
/// rest, why, and the subscription itself in the select button's place.
class _EmptySubscriptionHome extends ConsumerWidget {
  const _EmptySubscriptionHome({
    required this.providerId,
    required this.oneOfSeveral,
    required this.connect,
    required this.animate,
  });

  final int providerId;
  final bool oneOfSeveral;

  /// Connect with the connection's state, for a session that still runs or
  /// failed: the only time the state says what the words do not.
  final Widget connect;
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final desktop = context.shellMode.isDesktopScope;
    final layout = EmptySubscriptionLayout(
      connect:
          ref.watch(connectionPhaseProvider) == ConnectionPhase.disconnected
              ? HomeConnect(
                phase: ConnectionPhase.disconnected,
                animate: animate,
                dimmed: true,
              )
              : connect,
      connectStays: watchSessionLive(ref),
      words: NoServersNotice(providerId: providerId),
      row: LayoutBuilder(
        builder:
            (context, constraints) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal:
                    desktop
                        ? 0
                        : PhoneHomeLayout.insetOf(
                          constraints.maxWidth,
                          metrics.scale,
                        ),
              ),
              child: _SelectWidth(
                child: EmptySubscriptionRow(
                  providerId: providerId,
                  oneOfSeveral: oneOfSeveral,
                ),
              ),
            ),
      ),
      rowUnderWords: desktop,
    );

    return Padding(
      padding:
          desktop
              ? EdgeInsets.all(metrics.spacingMd)
              : EdgeInsets.only(
                top: metrics.spacingXs,
                bottom:
                    BottomBarPlayScope.clearanceOf(context) +
                    PhoneHomeLayout.bottomGap * metrics.scale,
              ),
      child: layout,
    );
  }
}

/// The home's own empty state; the servers are chosen in the container the
/// select-server button opens.
class _EmptyHome extends ConsumerWidget {
  const _EmptyHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: EmptyState(
      title: context.t.home.empty.title,
      description: context.t.home.empty.description,
      actionLabel: context.t.home.empty.action,
      mode: context.shellMode,
      onAction: () => showAddConfig(context, ref),
    ),
  );
}

class _SelectionColumn extends ConsumerWidget {
  const _SelectionColumn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(
      homeControllerProvider.select((home) => home.selection),
    );
    final home = HomeState(selection: selection);
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final (provider: selectedProvider, server: selected) = selectionIn(
      groups,
      home,
    );
    final balancerGroup = switch (home.selectedGroupAuto) {
      final key? => groupIn(groups, key),
      null => null,
    };

    return _SelectServer(
      mode: context.shellMode,
      live: ref.watch(displayedLiveConnectionProvider),
      provider: selectedProvider,
      balancerGroup: balancerGroup,
      server: selected,
      balancer: home.balanced,
      autoPingMilliseconds:
          home.balanced
              ? bestPingOf(
                ref
                        .watch(autoChoicePoolProvider(home.selectedGroupAuto))
                        .value
                        ?.savedServers ??
                    const [],
              )
              : null,
    );
  }
}

/// F5: the server in use and the way to change it. A live tunnel names the node
/// it is on, which a balancer picks for itself; without a live one the
/// selection answers, and with none the button says so.
class _SelectServer extends StatelessWidget {
  const _SelectServer({
    required this.mode,
    required this.live,
    required this.provider,
    required this.balancerGroup,
    required this.server,
    required this.balancer,
    required this.autoPingMilliseconds,
  });

  final ShellMode mode;
  final LiveConnection? live;
  final ConfigProvider? provider;

  /// The group whose Auto is the choice. One of several providers' servers,
  /// Favourites, is named itself, since the node's provider is only one of its
  /// pool.
  final ServerGroup? balancerGroup;
  final SavedServer? server;
  final bool balancer;

  final int? autoPingMilliseconds;

  @override
  Widget build(BuildContext context) {
    final translations = context.t;
    // A balanced session names the provider of its live node.
    final nodeProvider = switch (live) {
      LiveSavedServer(:final provider) when balancer => provider,
      _ => provider,
    };
    final providerName = switch ((balancerGroup, nodeProvider)) {
      (final pool?, _) when pool.kind.poolsAcrossProviders => serverGroupTitle(
        translations,
        pool,
      ),
      (_, final provider?) => providerDisplayName(translations, provider),
      _ => null,
    };

    // The live node of a balanced session is the one Auto chose.
    final liveNode = switch (live) {
      LiveSavedServer(:final server) when balancer => server,
      _ => null,
    };
    final shown = liveNode ?? server;

    return Center(
      child: _SelectWidth(
        child: SelectionServerButton(
          mode: mode,
          server: shown,
          balancer: balancer,
          providerName: providerName,
          autoPingMilliseconds: autoPingMilliseconds,
          emptyTitle: translations.connectionInfo.notSelected,
          onPressed: () => showServerSelection(context),
        ),
      ),
    );
  }
}

/// The width of what stands in the select button's place.
class _SelectWidth extends StatelessWidget {
  const _SelectWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    return LayoutBuilder(
      builder:
          (context, constraints) => ConstrainedBox(
            // The phone's shell in a wide window holds its column, which the
            // button fills (TB16).
            constraints: BoxConstraints(
              maxWidth:
                  !context.shellMode.isDesktopScope &&
                          PhoneHomeLayout.fillsColumn(
                            constraints.maxWidth,
                            scale,
                          )
                      ? double.infinity
                      : SelectServerButton.maxWidth * scale,
            ),
            child: child,
          ),
    );
  }
}
