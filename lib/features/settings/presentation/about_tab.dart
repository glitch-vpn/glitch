// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../../licences/presentation/licences_panel.dart';
import 'rule_labels.dart';

/// K20's About tab: the app's version and each engine's in one list, copyable,
/// and under it the Support row and the open-source licences' row, in the
/// page's column.
class AboutTab extends ConsumerWidget {
  const AboutTab({this.onCollectDiagnostics, this.onReceiveFromTv, super.key});

  /// Opens the diagnostics wizard. The Support row is not drawn without it, and
  /// its button is disabled while no provider has servers to check.
  final VoidCallback? onCollectDiagnostics;

  /// Opens Receive from TV. Without it the row is not drawn.
  final VoidCallback? onReceiveFromTv;

  static const appName = 'Glitch VPN';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final versions = ref.watch(coreVersionsProvider).value;

    return Column(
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
          SupportGroup(
            onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
          ),
        if (onReceiveFromTv case final receive?)
          ReceiveFromTvGroup(onOpen: receive),
        const LicencesGroup(),
      ],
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
  (name: engineName(VpnEngine.xray), version: versions?.xrayCore),
  (name: engineName(VpnEngine.mihomo), version: versions?.mihomo),
];

/// The versions as one F19 block of value rows. A version that is null reads
/// «—» and has nothing to copy.
class AboutVersions extends StatelessWidget {
  const AboutVersions({
    required this.versions,
    this.copyable = true,
    super.key,
  });

  final List<({String name, String? version})> versions;

  /// False on the television, where a remote has nothing to paste a version
  /// into (K35).
  final bool copyable;

  @override
  Widget build(BuildContext context) => GlitchSettingsGroup(
    children: [
      for (final entry in versions)
        _VersionRow(
          name: entry.name,
          version: entry.version,
          copyable: copyable,
        ),
    ],
  );
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({
    required this.name,
    required this.version,
    required this.copyable,
  });

  final String name;
  final String? version;
  final bool copyable;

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
        if (known != null && copyable)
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

/// The Support row (K20, NM2, NS7): an F19 group of one row, `support_agent`,
/// the label, and the F1 secondary at its end, compact on the phone.
class SupportGroup extends StatelessWidget {
  const SupportGroup({required this.onCollectDiagnostics, super.key});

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
            size:
                context.shellMode.isDesktop
                    ? GlitchButtonSize.regular
                    : GlitchButtonSize.compact,
            onPressed: onCollectDiagnostics,
          ),
        ),
      ],
    );
  }
}

/// The entry to what a TV sends (K20, K38): an F19 group of one link row, under
/// Support. It opens Receive from TV.
class ReceiveFromTvGroup extends StatelessWidget {
  const ReceiveFromTvGroup({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => GlitchSettingsGroup(
    children: [
      GlitchSettingsRow(
        icon: context.tokens.icons.device,
        label: context.t.deviceLink.receiveFromTv,
        trail: GlitchRowTrail.link,
        onTap: onOpen,
      ),
    ],
  );
}

/// The entry to the open-source licences (K20): an F19 group of one link row,
/// the About tab's last.
class LicencesGroup extends StatelessWidget {
  const LicencesGroup({super.key});

  @override
  Widget build(BuildContext context) => GlitchSettingsGroup(
    children: [
      GlitchSettingsRow(
        icon: context.tokens.icons.description,
        label: context.t.settings.about.licences.title,
        trail: GlitchRowTrail.link,
        onTap: () => showLicencesPanel(context),
      ),
    ],
  );
}
