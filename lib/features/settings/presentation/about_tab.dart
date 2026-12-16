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
import '../../../core/ui/measure_line_width.dart';
import '../../../core/utils/documentation_addresses.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../../licences/presentation/licences_panel.dart';
import 'app_update_row.dart';
import 'rule_labels.dart';

/// K20's About: the update row, the versions, then [AboutGroups], in one
/// column. The phone's section, the tablet's section and the desktop's tab
/// draw this.
class AboutTab extends ConsumerWidget {
  const AboutTab({this.onCollectDiagnostics, this.onReceiveFromTv, super.key});

  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [
        const AppUpdateGroup(),
        const AboutVersionsBlock(),
        AboutGroups(
          onCollectDiagnostics: onCollectDiagnostics,
          onReceiveFromTv: onReceiveFromTv,
        ),
      ],
    );
  }
}

/// The app's and each engine's version as one F19 block, read from the core.
class AboutVersionsBlock extends ConsumerWidget {
  const AboutVersionsBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AboutVersions(
    versions: aboutVersionEntries(
      appName: context.t.appName,
      appVersion: ref.watch(appVersionProvider),
      coreName: context.t.settings.about.core,
      versions: ref.watch(coreVersionsProvider).value,
    ),
  );
}

/// What stands under the versions: the Support row, Receive from TV where the
/// shell gives it, and the links' block.
class AboutGroups extends ConsumerWidget {
  const AboutGroups({
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  /// Opens the diagnostics wizard. The Support row is not drawn without it, and
  /// its button is disabled while no provider has servers to check.
  final VoidCallback? onCollectDiagnostics;

  /// Opens Receive from TV. Without it the row is not drawn.
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [
        if (onCollectDiagnostics case final collect?)
          SupportGroup(
            onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
          ),
        if (onReceiveFromTv case final receive?)
          ReceiveFromTvGroup(onOpen: receive),
        const AboutLinksGroup(),
      ],
    );
  }
}

/// The rows of the versions' list: the app, then the core's own release tag,
/// then each engine. An older core reports no tag of its own, and its row is
/// left out rather than drawn with a dash.
List<({String name, String? version})> aboutVersionEntries({
  required String appName,
  required String? appVersion,
  required String coreName,
  required CoreVersions? versions,
}) => [
  (name: appName, version: appVersion),
  if (versions?.core case final core?) (name: coreName, version: core),
  (name: engineName(VpnEngine.xray), version: versions?.xrayCore),
  (name: engineName(VpnEngine.mihomo), version: versions?.mihomo),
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
        AboutVersionRow(name: entry.name, version: entry.version),
    ],
  );
}

/// One version as F19's value row, with a button to copy it once it is known.
class AboutVersionRow extends StatelessWidget {
  const AboutVersionRow({required this.name, required this.version, super.key})
    : _copyable = true;

  /// The row of a television's list, which has no copy button: a remote has
  /// nothing to paste a version into.
  const AboutVersionRow.readOnly({
    required this.name,
    required this.version,
    super.key,
  }) : _copyable = false;

  final String name;
  final String? version;
  final bool _copyable;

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
        if (known != null && _copyable)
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
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final compact = !context.shellMode.isDesktopScope;
    final button = GlitchButton.secondary(
      label: about.collectDiagnostics,
      size: compact ? GlitchButtonSize.compact : GlitchButtonSize.regular,
      onPressed: onCollectDiagnostics,
    );
    final inlineWidth =
        measureLineWidth(context, about.support, tokens.typography.rowTitle) +
        measureLineWidth(
          context,
          about.collectDiagnostics,
          compact ? tokens.typography.labelS : tokens.typography.label,
        ) +
        GlitchSettingsRow.iconSize * metrics.scale +
        4 * metrics.spacingSm +
        2 * (compact ? metrics.controlPadCompact : metrics.controlPad);

    return GlitchSettingsGroup(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final inline = constraints.maxWidth >= inlineWidth;
            return GlitchSettingsRow(
              icon: tokens.icons.supportAgent,
              label: about.support,
              control: inline ? button : null,
              child:
                  inline
                      ? null
                      : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: button,
                      ),
            );
          },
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

/// About's last block (K20): the Telegram group over the open-source licences.
/// The group's tap hands the address to the system, which opens it.
class AboutLinksGroup extends StatelessWidget {
  const AboutLinksGroup({super.key});

  @override
  Widget build(BuildContext context) {
    final about = context.t.settings.about;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: context.tokens.icons.telegram,
          label: about.telegramGroup,
          trail: GlitchRowTrail.external,
          onTap:
              () => openExternalUrl(DocumentationAddresses.communityGroupUrl),
        ),
        GlitchSettingsRow(
          icon: context.tokens.icons.description,
          label: about.licences.title,
          trail: GlitchRowTrail.link,
          onTap: () => showLicencesPanel(context),
        ),
      ],
    );
  }
}
