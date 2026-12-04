// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_section.g.dart';

/// The sections of Settings where a lead column lists them and a main column
/// draws the one shown: K35 on the television, K36 on the tablet.
enum SettingsSection { interface, connection, routing, notifications, about }

/// The sections of Settings, in the order the lead lists them.
@riverpod
List<SettingsSection> settingsSections(Ref ref) => [
  SettingsSection.interface,
  SettingsSection.connection,
  SettingsSection.routing,
  SettingsSection.notifications,
  SettingsSection.about,
];

/// The section asked for: the one the D-pad stands on in the lead, the one a tap
/// chose, or the one last shown. It stays while Settings is out of the tree, so
/// a window that turns from the tablet's layout to the phone's and back, or
/// leaves Settings for Home, finds the section open.
@Riverpod(keepAlive: true)
class RequestedSettingsSection extends _$RequestedSettingsSection {
  @override
  SettingsSection build() => SettingsSection.interface;

  void request(SettingsSection section) => state = section;
}

/// The section the main column draws: the one asked for while it is listed, the
/// first otherwise.
@riverpod
SettingsSection shownSettingsSection(Ref ref) {
  final sections = ref.watch(settingsSectionsProvider);
  final requested = ref.watch(requestedSettingsSectionProvider);
  return sections.contains(requested) ? requested : sections.first;
}
