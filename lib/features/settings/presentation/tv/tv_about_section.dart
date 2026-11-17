// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../data/data_providers.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../../licences/presentation/tv_licences_screen.dart';
import '../about_tab.dart';

/// K35's About: the versions with no copy buttons, since a remote has nothing
/// to paste them into and the versions are not stops; Support, whose one button
/// holds the D-pad; and the open-source licences, which open their own screen.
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TvLayout.bandGap * tokens.metrics.scale,
      children: [
        AboutVersions(
          copyable: false,
          versions: aboutVersionEntries(
            appVersion: ref.watch(appVersionProvider),
            coreName: about.core,
            versions: versions,
          ),
        ),
        if (collect != null)
          GlitchSettingsGroup(
            unclipped: true,
            children: [
              GlitchSettingsRow(
                icon: tokens.icons.supportAgent,
                label: about.support,
                fill: Colors.transparent,
                control: TvFocusBox(
                  label: about.collectDiagnostics,
                  radius: tokens.metrics.roundControl,
                  enabled: hasServersToCheck(ref),
                  onSelect: collect,
                  builder:
                      (context, focused) => GlitchButton.secondary(
                        label: about.collectDiagnostics,
                        onPressed: hasServersToCheck(ref) ? collect : null,
                      ),
                ),
              ),
            ],
          ),
        GlitchSettingsGroup(
          unclipped: true,
          children: [
            TvSettingsRow(
              icon: tokens.icons.description,
              label: about.licences.title,
              trail: GlitchRowTrail.link,
              onSelect: () => pushTvLicences(context),
            ),
          ],
        ),
      ],
    );
  }
}
