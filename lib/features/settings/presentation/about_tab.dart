// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

/// K20's About tab: the app's version and each engine's in one list, copyable,
/// and under it the Support row. The column is 400 wide in the simple and the
/// advanced window alike.
class AboutTab extends ConsumerWidget {
  const AboutTab({this.onCollectDiagnostics, super.key});

  static const column = 400.0;

  /// Opens the diagnostics wizard. The Support row is not drawn without it.
  final VoidCallback? onCollectDiagnostics;

  static const _appName = 'Glitch VPN';
  static const _xrayName = 'Xray-Core';
  static const _mihomoName = 'Mihomo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final versions = ref.watch(coreVersionsProvider).value;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: column * metrics.scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacingLg,
          children: [
            AboutVersions(
              versions: [
                (name: _appName, version: ref.watch(appVersionProvider)),
                (name: _xrayName, version: versions?.xrayCore),
                (name: _mihomoName, version: versions?.mihomo),
              ],
            ),
            if (onCollectDiagnostics case final collect?)
              SupportRow(onCollectDiagnostics: collect),
          ],
        ),
      ),
    );
  }
}

/// The versions as one F19 block. A version that is null reads «ver. —» and
/// has nothing to copy.
class AboutVersions extends StatelessWidget {
  const AboutVersions({required this.versions, super.key});

  final List<({String name, String? version})> versions;

  @override
  Widget build(BuildContext context) => GlitchSettingsGroup(
    children: [
      for (final entry in versions)
        _VersionRow(name: entry.name, version: entry.version),
    ],
  );
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({required this.name, required this.version});

  final String name;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final about = context.t.settings.about;
    final known = version;

    return SizedBox(
      height: metrics.listRow,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: metrics.spacingSm,
          // The copy button's own gap to the row's edge, equal above and beside.
          end: (metrics.listRow - metrics.iconButton) / 2,
        ),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.rowTitle.copyWith(color: colors.fg),
              ),
            ),
            Text(
              about.version(version: known ?? '—'),
              maxLines: 1,
              softWrap: false,
              style: tokens.typography.codeS.copyWith(
                color: known == null ? colors.mutedFg : colors.strongMuted,
              ),
            ),
            if (known != null)
              GlitchButton.icon(
                icon: tokens.icons.copy,
                semanticLabel: context.t.accessibility.copy,
                confirmsCopy: true,
                onPressed: () => Clipboard.setData(ClipboardData(text: known)),
              )
            else
              SizedBox(width: metrics.iconButton),
          ],
        ),
      ),
    );
  }
}

/// The entry to diagnostics for a provider's support: one 40 row in the
/// versions' column, the F1 secondary at its end.
class SupportRow extends StatelessWidget {
  const SupportRow({required this.onCollectDiagnostics, super.key});

  final VoidCallback onCollectDiagnostics;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final about = context.t.settings.about;

    return GlitchSettingsGroup(
      children: [
        SizedBox(
          height: metrics.listRow,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: metrics.spacingSm,
              end: metrics.spacing2xs,
            ),
            child: Row(
              spacing: metrics.spacingSm,
              children: [
                Expanded(
                  child: Text(
                    about.support,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.rowTitle.copyWith(
                      color: tokens.colors.fg,
                    ),
                  ),
                ),
                GlitchButton.secondary(
                  label: about.collectDiagnostics,
                  onPressed: onCollectDiagnostics,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
