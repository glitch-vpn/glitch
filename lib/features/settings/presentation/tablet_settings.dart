// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/settings_column.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_sheet.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/settings_section.dart';
import 'about_tab.dart';
import 'notifications_section.dart';
import 'preferences_scope.dart';
import 'routing_settings_body.dart';
import 'autostart_block.dart';
import 'connection_mode_block.dart';
import 'settings_blocks.dart';
import 'system_state_rows.dart';
import 'settings_section_row.dart';

/// The lead column: a row for each section, a tap shows it.
class TabletSettingsSections extends ConsumerWidget {
  const TabletSettingsSections({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(settingsSectionsProvider);
    final shown = ref.watch(shownSettingsSectionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingXs,
      children: [
        for (final section in sections)
          _SectionTap(
            section: section,
            shown: section == shown,
            onTap:
                () => ref
                    .read(requestedSettingsSectionProvider.notifier)
                    .request(section),
          ),
      ],
    );
  }
}

class _SectionTap extends StatelessWidget {
  const _SectionTap({
    required this.section,
    required this.shown,
    required this.onTap,
  });

  final SettingsSection section;
  final bool shown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Semantics(
      button: true,
      selected: shown,
      child: GlitchSurface(
        calm: colors.bg,
        hovered: colors.surface2,
        pressed: colors.surface3,
        selected: shown,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
            ),
        child: SettingsSectionRow(
          section: section,
          tone: shown ? colors.fg : colors.strongMuted,
        ),
      ),
    );
  }
}

/// The detail: the shown section's blocks as the phone draws them, in a column
/// at the start of the main column, so a row's toggler stays near its label.
class TabletSettingsDetail extends ConsumerWidget {
  const TabletSettingsDetail({
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;
  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final shown = ref.watch(shownSettingsSectionProvider);

    return PreferencesScope(
      builder: (preferences) {
        void openMode() => ref
            .read(requestedSettingsSectionProvider.notifier)
            .request(SettingsSection.interface);
        final frame = ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: tabletSettingsColumnWidth * metrics.scale,
          ),
          child:
              shown == SettingsSection.routing && preferences.desktopAdvanced
                  ? RoutingSettingsBody(onOpenMode: openMode)
                  : GlitchFadeOverMore(
                    ground: context.tokens.colors.bg,
                    clearsFocus: true,
                    child: GlitchRevealKeyboardFocus(
                      child: SingleChildScrollView(
                        // Each section is its own scroll, from its start.
                        key: ValueKey(shown),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: metrics.spacingLg,
                          children: switch (shown) {
                            SettingsSection.interface => [
                              GeneralBlock(
                                advanced: preferences.desktopAdvanced,
                              ),
                              InterfaceBlock(
                                preferences: preferences,
                                readLauncherIdentity: readLauncherIdentity,
                                selectLauncherIdentity: selectLauncherIdentity,
                              ),
                            ],
                            SettingsSection.notifications => [
                              const NotificationsBlock(),
                              if (ref
                                  .watch(systemConsentsProvider)
                                  .offersStatusNotification)
                                GlitchSection(
                                  title:
                                      context
                                          .t
                                          .settings
                                          .notifications
                                          .systemSection,
                                  children: const [SystemNotificationsBlock()],
                                ),
                            ],
                            SettingsSection.connection => [
                              if (ref
                                  .watch(systemConsentsProvider)
                                  .offersStatusNotification)
                                const SystemStateRows(),
                              const ConnectionModeBlock(),
                              const AutostartBlock(),
                              ConnectionBlock(preferences: preferences),
                            ],
                            SettingsSection.routing => [
                              RoutingSettingsBody(onOpenMode: openMode),
                            ],
                            SettingsSection.about => [
                              AboutTab(
                                onCollectDiagnostics: onCollectDiagnostics,
                                onReceiveFromTv: onReceiveFromTv,
                              ),
                            ],
                          },
                        ),
                      ),
                    ),
                  ),
        );
        return Align(alignment: Alignment.topLeft, child: frame);
      },
    );
  }
}
