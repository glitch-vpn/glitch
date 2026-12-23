// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/glitch_inbox_card.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../i18n/translations.g.dart';
import '../application/settings_section.dart';

/// The name of a settings section, as the lead lists it and a level opened from
/// it shows it above its title.
String settingsSectionLabel(Translations t, SettingsSection section) {
  final labels = t.settings;
  return switch (section) {
    SettingsSection.interface => labels.interfaceSection,
    SettingsSection.connection => labels.tab.connection,
    SettingsSection.routing => labels.routing.title,
    SettingsSection.notifications => t.notificationCentre.title,
    SettingsSection.about => labels.aboutSection,
  };
}

IconData settingsSectionIcon(AppIcons icons, SettingsSection section) {
  return switch (section) {
    SettingsSection.interface => icons.interfaceSection,
    SettingsSection.connection => icons.connectionMode,
    SettingsSection.routing => icons.routing,
    SettingsSection.notifications => icons.notifications,
    SettingsSection.about => icons.details,
  };
}

/// A section's row in the lead: its glyph and its name on one line.
class SettingsSectionRow extends StatelessWidget {
  const SettingsSectionRow({
    required this.section,
    required this.tone,
    this.unread = false,
    super.key,
  });

  final SettingsSection section;

  /// The colour of the glyph and the name.
  final Color tone;
  final bool unread;

  static const _glyphSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Container(
      height: metrics.listRow,
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          GlyphSlot(
            icon: settingsSectionIcon(tokens.icons, section),
            size: _glyphSize,
            color: tone,
          ),
          Expanded(
            child: Row(
              spacing: metrics.spacingXs,
              children: [
                Flexible(
                  child: Text(
                    settingsSectionLabel(context.t, section),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.rowTitle.copyWith(color: tone),
                  ),
                ),
                if (unread)
                  Container(
                    width: GlitchInboxCard.dotSize * metrics.scale,
                    height: GlitchInboxCard.dotSize * metrics.scale,
                    decoration: BoxDecoration(
                      color: tokens.colors.accentPink,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
