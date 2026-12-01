// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../i18n/translations.g.dart';
import '../application/tv_settings_section.dart';

/// What a section of Settings is called and drawn with in the lead column, on
/// the television and the tablet alike.
extension SettingsSectionLabels on TvSettingsSection {
  (IconData, String) glyphAndLabel(BuildContext context) {
    final icons = context.tokens.icons;
    final labels = context.t.settings;

    return switch (this) {
      TvSettingsSection.interface => (
        icons.interfaceSection,
        labels.interfaceSection,
      ),
      TvSettingsSection.connection => (icons.globe, labels.tab.connection),
      TvSettingsSection.routing => (icons.routing, labels.routing.title),
      TvSettingsSection.announcements => (
        icons.notifications,
        labels.announcementsSection,
      ),
      TvSettingsSection.about => (icons.details, labels.aboutSection),
    };
  }
}
