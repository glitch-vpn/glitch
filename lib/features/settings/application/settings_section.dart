// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_section.g.dart';

/// Settings destinations shared by the phone, tablet and television.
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

/// A tap, a link or the D-pad chooses the section. A resize keeps that choice.
/// Entering Settings from another phone tab or going Back to the list clears it.
/// The tablet and television keep the selection between tabs.
@Riverpod(keepAlive: true)
class RequestedSettingsSection extends _$RequestedSettingsSection {
  /// The phone shows the list until a section is requested. A wider layout
  /// shows the first section beside its list in that case.
  @override
  SettingsSection? build() => null;

  void request(SettingsSection? section) => state = section;
}

/// The section the main column draws: the one asked for while it is listed, the
/// first otherwise.
@riverpod
SettingsSection shownSettingsSection(Ref ref) {
  final sections = ref.watch(settingsSectionsProvider);
  final requested = ref.watch(requestedSettingsSectionProvider);
  return requested != null && sections.contains(requested)
      ? requested
      : sections.first;
}
