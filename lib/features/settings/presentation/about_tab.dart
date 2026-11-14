// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show CoreVersions;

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

  /// Opens the diagnostics wizard. The Support row is not drawn without it, and
  /// its button is disabled while no provider has servers to check.
  final VoidCallback? onCollectDiagnostics;

  static const appName = 'Glitch VPN';
  static const xrayName = 'Xray-Core';
  static const mihomoName = 'Mihomo';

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
              versions: aboutVersionEntries(
                appVersion: ref.watch(appVersionProvider),
                coreName: context.t.settings.about.core,
                versions: versions,
              ),
            ),
            if (onCollectDiagnostics case final collect?)
              SupportRow(
                onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// The rows of the versions' list: the app, then the core's own release tag,
/// then each engine. An older core reports no tag of its own, and its row is
/// left out rather than drawn with a dash.
List<({String name, String? version})> aboutVersionEntries({
  required String? appVersion,
  required String coreName,
  required CoreVersions? versions,
}) => [
  (name: AboutTab.appName, version: appVersion),
  if (versions?.core case final core?) (name: coreName, version: core),
  (name: AboutTab.xrayName, version: versions?.xrayCore),
  (name: AboutTab.mihomoName, version: versions?.mihomo),
];

/// The versions as one F19 block of value rows. A version that is null reads
/// «—» and has nothing to copy.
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
    final known = version;

    // The core reports a Go module version, long and without spaces, so it is
    // the row's second line and wraps rather than sharing the name's.
    return GlitchSettingsValueRow(
      label: name,
      actions: [
        if (known != null)
          GlitchButton.icon(
            icon: tokens.icons.copy,
            semanticLabel: context.t.accessibility.copy,
            confirmsCopy: true,
            onPressed: () => Clipboard.setData(ClipboardData(text: known)),
          ),
      ],
      child: Text(
        known ?? '—',
        style: tokens.typography.codeS.copyWith(
          color: known == null ? colors.mutedFg : colors.strongMuted,
        ),
      ),
    );
  }
}

/// Whether any provider has a server a diagnostics run could check.
bool hasServersToCheck(WidgetRef ref) =>
    ref.watch(providersWithServersProvider)?.isNotEmpty ?? false;

/// The phone's Support row (K20, NM2): an F19 group of one row, `support_agent`,
/// the label, and the F1 secondary compact at its end.
class PhoneSupportGroup extends StatelessWidget {
  const PhoneSupportGroup({required this.onCollectDiagnostics, super.key});

  /// Null disables the button.
  final VoidCallback? onCollectDiagnostics;

  @override
  Widget build(BuildContext context) {
    final about = context.t.settings.about;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: context.tokens.icons.supportAgent,
          label: about.support,
          control: GlitchButton.secondary(
            label: about.collectDiagnostics,
            size: GlitchButtonSize.compact,
            onPressed: onCollectDiagnostics,
          ),
        ),
      ],
    );
  }
}

/// The entry to diagnostics for a provider's support: one 40 row in the
/// versions' column, the F1 secondary at its end.
class SupportRow extends StatelessWidget {
  const SupportRow({required this.onCollectDiagnostics, super.key});

  /// Null disables the button.
  final VoidCallback? onCollectDiagnostics;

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
