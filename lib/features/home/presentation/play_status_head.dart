// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/cause_notice.dart';
import '../../../core/ui/glitch_button.dart';
import 'home_cause.dart';
import '../../../app/reduce_motion.dart';
import '../../../core/format/units.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../data/db/tables.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_tap_reach.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/select_server_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import 'home_status_line.dart';

/// K42's status at the top of Home with Play: what Play acts on. The status in
/// body-s, the session's time beside it and, at the line's right end, the
/// traffic; under it the chosen server, its flag and its name in headline, in
/// every state; this page has no select-server button.
///
/// The traffic leaves the line in a proxy mode, whose address takes its room,
/// on a screen under [trafficFrom] and wherever the three do not fit; Info has
/// it. Where the time does not fit beside the status either, it goes under it,
/// and a status longer than the line wraps.
///
/// On the phone and the tablet it is a band under the top bar, `surface` with a
/// line at its foot, apart from the provider under it.
///
/// With [play] the desktop's Standard window draws it: the button stands at the
/// start of the two lines, there is no bottom bar, and the session's time and
/// the traffic are left to the window's status bar (K42, LS1). There it stands
/// on the page.
///
/// While no session runs and the kill switch holds traffic (K15), its line
/// stands after the status, and goes under it where the two do not fit (LS17).
/// With no servers the desktop draws the status and that line alone (LS19).
class PlayStatusHead extends ConsumerWidget {
  const PlayStatusHead({
    this.padding,
    this.offlineSaidOnPage = false,
    super.key,
  }) : play = null,
       _desktop = false,
       _hasServer = true;

  const PlayStatusHead.desktop({
    required Widget this.play,
    this.offlineSaidOnPage = false,
    super.key,
  }) : padding = EdgeInsets.zero,
       _desktop = true,
       _hasServer = true;

  /// The desktop's block with no saved server: no Play and no server line.
  const PlayStatusHead.withoutServers({super.key})
    : play = null,
      offlineSaidOnPage = false,
      padding = EdgeInsets.zero,
      _desktop = true,
      _hasServer = false;

  /// Play at the start of the block, on the desktop.
  final Widget? play;
  final bool _desktop;
  final bool _hasServer;

  /// See [watchHomeCause].
  final bool offlineSaidOnPage;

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
      live: ref.watch(displayedLiveConnectionProvider),
      selectedProvider: selectedProvider,
      selectedServer: selected,
      balancerSelected: home.balanced,
    );
    // The desktop's head, which has Play, shows no traffic and reads no stats.
    final stats =
        phase.carriesSession && !_desktop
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
    final statusLine = watchHomeStatusLine(ref, translations);
    // Not said while a session runs, whose time and traffic have the room.
    final killSwitchHolds =
        watchHomeKillSwitchHolds(ref) && !phase.carriesSession;
    final cause =
        _hasServer
            ? watchHomeCause(
              context,
              ref,
              serversOnPage: true,
              offlineSaidOnPage: offlineSaidOnPage,
            )
            : null;
    final hasTrafficRoom = ref.watch(statusModeProvider) == ConnectionMode.vpn;
    final words = ProxyStatusWords(
      status: statusLine.status,
      tunnelGone: statusLine.tunnelGone,
      statusColor:
          phase == ConnectionPhase.error ? colors.dangerFg : colors.mutedFg,
      modeWord: statusLine.modeWord,
      address: statusLine.address,
      onAddress: () => showProxyAccess(context),
    );
    // The time and traffic change every second. Only the status is announced.
    final status = Semantics(liveRegion: true, child: words);
    final blockPadding =
        padding ??
        EdgeInsets.symmetric(
          horizontal: metrics.spacingMd,
          vertical: metrics.spacingSm,
        );

    if (cause != null) {
      return _ground(
        tokens,
        Padding(
          padding: blockPadding,
          child: _withPlay(
            metrics.spacingMd,
            _CauseLines(
              cause,
              status: words,
              server: name,
              killSwitchHolds: watchHomeKillSwitchHolds(ref),
              compact: !_desktop,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final line = constraints.maxWidth - blockPadding.horizontal;
        final timeText = stats == null ? '' : formatDuration(stats.durationMs);
        final download =
            stats == null ? '' : formatBytes(stats.downloadBytes, units);
        final upload =
            stats == null ? '' : formatBytes(stats.uploadBytes, units);
        final typography = tokens.typography;
        final statusAndTime =
            words.widthIn(context) +
            (collecting
                ? metrics.spacingXs + CollectingDots.widthIn(context)
                : 0) +
            metrics.spacingXs +
            measureLineWidth(context, timeText, typography.codeS);
        final timeGoesUnder = sessionRuns && statusAndTime > line;
        double figure(String value) =>
            TrafficFigure.widthIn(context, value, gap: metrics.spacing2xs);
        final showTraffic =
            sessionRuns &&
            !reconnecting &&
            hasTrafficRoom &&
            constraints.maxWidth >=
                PlayStatusHead.trafficFrom * metrics.scale &&
            // The line's own gap stands on each side of the slack before it.
            statusAndTime +
                    2 * metrics.spacingXs +
                    figure(download) +
                    metrics.spacingMd +
                    figure(upload) <=
                line;
        final timer = Text(
          timeText,
          maxLines: 1,
          style: typography.codeS.copyWith(
            // The session goes on while the link is down, but nothing passes
            // until it is back.
            color: reconnecting ? colors.mutedFg : colors.accentGreenFg,
          ),
        );

        return _ground(
          tokens,
          GlitchTapReach(
            child: Padding(
              padding: blockPadding,
              child: _withPlay(
                metrics.spacingMd,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacing2xs,
                  children: [
                    if (killSwitchHolds)
                      ConstrainedBox(
                        constraints: ConnectionStatus.statusConstraints(
                          context,
                          withDuration: false,
                        ),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: metrics.spacingMd,
                          runSpacing: metrics.spacing2xs,
                          children: [status, const KillSwitchStatusLine()],
                        ),
                      )
                    else if (timeGoesUnder)
                      Wrap(
                        // Beside the last line of a status that wraps.
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: metrics.spacingXs,
                        runSpacing: metrics.spacing2xs,
                        children: [
                          status,
                          if (collecting) CollectingDots(still: still),
                          timer,
                        ],
                      )
                    else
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
                            if (sessionRuns)
                              status
                            else
                              Flexible(child: status),
                            if (collecting) CollectingDots(still: still),
                            if (sessionRuns) timer,
                            if (showTraffic) const Spacer(),
                            if (showTraffic)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: metrics.spacingMd,
                                children: [
                                  TrafficFigure(
                                    icon: tokens.icons.download,
                                    value: download,
                                    gap: metrics.spacing2xs,
                                  ),
                                  TrafficFigure(
                                    icon: tokens.icons.upload,
                                    value: upload,
                                    gap: metrics.spacing2xs,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    if (_hasServer)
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
          ),
        );
      },
    );
  }

  Widget _ground(GlitchTokens tokens, Widget lines) {
    if (_desktop) {
      return Material(type: MaterialType.transparency, child: lines);
    }
    return Material(
      color: tokens.colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: tokens.colors.border,
              width: tokens.metrics.scale,
            ),
          ),
        ),
        child: lines,
      ),
    );
  }

  Widget _withPlay(double gap, Widget lines) {
    final button = play;
    if (button == null) return lines;

    return Row(spacing: gap, children: [button, Expanded(child: lines)]);
  }
}

/// The block's lines while a cause is known: it stands in the server's name's
/// line and the name after the state. The button is at the block's end, so the
/// list does not move, and under the cause where the text is enlarged.
class _CauseLines extends StatelessWidget {
  const _CauseLines(
    this.cause, {
    required this.status,
    required this.server,
    required this.killSwitchHolds,
    required this.compact,
  });

  final CauseWords cause;
  final Widget status;
  final String server;
  final bool killSwitchHolds;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final button = switch (cause.action) {
      final action? => CauseButton(
        action,
        size: compact ? GlitchButtonSize.compact : GlitchButtonSize.regular,
      ),
      null => null,
    };
    final under = isTextEnlarged(context, tokens.typography.bodyS);
    final lines = CauseAnnouncement(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacing2xs,
        children: [
          ConstrainedBox(
            constraints: ConnectionStatus.statusConstraints(
              context,
              withDuration: false,
            ),
            child:
                killSwitchHolds
                    ? Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: metrics.spacingMd,
                      runSpacing: metrics.spacing2xs,
                      children: [status, const KillSwitchStatusLine()],
                    )
                    : Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      spacing: metrics.spacingXs,
                      children: [
                        Flexible(child: status),
                        if (!under)
                          Expanded(
                            child: Text(
                              server,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.bodyS.copyWith(
                                color: tokens.colors.strongMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: ConnectionStatus.locationHeight * metrics.scale,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: CauseTitle(cause.title),
            ),
          ),
        ],
      ),
    );
    if (button == null) return lines;
    if (under) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spacingXs,
        children: [lines, button],
      );
    }

    return Row(
      spacing: metrics.spacingSm,
      children: [Expanded(child: lines), button],
    );
  }
}
