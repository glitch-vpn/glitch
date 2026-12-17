// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/proxy_session.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../data/db/tables.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';

/// K42's status at the top of Home with Play: what Play acts on. The status in
/// body-s, the session's time beside it and, at the line's right end, the
/// traffic; under it the chosen server, its flag and its name in headline, in
/// every state; this page has no select-server button.
///
/// The traffic leaves the line on a screen under [trafficFrom], where it would
/// run into the side padding; Info has it.
///
/// With [play] the desktop's Standard window draws it: the button stands at the
/// start of the two lines, there is no bottom bar, and the session's time and
/// the traffic are left to the window's status bar (K42, LS1).
class PlayStatusHead extends ConsumerWidget {
  const PlayStatusHead({this.padding, super.key})
    : play = null,
      _desktop = false;

  const PlayStatusHead.desktop({required Widget this.play, super.key})
    : padding = EdgeInsets.zero,
      _desktop = true;

  /// Play at the start of the block, on the desktop.
  final Widget? play;
  final bool _desktop;

  /// The block's room, where it is not the phone's.
  final EdgeInsets? padding;

  /// The width from which the traffic stands in the status line.
  static const trafficFrom = 340.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final phase = ref.watch(connectionPhaseProvider);
    final collecting = ref.watch(homeCollectingProvider);
    final still = collecting && ref.watch(reduceMotionProvider);
    final reconnecting = ref.watch(linkLostProvider);
    final home = ref.watch(homeControllerProvider);
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final (provider: selectedProvider, server: selected) = selectionIn(
      groups,
      home,
    );
    final node = liveNode(
      live: ref.watch(liveConnectionProvider),
      selectedProvider: selectedProvider,
      selectedServer: selected,
      balancerSelected: home.balanced,
    );
    // The desktop's head, which has Play, shows no traffic and reads no stats.
    final stats =
        phase == ConnectionPhase.connected && !_desktop
            ? ref.watch(reportedStatsProvider)
            : null;
    final units = translations.notification.units;

    // Under Auto, before the core names a node, the pool stands in the name's
    // place; with nothing chosen yet, Play would connect Auto.
    final flagged = node != null && !node.balancer ? node : null;
    final name = switch (node) {
      null => translations.serverSelection.auto.title,
      LiveNode(balancer: true, :final poolSize?) => translations
          .connectionInfo
          .live
          .balancing(n: poolSize),
      LiveNode(balancer: true) => translations.serverSelection.auto.title,
      LiveNode(:final name) => name ?? '',
    };
    final sessionRuns = stats != null;
    final proxyLine = proxyStatusLine(
      translations: translations,
      phase: phase,
      chosen:
          ref.watch(preferencesProvider).value?.connectionMode ??
          ConnectionMode.vpn,
      running: ref.watch(runningProxyProvider),
      collecting: collecting,
      reconnecting: reconnecting,
    );
    // The time and traffic change every second. Only the status is announced.
    final status = Semantics(
      liveRegion: true,
      child: ProxyStatusWords(
        status: proxyLine.status,
        statusColor:
            phase == ConnectionPhase.error ? colors.dangerFg : colors.mutedFg,
        modeWord: proxyLine.modeWord,
        address: proxyLine.address,
        onAddress:
            proxyLine.address == null ? null : () => showProxyAccess(context),
        maxLines: sessionRuns ? 1 : null,
        compactLink: true,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final showTraffic =
            sessionRuns &&
            !reconnecting &&
            constraints.maxWidth >= PlayStatusHead.trafficFrom * metrics.scale;

        return Material(
          type: MaterialType.transparency,
          child: Padding(
            padding:
                padding ??
                EdgeInsets.symmetric(
                  horizontal: metrics.spacingMd,
                  vertical: metrics.spacingSm,
                ),
            child: _withPlay(
              metrics.spacingMd,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.spacing2xs,
                children: [
                  ConstrainedBox(
                    constraints: ConnectionStatus.statusConstraints(
                      context,
                      withDuration: sessionRuns,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: metrics.spacingXs,
                      children: [
                        if (sessionRuns) status else Flexible(child: status),
                        if (collecting) CollectingDots(still: still),
                        if (sessionRuns)
                          Text(
                            formatDuration(stats.durationMs),
                            maxLines: 1,
                            style: tokens.typography.codeS.copyWith(
                              // The session goes on while the link is down, but
                              // nothing passes until it is back.
                              color:
                                  reconnecting
                                      ? colors.mutedFg
                                      : colors.accentGreenFg,
                            ),
                          ),
                        if (sessionRuns) const Spacer(),
                        if (showTraffic)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: metrics.spacingMd,
                            children: [
                              TrafficFigure(
                                icon: tokens.icons.download,
                                value: formatBytes(stats.downloadBytes, units),
                                gap: metrics.spacing2xs,
                              ),
                              TrafficFigure(
                                icon: tokens.icons.upload,
                                value: formatBytes(stats.uploadBytes, units),
                                gap: metrics.spacing2xs,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          ConnectionStatus.locationHeight * metrics.scale,
                    ),
                    child: Row(
                      spacing: metrics.spacingSm,
                      children: [
                        if (flagged != null)
                          CountryFlag.card(countryCode: flagged.countryCode)
                        else
                          GlyphSlot(
                            icon: tokens.icons.vpnLock,
                            size: SelectServerButton.balancingMarkSize,
                            box: CountryFlag.cardWidth,
                            color: colors.fg,
                          ),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.headline.copyWith(
                              color: colors.fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _withPlay(double gap, Widget lines) {
    final button = play;
    if (button == null) return lines;

    return Row(spacing: gap, children: [button, Expanded(child: lines)]);
  }
}
