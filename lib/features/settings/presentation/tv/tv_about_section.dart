// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_settings_group.dart'
    show GlitchRowTrail, GlitchSettingsValueRow;
import '../../../../core/utils/documentation_addresses.dart';
import '../../../../data/data_providers.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../../licences/presentation/tv/tv_licences_screen.dart';
import '../about_tab.dart';
import '../app_update_row.dart';

/// K35's About, a plain list: the versions with no copy buttons, since a remote
/// has nothing to paste them into and the versions are not stops; the Telegram
/// group written out, also not a stop, since a television has no browser to
/// hand the address to; Collect diagnostics, which opens the wizard's screens;
/// and the open-source licences, which open their own screen.
class TvAboutSection extends ConsumerWidget {
  const TvAboutSection({this.onCollectDiagnostics, super.key});

  /// Opens the diagnostics wizard. Without it the Support row is not drawn.
  final VoidCallback? onCollectDiagnostics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final about = context.t.settings.about;
    final versions = ref.watch(coreVersionsProvider).value;
    final collect = onCollectDiagnostics;

    return TvList(
      children: [
        const TvAppUpdateRow(),
        for (final entry in aboutVersionEntries(
          appName: context.t.appName,
          appVersion: ref.watch(appVersionProvider),
          coreName: about.core,
          versions: versions,
        ))
          AboutVersionRow.readOnly(name: entry.name, version: entry.version),
        GlitchSettingsValueRow(
          label: about.telegramGroup,
          child: Text(
            DocumentationAddresses.communityGroupShown,
            style: tokens.typography.codeS.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
        ),
        if (collect != null)
          TvSettingsRow(
            icon: tokens.icons.supportAgent,
            label: about.collectDiagnostics,
            trail: GlitchRowTrail.link,
            enabled: hasServersToCheck(ref),
            onSelect: collect,
          ),
        TvSettingsRow(
          icon: tokens.icons.description,
          label: about.licences.title,
          trail: GlitchRowTrail.link,
          onSelect: () => pushTvLicences(context),
        ),
      ],
    );
  }
}
