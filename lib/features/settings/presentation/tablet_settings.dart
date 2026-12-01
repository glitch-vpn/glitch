// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/settings_column.dart';
import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../application/announcement_switches.dart';
import '../application/tv_settings_section.dart';
import 'announcement_switches_section.dart';
import 'preferences_scope.dart';
import 'routing_settings_body.dart';
import 'settings_blocks.dart';
import 'settings_section_labels.dart';

/// The sections of K36's Settings, in the order the lead lists them: Interface,
/// Announcements while a provider has a subscription, Connection, Routing and
/// About. Routing, a screen of its own on the phone, is a section here, since
/// a list with its detail has no level to push a screen onto.
List<TvSettingsSection> tabletSettingsSections(WidgetRef ref) => [
  TvSettingsSection.interface,
  if (ref.watch(announcementSwitchesProvider).isNotEmpty)
    TvSettingsSection.announcements,
  TvSettingsSection.connection,
  TvSettingsSection.routing,
  TvSettingsSection.about,
];

/// The section the detail shows, which the television's Settings keeps too, so
/// a window that turns to the phone's shell and back finds it open.
TvSettingsSection shownTabletSection(
  WidgetRef ref,
  List<TvSettingsSection> sections,
) {
  final shown = ref.watch(shownTvSettingsSectionProvider);
  return sections.contains(shown) ? shown : sections.first;
}

/// The lead column: a row of 48 for each section, a tap shows it.
class TabletSettingsSections extends ConsumerWidget {
  const TabletSettingsSections({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = tabletSettingsSections(ref);
    final shown = shownTabletSection(ref, sections);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacing2xs,
      children: [
        for (final section in sections)
          _SectionRow(
            section: section,
            shown: section == shown,
            onTap:
                () => ref
                    .read(shownTvSettingsSectionProvider.notifier)
                    .show(section),
          ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.section,
    required this.shown,
    required this.onTap,
  });

  final TvSettingsSection section;
  final bool shown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final (icon, label) = section.glyphAndLabel(context);
    final tone = shown ? colors.fg : colors.strongMuted;

    return Semantics(
      button: true,
      selected: shown,
      child: GlitchSurface(
        calm: colors.bg,
        selected: shown,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(metrics.roundCard),
            ),
        child: Container(
          height: metrics.listRow,
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
          child: Row(
            spacing: metrics.spacingSm,
            children: [
              GlyphSlot(icon: icon, size: TvLayout.sectionGlyph, color: tone),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.rowTitle.copyWith(color: tone),
                ),
              ),
            ],
          ),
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
    final sections = tabletSettingsSections(ref);
    final shown = shownTabletSection(ref, sections);

    return PreferencesScope(
      builder:
          (preferences) => Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: settingsColumnWidth * metrics.scale,
              ),
              child: GlitchRevealKeyboardFocus(
                child: SingleChildScrollView(
                  // Each section is its own scroll, from its start.
                  key: ValueKey(shown),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: metrics.spacingLg,
                    children: switch (shown) {
                      TvSettingsSection.interface => [
                        InterfaceBlock(
                          preferences: preferences,
                          readLauncherIdentity: readLauncherIdentity,
                          selectLauncherIdentity: selectLauncherIdentity,
                        ),
                      ],
                      TvSettingsSection.announcements =>
                        announcementSwitchesSection(ref, titled: false),
                      TvSettingsSection.connection => [
                        ConnectionBlock(preferences: preferences),
                      ],
                      TvSettingsSection.routing => [
                        RoutingSettingsBody(
                          onOpenMode:
                              () => ref
                                  .read(shownTvSettingsSectionProvider.notifier)
                                  .show(TvSettingsSection.interface),
                        ),
                      ],
                      TvSettingsSection.about => [
                        AboutBlocks(
                          titled: false,
                          onCollectDiagnostics: onCollectDiagnostics,
                          onReceiveFromTv: onReceiveFromTv,
                        ),
                      ],
                    },
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
