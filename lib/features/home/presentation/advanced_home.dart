// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_cause.dart';
import '../../../core/format/deadline.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../core/ui/subscriptions_footer.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import '../application/subscription_status.dart';
import 'add_config_panel.dart';
import 'advanced_details.dart';
import 'connection_mode_line.dart';
import 'connect_press.dart';
import 'home_connect.dart';
import 'home_status_line.dart';
import 'no_servers_notice.dart';
import 'server_selection_panel.dart';
import 'servers_table.dart';

/// SP1 and SP2: the servers table on the left, the mascot and the connection
/// details on the right. The table is the picker, so advanced has none of its
/// own.
class AdvancedHome extends ConsumerWidget {
  const AdvancedHome({this.animate = true, super.key});

  /// False holds Connect's motion still.
  final bool animate;

  /// The details column's cap when the table has its preferred width.
  static const detailsWidth = 424.0;

  /// F4's D on this shell: the width of Connect's slot, whatever it wears.
  static const connectSlotWidth = 151.9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final phase = ref.watch(connectControlPhaseProvider);
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final hasServers = anyServers(groups);
    final collecting = ref.watch(homeCollectingProvider);
    final connectPressable = watchConnectPressable(ref);
    final sessionLive = watchSessionLive(ref);

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableMinimum = ServersTable.minimumWidth(metrics);
        final detailsMinimum =
            connectSlotWidth * metrics.scale + 2 * metrics.spacingMd;
        final preferredDetailsWidth = math.min(
          detailsWidth * metrics.scale,
          constraints.maxWidth - ServersTable.preferredWidth(metrics),
        );
        final detailsColumnWidth = math.max(
          0.0,
          math.min(
            math.max(detailsMinimum, preferredDetailsWidth),
            constraints.maxWidth - tableMinimum,
          ),
        );

        final tableWidth = math.max(
          constraints.maxWidth - detailsColumnWidth,
          tableMinimum,
        );

        return Row(
          children: [
            Expanded(
              // The column's right rule is drawn over its edge and takes no
              // width from the table.
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: tokens.colors.border,
                      width: metrics.scale,
                    ),
                  ),
                ),
                // A frame narrower than the columns need clips the table at
                // its edge instead of painting past it.
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: tableWidth,
                    maxWidth: tableWidth,
                    child: const ServersTable(),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: detailsColumnWidth,
              child: GlitchFocusGroup(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(metrics.spacingMd),
                        // The room above the state's line is what F4 keeps
                        // under the dog.
                        child: Column(
                          children: [
                            HomeConnect(
                              phase: phase,
                              dimmed:
                                  !(hasServers || sessionLive) || collecting,
                              animate: animate,
                              slotWidth: connectSlotWidth,
                              onPressed:
                                  collecting || !connectPressable
                                      ? null
                                      : () => pressConnect(
                                        context,
                                        ref,
                                        onAddConfig:
                                            () => showAddConfig(context, ref),
                                      ),
                            ),
                            const SizedBox(
                              width: double.infinity,
                              child: ConnectedDetails(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const _SubscriptionsFooterHost(),
                    const ConnectionModeLine(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// K4's advanced footer.
class _SubscriptionsFooterHost extends ConsumerWidget {
  const _SubscriptionsFooterHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.subscription;
    final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};
    SubscriptionStatus statusWith(
      SubscriptionWithProvider subscription,
      SubscriptionDeadline? deadline,
    ) => statusOf(subscription, labels, deadline);

    // Every plan's place turns with the time, and only the drawn rows' words.
    final ordered = SubscriptionsFooter.runningLowFirst(
      subscriptions.values,
      (subscription) => watchDeadline(
        ref,
        subscription,
        DeadlineSlot.note,
        (deadline) => statusWith(subscription, deadline).runningLow,
      ),
    );
    final now = ref.watch(clockProvider)();

    return SubscriptionsFooter(
      onManageAll: () => showServerSelection(context),
      statuses: [
        for (final (index, subscription) in ordered.indexed)
          statusWith(
            subscription,
            index < SubscriptionsFooter.maxRows
                ? watchDeadline(
                  ref,
                  subscription,
                  DeadlineSlot.note,
                  (deadline) => deadline,
                )
                : deadlineOf(subscription, DeadlineSlot.note, now),
          ),
      ],
    );
  }
}

/// K5's details for the live connection, or for none.
class ConnectedDetails extends ConsumerWidget {
  const ConnectedDetails({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final phase = ref.watch(connectionPhaseProvider);
    final reconnecting = ref.watch(linkLostProvider);
    final shown = ref.watch(statusPhaseProvider);
    final statusLine = watchHomeStatusLine(ref, translations);
    final empty = emptySubscriptionOfHome(
      ref.watch(serverGroupsProvider()).value ?? const [],
    );
    final cause = watchHomeCause(
      context,
      ref,
      serversOnPage: true,
      offlineSaidOnPage:
          empty != null &&
          !empty.provider!.folded &&
          (watchEmptySubscription(ref, empty.provider!.id)?.saysOffline ??
              false),
    );
    if (!phase.carriesSession || cause != null) {
      return AdvancedDetails(
        phase: shown,
        reconnecting: reconnecting,
        cause: cause,
        killSwitchHolds: watchHomeKillSwitchHolds(ref),
        title: statusLine.status ?? statusLine.modeWord!,
      );
    }

    final home = ref.watch(homeControllerProvider);
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final (provider: selectedProvider, server: selected) = selectionIn(
      groups,
      home,
    );
    final stats = ref.watch(reportedStatsProvider);
    final addresses = ref.watch(externalAddressesControllerProvider);
    final units = translations.notification.units;
    final node = liveNode(
      live: ref.watch(displayedLiveConnectionProvider),
      selectedProvider: selectedProvider,
      selectedServer: selected,
      balancerSelected: home.balanced,
    );
    final place = switch (node) {
      null => null,
      LiveNode(balancer: true, :final poolSize?) => translations
          .connectionInfo
          .live
          .balancing(n: poolSize),
      LiveNode(balancer: true) => translations.home.balancer,
      LiveNode(:final name) => name,
    };

    return AdvancedDetails(
      phase: phase,
      reconnecting: reconnecting,
      title:
          shown == ConnectionPhase.switching
              ? translations.home.status.switchingTo(server: place ?? '-')
              : statusLine.status != null && reconnecting
              ? statusLine.status!
              : place ?? '-',
      session: SessionDetails(
        duration: stats == null ? null : formatDuration(stats.durationMs),
        protocol: node?.protocol,
        rawLink: node?.rawLink,
        transport: node?.transport,
        downloaded:
            stats == null ? null : formatBytes(stats.downloadBytes, units),
        uploaded: stats == null ? null : formatBytes(stats.uploadBytes, units),
        ipv4: addresses.ipv4,
        ipv6: addresses.ipv6,
      ),
    );
  }
}
