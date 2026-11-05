// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/notifications/application/announcements.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/provider_container.dart';

/// The providers are autoDispose, so a listener holds them while the stream
/// delivers its one value.
Future<void> settled(ProviderContainer container) async {
  container.listen(subscriptionsProvider, (_, _) {});
  container.listen(announcementsProvider, (_, _) {});
  await container.read(subscriptionsProvider.future);
}

void main() {
  group('the announcements the centre lists', () {
    test('are newest first, and an unread one lights the bell', () async {
      final container = makeContainer(
        inMemoryStore(),
        overrides: [
          subscriptionsProvider.overrideWith(
            (ref) => Stream.value({
              1: subscriptionWithProvider(
                providerId: 1,
                providerName: 'Older',
                announce: 'Old news',
                announceReceivedAt: DateTime.utc(2026, 8, 1),
                announceReading: AnnouncementReading.read,
              ),
              2: subscriptionWithProvider(
                providerId: 2,
                providerName: 'Newer',
                announce: 'New news',
                announceReceivedAt: DateTime.utc(2026, 8, 5),
              ),
            }),
          ),
        ],
      );
      await settled(container);

      final listed = container.read(announcementsProvider);

      expect(listed.map((a) => a.providerName), ['Newer', 'Older']);
      expect(listed.map((a) => a.unread), [true, false]);
      expect(container.read(hasUnreadAnnouncementProvider), isTrue);
    });

    test('leave out a provider switched off, a dismissed card and a '
        'subscription with no text', () async {
      final container = makeContainer(
        inMemoryStore(),
        overrides: [
          subscriptionsProvider.overrideWith(
            (ref) => Stream.value({
              1: subscriptionWithProvider(
                providerId: 1,
                announce: 'Off',
                announceEnabled: false,
              ),
              2: subscriptionWithProvider(
                providerId: 2,
                announce: 'Dismissed',
                announceReading: AnnouncementReading.dismissed,
              ),
              3: subscriptionWithProvider(providerId: 3),
            }),
          ),
        ],
      );
      await settled(container);

      expect(container.read(announcementsProvider), isEmpty);
      expect(container.read(hasUnreadAnnouncementProvider), isFalse);
    });

    test('keep a 300-character text whole', () async {
      final text = 'a' * 300;
      final container = makeContainer(
        inMemoryStore(),
        overrides: [
          subscriptionsProvider.overrideWith(
            (ref) => Stream.value({
              1: subscriptionWithProvider(providerId: 1, announce: text),
            }),
          ),
        ],
      );
      await settled(container);

      final runs = container.read(announcementsProvider).single.runs;

      expect(runs.map((run) => run.text).join(), text);
    });
  });

  group('the links in a text', () {
    bool opens(String link) => link.startsWith('https://panel.example.com');

    test('are live only where the subscription allows them', () {
      final runs = announcementRuns(
        'Status: https://panel.example.com/status. '
        'Offer: https://deals.example/glitch.',
        opens: opens,
      );

      expect(runs.map((run) => run.text), [
        'Status: ',
        'https://panel.example.com/status',
        '. Offer: https://deals.example/glitch.',
      ]);
      expect(runs.map((run) => run.link), [
        null,
        'https://panel.example.com/status',
        null,
      ]);
    });

    test('leave a text with none as one plain run', () {
      final runs = announcementRuns('Servers restart tonight', opens: opens);

      expect(runs.single.text, 'Servers restart tonight');
      expect(runs.single.link, isNull);
    });
  });
}
