// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/cause_notice.dart';
import 'home_cause.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_tap_reach.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../core/ui/tv_focus.dart';
import '../../../core/ui/tv_running_text.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import 'connect_press.dart';
import 'home_connect.dart';
import 'home_status_line.dart';

/// K33's hero under the lead's head: Connect, and under it what it will connect
/// or has connected. Connect is the mascot at D 140 with its focus in the
/// visor's shape, or the medium Power Comet with F1's ring, whichever
/// `connectLookProvider` names; only it is pressable.
///
/// The tablet's Home (K36) draws the same hero at its own width: it gives the
/// [slotWidth] of Connect and the [width] of the status, and no focus, since a
/// finger holds none.
class HomeHero extends ConsumerWidget {
  const HomeHero({
    required this.onChooseServer,
    required this.onAddConfig,
    this.connectFocus,
    this.connectFocused = false,
    this.onKeyEvent,
    this.slotWidth = TvLayout.connectSlotWidth,
    this.width,
    this.dimmed = false,
    this.offlineSaidOnPage = false,
    this.animate = true,
    super.key,
  });

  final FocusNode? connectFocus;

  /// The D-pad is on Connect, as the page's focus hub reads it.
  final bool connectFocused;

  /// F4's D, the width of Connect's slot.
  final double slotWidth;

  /// The status's width; the television's lead column where left out.
  final double? width;

  /// A press with nothing selected: the choice is on the same page, so the
  /// page moves the focus to it.
  final VoidCallback onChooseServer;
  final VoidCallback onAddConfig;

  /// The arrows on Connect.
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  /// The no-servers Home: Connect rests at 60 % and takes no focus, unless a
  /// session runs, which it then stops.
  final bool dimmed;

  /// See [watchHomeCause].
  final bool offlineSaidOnPage;

  /// False holds Connect's motion still.
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collecting = ref.watch(homeCollectingProvider);
    final metrics = context.tokens.metrics;
    final dimmed = this.dimmed && !watchSessionLive(ref);
    final cause =
        dimmed
            ? null
            : watchHomeCause(
              context,
              ref,
              serversOnPage: true,
              offlineSaidOnPage: offlineSaidOnPage,
            );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacing2xs,
      children: [
        _keyed(
          HomeConnect(
            phase: ref.watch(connectControlPhaseProvider),
            dimmed: dimmed,
            slotWidth: slotWidth,
            animate: animate,
            remoteFocus: dimmed || collecting ? null : connectFocus,
            onPressed:
                dimmed || collecting
                    ? null
                    : () => pressConnect(
                      context,
                      ref,
                      onAddConfig: onAddConfig,
                      onChooseServer: onChooseServer,
                    ),
          ),
        ),
        if (!dimmed)
          SizedBox(
            width: width ?? TvLayout.leadWidth * metrics.scale,
            child: GlitchTapReach(
              child: _Status(connectFocused: connectFocused, cause: cause),
            ),
          ),
      ],
    );
  }

  Widget _keyed(Widget connect) => switch (onKeyEvent) {
    final onKeyEvent? => TvKeyRelay(onKeyEvent: onKeyEvent, child: connect),
    null => connect,
  };
}

class _Status extends ConsumerWidget {
  const _Status({required this.connectFocused, required this.cause});

  final CauseWords? cause;

  /// The name under the mascot runs while the D-pad is on the mascot, as a
  /// row's name runs while the D-pad is on the row.
  final bool connectFocused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final phase = ref.watch(connectionPhaseProvider);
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

    final statusLine = watchHomeStatusLine(ref, translations);
    if (cause case final cause?) {
      return CauseNotice(
        cause,
        mode: context.shellMode,
        gap: metrics.spacing2xs,
        state: ProxyStatusWords(
          status: statusLine.status,
          statusColor:
              phase == ConnectionPhase.error ? colors.dangerFg : colors.mutedFg,
          modeWord: statusLine.modeWord,
          address: statusLine.address,
          onAddress: () => showProxyAccess(context),
          alignment: WrapAlignment.center,
        ),
      );
    }
    final stats =
        phase.carriesSession ? ref.watch(reportedStatsProvider) : null;
    final units = translations.notification.units;

    final name = switch (node) {
      null => null,
      LiveNode(balancer: true, :final poolSize?) => translations
          .connectionInfo
          .live
          .balancing(n: poolSize),
      LiveNode(balancer: true) => translations.serverSelection.auto.title,
      LiveNode(:final name) => name,
    };
    final provider = node?.provider;
    // Favourites' Auto draws from several providers, so the node's own provider
    // is only one of them and the group is named, as on the phone.
    final pooledGroup =
        groups
            .where(
              (group) =>
                  group.key == home.selectedGroupAuto &&
                  group.kind.poolsAcrossProviders,
            )
            .firstOrNull;

    final status = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacing2xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacingXs,
          children: [
            Flexible(
              child: ProxyStatusWords(
                status: statusLine.status,
                statusColor:
                    phase == ConnectionPhase.error
                        ? colors.dangerFg
                        : colors.mutedFg,
                modeWord: statusLine.modeWord,
                address: statusLine.address,
                onAddress: () => showProxyAccess(context),
                maxLines: 1,
              ),
            ),
            if (stats != null)
              Text(
                formatDuration(stats.durationMs),
                maxLines: 1,
                style: tokens.typography.codeS.copyWith(
                  color: reconnecting ? colors.mutedFg : colors.accentGreenFg,
                ),
              ),
          ],
        ),
        if (name != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingXs,
            children: [
              if (node?.balancer != true)
                CountryFlag.card(countryCode: node?.countryCode),
              Flexible(
                child: TvRunningText(
                  name,
                  running: connectFocused,
                  style: tokens.typography.headline.copyWith(color: colors.fg),
                ),
              ),
            ],
          ),
        if (name != null && (provider != null || home.balanced))
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacing2xs,
            children: [
              if (home.balanced)
                GlyphSlot(
                  icon: tokens.icons.vpnLock,
                  size: TvLayout.statusGlyph,
                  color: colors.mutedFg,
                ),
              Text(
                switch ((pooledGroup, provider)) {
                  (final pooled?, _) => serverGroupTitle(translations, pooled),
                  (_, final provider?) => providerDisplayName(
                    translations,
                    provider,
                  ),
                  _ => translations.serverSelection.auto.allProviders,
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
              ),
            ],
          ),
        SizedBox(
          height: ConnectionStatus.trafficHeight * metrics.scale,
          child:
              stats == null || reconnecting
                  ? null
                  : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: metrics.spacingMd,
                    children: [
                      _Traffic(
                        icon: tokens.icons.download,
                        value: formatBytes(stats.downloadBytes, units),
                      ),
                      _Traffic(
                        icon: tokens.icons.upload,
                        value: formatBytes(stats.uploadBytes, units),
                      ),
                    ],
                  ),
        ),
      ],
    );
    // The address's reach ends with this block, and Connect stands right
    // above it: with no server named, the block alone is under a finger's 48.
    return statusLine.address == null || metrics.isDesktopScope
        ? status
        : ConstrainedBox(
          constraints: BoxConstraints(minHeight: metrics.iconButtonHit),
          child: status,
        );
  }
}

class _Traffic extends StatelessWidget {
  const _Traffic({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        GlyphSlot(
          icon: icon,
          size: TvLayout.statusGlyph,
          color: tokens.colors.strongMuted,
        ),
        Text(
          value,
          maxLines: 1,
          style: tokens.typography.codeS.copyWith(
            color: tokens.colors.strongMuted,
          ),
        ),
      ],
    );
  }
}
