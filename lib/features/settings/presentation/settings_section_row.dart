// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icons.dart';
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
    SettingsSection.announcements => labels.announcementsSection,
    SettingsSection.about => labels.aboutSection,
  };
}

/// A section's row in the lead: its glyph and its name on one line.
class SettingsSectionRow extends StatelessWidget {
  const SettingsSectionRow({
    required this.section,
    required this.tone,
    super.key,
  });

  final SettingsSection section;

  /// The colour of the glyph and the name.
  final Color tone;

  static const _glyphSize = 16.0;

  IconData _glyph(AppIcons icons) {
    return switch (section) {
      SettingsSection.interface => icons.interfaceSection,
      SettingsSection.connection => icons.globe,
      SettingsSection.routing => icons.routing,
      SettingsSection.announcements => icons.notifications,
      SettingsSection.about => icons.details,
    };
  }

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
          GlyphSlot(icon: _glyph(tokens.icons), size: _glyphSize, color: tone),
          Expanded(
            child: Text(
              settingsSectionLabel(context.t, section),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.rowTitle.copyWith(color: tone),
            ),
          ),
        ],
      ),
    );
  }
}
