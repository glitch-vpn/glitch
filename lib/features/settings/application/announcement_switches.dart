// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';

part 'announcement_switches.g.dart';

/// One provider's switch in Settings' Notifications section (K30).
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
/// so with no subscription there is nothing to list and no section.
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
