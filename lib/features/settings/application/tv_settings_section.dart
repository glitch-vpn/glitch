// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'announcement_switches.dart';

part 'tv_settings_section.g.dart';

/// The sections of K35's Settings on a television, in the order the lead
/// column lists them. Connection holds the connection mode alone and waits for
/// the proxy modes.
enum TvSettingsSection { interface, routing, announcements, about }

/// The sections that have something to show: Announcements has a row for each
/// provider with a subscription and no section without one (K30).
@riverpod
List<TvSettingsSection> tvSettingsSections(Ref ref) => [
  TvSettingsSection.interface,
  TvSettingsSection.routing,
  if (ref.watch(announcementSwitchesProvider).isNotEmpty)
    TvSettingsSection.announcements,
  TvSettingsSection.about,
];

/// The section whose rows the main column shows: the one the D-pad stands on in
/// the lead, or the one it last stood on.
@riverpod
class ShownTvSettingsSection extends _$ShownTvSettingsSection {
  @override
  TvSettingsSection build() => TvSettingsSection.interface;

  void show(TvSettingsSection section) => state = section;
}
