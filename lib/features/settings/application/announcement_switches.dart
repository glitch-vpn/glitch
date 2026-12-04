// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';

part 'announcement_switches.g.dart';

/// One provider's switch in the Announcements list (K30, K46's UM14).
class AnnouncementSwitch {
  const AnnouncementSwitch({
    required this.providerId,
    required this.providerName,
    required this.enabled,
  });

  final int providerId;
  final String providerName;
  final bool enabled;
}

/// A switch for each provider with a subscription. My own servers hold none,
/// so with no subscription there is nothing to list and Notifications has no
/// Announcements row.
@riverpod
List<AnnouncementSwitch> announcementSwitches(Ref ref) {
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};

  return [
    for (final subscription in subscriptions.values)
      AnnouncementSwitch(
        providerId: subscription.providerId,
        providerName: displayedText(subscription.providerName),
        enabled: subscription.announceEnabled,
      ),
  ];
}

/// What the Announcements row of Settings › Notifications shows: how many
/// providers' switches are on, and whether All providers lets them speak.
class AnnouncementsSummary {
  const AnnouncementsSummary({
    required this.on,
    required this.total,
    required this.allProviders,
  });

  final int on;
  final int total;

  /// The master switch. Off, every provider is silent and each switch keeps
  /// the position the user left it in.
  final bool allProviders;
}

@riverpod
AnnouncementsSummary announcementsSummary(Ref ref) {
  final switches = ref.watch(announcementSwitchesProvider);

  return AnnouncementsSummary(
    on: switches.where((provider) => provider.enabled).length,
    total: switches.length,
    allProviders:
        ref.watch(preferencesProvider).value?.announcementsEnabled ?? true,
  );
}
