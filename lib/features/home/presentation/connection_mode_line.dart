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
import 'home_status_line.dart';
import 'permission_flow.dart';

/// The last line of the advanced details column: the connection mode, and the
/// address while a proxy is listening, under the chip where the column is too
/// narrow for both. A pick is stored, and the shell that watches the stored
/// mode replaces the session that is up. The stored mode picked over a session
/// in another, as a refused change leaves it, asks for that again.
class ConnectionModeLine extends ConsumerWidget {
  const ConnectionModeLine({super.key});

  static const lineHeight = 40.0;
  static const chipHeight = 24.0;

  /// Above and below the chip, so the line grows with a second row.
  static const verticalPadding = (lineHeight - chipHeight) / 2;
  static const chipGlyphSize = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final mode = ref.watch(statusModeProvider);
    final line = watchHomeStatusLine(ref, translations);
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
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: metrics.spacingMd,
            vertical: verticalPadding * metrics.scale,
          ),
          child: Wrap(
            spacing: metrics.spacingXs,
            runSpacing: metrics.spacing2xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ModeChip(
                label: proxyModeWord(translations, mode),
                modes: [
                  for (final mode in modes)
                    (mode, proxyModeWord(translations, mode)),
                ],
                selected: mode,
                onPick: (mode) => _choose(context, ref, mode),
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

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    ConnectionMode mode,
  ) async {
    if (ref.read(preferencesProvider).value?.connectionMode == mode) {
      // A start under way already reads this mode.
      if (ref.read(statusModeProvider) != mode &&
          !ref.read(sessionStartProvider).underway) {
        applyChosenMode(context, ref, mode);
      }
      return;
    }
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
          (context, open, toggle) => Semantics(
            container: true,
            button: true,
            expanded: open,
            label: context.t.proxy.mode.title,
            value: label,
            child: GlitchSurface(
              calm: colors.bg,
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
                        size: ConnectionModeLine.chipGlyphSize,
                        color: colors.strongMuted,
                      ),
                      Flexible(
                        child: ExcludeSemantics(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.labelS.copyWith(
                              color: colors.strongMuted,
                            ),
                          ),
                        ),
                      ),
                      GlyphSlot(
                        icon:
                            open
                                ? tokens.icons.chevronUp
                                : tokens.icons.chevronDown,
                        size: ConnectionModeLine.chipGlyphSize,
                        color: colors.strongMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
