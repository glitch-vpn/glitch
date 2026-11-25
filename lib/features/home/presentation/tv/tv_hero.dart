// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format/units.dart';
import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/connect_button.dart';
import '../../../../core/ui/connection_status.dart';
import '../../../../core/ui/country_flag.dart';
import '../../../../core/ui/glyph_slot.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_running_text.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/live_session.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/home_notifier.dart';
import '../../application/live_node.dart';
import '../connect_press.dart';

/// K33's hero under the lead's head: the mascot at D 140 with its focus in the
/// visor's shape, and under it what it will connect or has connected. Only the
/// mascot is pressable.
class TvHero extends ConsumerWidget {
  const TvHero({
    required this.mascotFocus,
    required this.mascotFocused,
    required this.onChooseServer,
    required this.onAddConfig,
    required this.onKeyEvent,
    this.dimmed = false,
    this.animateMascot = true,
    this.mascotSeed,
    super.key,
  });

  final FocusNode mascotFocus;

  /// The D-pad is on the mascot, as the page's focus hub reads it.
  final bool mascotFocused;

  /// A press with nothing selected: the choice is on the same page, so the
  /// page moves the focus to it.
  final VoidCallback onChooseServer;
  final VoidCallback onAddConfig;

  /// The arrows on the mascot.
  final KeyEventResult Function(KeyEvent event) onKeyEvent;

  /// The no-servers Home: the mascot rests at 60 % and takes no focus.
  final bool dimmed;

  /// A golden holds the live mascot still at a seed's frame.
  final bool animateMascot;
  final int? mascotSeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(connectionPhaseProvider);
    final translations = context.t;
    final groupsState = ref.watch(serverGroupsProvider());
    final collecting =
        ref.watch(coreCollectingProvider) ||
        (!groupsState.hasValue && !groupsState.hasError);
    final scale = context.tokens.metrics.scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: context.tokens.metrics.spacing2xs,
      children: [
        TvKeyRelay(
          onKeyEvent: onKeyEvent,
          child: ConnectButton(
            phase: phase,
            dimmed: dimmed,
            label: visorLabel(translations, phase),
            mascotWidth: TvLayout.mascotWidth,
            animate: animateMascot,
            mascotSeed: mascotSeed,
            remoteFocus: dimmed || collecting ? null : mascotFocus,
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
            width: TvLayout.leadWidth * scale,
            child: _Status(
              collecting: collecting,
              mascotFocused: mascotFocused,
            ),
          ),
      ],
    );
  }
}

class _Status extends ConsumerWidget {
  const _Status({required this.collecting, required this.mascotFocused});

  final bool collecting;

  /// The name under the mascot runs while the D-pad is on the mascot, as a
  /// row's name runs while the D-pad is on the row.
  final bool mascotFocused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final phase = ref.watch(connectionPhaseProvider);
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

    final status = switch (phase) {
      ConnectionPhase.connected => translations.connectionInfo.state.connected,
      ConnectionPhase.connecting =>
        translations.connectionInfo.state.connecting,
      ConnectionPhase.disconnecting =>
        translations.connectionInfo.state.disconnecting,
      ConnectionPhase.disconnected =>
        collecting
            ? translations.home.status.collecting
            : translations.home.status.notConnected,
      ConnectionPhase.error => translations.connectionInfo.state.error,
    };
    final stats =
        phase == ConnectionPhase.connected
            ? ref.watch(reportedStatsProvider)
            : null;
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacing2xs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacingXs,
          children: [
            Text(
              status,
              maxLines: 1,
              style: tokens.typography.bodyS.copyWith(
                color:
                    phase == ConnectionPhase.error
                        ? colors.dangerFg
                        : colors.mutedFg,
              ),
            ),
            if (stats != null)
              Text(
                formatDuration(stats.durationMs),
                maxLines: 1,
                style: tokens.typography.codeS.copyWith(
                  color: colors.accentGreenFg,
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
                  running: mascotFocused,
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
              stats == null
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
