// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/proxy_session.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';

/// The last line of the advanced details column: the connection mode, and the
/// address while a proxy is listening. A pick is stored; a session that is
/// already up is replaced by the shell that watches the stored mode.
class ConnectionModeLine extends ConsumerWidget {
  const ConnectionModeLine({super.key});

  static const lineHeight = 40.0;
  static const chipHeight = 24.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final phase = ref.watch(connectionPhaseProvider);
    final chosen =
        ref.watch(preferencesProvider).value?.connectionMode ??
        ConnectionMode.vpn;
    final displayedMode =
        phase == ConnectionPhase.connected
            ? ref.watch(runningSessionModeProvider) ?? chosen
            : chosen;
    final line = proxyStatusLine(
      translations: translations,
      phase: phase,
      chosen: chosen,
      running: ref.watch(runningProxyProvider),
      collecting: ref.watch(homeCollectingProvider),
      reconnecting: ref.watch(linkLostProvider),
    );
    final modes = [
      ConnectionMode.vpn,
      ConnectionMode.proxy,
      if (defaultTargetPlatform == TargetPlatform.windows)
        ConnectionMode.systemProxy,
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.border, width: metrics.scale),
        ),
      ),
      child: SizedBox(
        height: lineHeight * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
          child: Row(
            spacing: metrics.spacingXs,
            children: [
              _ModeChip(
                label: proxyModeWord(translations, displayedMode),
                modes: [
                  for (final mode in modes)
                    (mode, proxyModeWord(translations, mode)),
                ],
                selected: displayedMode,
                onPick: (mode) => _store(context, ref, mode),
              ),
              if (line.address case final address?)
                ProxyAddressLink(
                  address: address,
                  onPressed: () => showProxyAccess(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _store(
    BuildContext context,
    WidgetRef ref,
    ConnectionMode mode,
  ) async {
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(settingsRepositoryProvider)
        .setConnectionMode(mode);
    report(result);
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.modes,
    required this.selected,
    required this.onPick,
  });

  final String label;
  final List<(ConnectionMode, String)> modes;
  final ConnectionMode selected;
  final ValueChanged<ConnectionMode> onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return GlitchMenuAnchor(
      panelBuilder:
          (context, handle) => GlitchMenuPanel(
            children: [
              for (final (mode, name) in modes)
                GlitchMenuRow(
                  label: name,
                  checked: mode == selected,
                  autofocus: handle.opensByKeyboard && mode == selected,
                  onTap: () => handle.choose(() => onPick(mode)),
                ),
            ],
          ),
      triggerBuilder:
          (context, open, toggle) => GlitchSurface(
            calm: colors.bg,
            hovered: colors.surface,
            pressed: colors.surface,
            ring: open ? colors.fg : colors.strongMuted,
            focus: GlitchSurfaceFocus.outside,
            onTap: toggle,
            decoration:
                (fill, _) => BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(metrics.roundControl),
                ),
            child: SizedBox(
              height: ConnectionModeLine.chipHeight * metrics.scale,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingXs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: metrics.spacing2xs,
                  children: [
                    GlyphSlot(
                      icon: tokens.icons.ipAddress,
                      size: 12,
                      color: colors.strongMuted,
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      style: tokens.typography.labelS.copyWith(
                        color: colors.strongMuted,
                      ),
                    ),
                    GlyphSlot(
                      icon:
                          open
                              ? tokens.icons.chevronUp
                              : tokens.icons.chevronDown,
                      size: 12,
                      color: colors.strongMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
