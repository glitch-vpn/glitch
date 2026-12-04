// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/provider_container.dart';

/// The providers are autoDispose, so a listener holds them while the streams
/// deliver their one value.
Future<void> settled(ProviderContainer container) async {
  container.listen(subscriptionsProvider, (_, _) {});
  container.listen(noticeItemsProvider, (_, _) {});
  container.listen(noticesProvider, (_, _) {});
  await container.read(subscriptionsProvider.future);
  await container.read(noticeItemsProvider.future);
}

ProviderContainer containerOf(
  List<NoticeItem> items, {
  Map<int, SubscriptionWithProvider> subscriptions = const {},
}) => makeContainer(
  inMemoryStore(),
  overrides: [
    subscriptionsProvider.overrideWith((ref) => Stream.value(subscriptions)),
    noticeItemsProvider.overrideWith((ref) => Stream.value(items)),
  ],
);

void main() {
  group('the notices the centre lists', () {
    test('are the announcements in the order given, and an unread one '
        'lights the bell', () async {
      final container = containerOf([
        announcementNotice(
          id: 2,
          providerId: 2,
          providerName: 'Newer',
          text: 'New news',
          arrivedAt: DateTime.utc(2026, 8, 5),
        ),
        announcementNotice(
          id: 1,
          providerId: 1,
          providerName: 'Older',
          text: 'Old news',
          arrivedAt: DateTime.utc(2026, 8, 1),
          unread: false,
        ),
      ]);
      await settled(container);

      final listed = container.read(noticesProvider);

      expect(listed.map((a) => a.providerName), ['Newer', 'Older']);
      expect(listed.map((a) => a.unread), [true, false]);
      expect(container.read(hasUnreadNoticeProvider), isTrue);
    });

    test(
      'list every kind, and the bell stays dark when all are read',
      () async {
        final container = containerOf([
          NoticeItem(
            id: 1,
            kind: NoticeKind.newVersion,
            version: '1.2.0',
            arrivedAt: DateTime.utc(2026, 8, 1),
            readAt: DateTime.utc(2026, 8, 1),
          ),
          announcementNotice(
            id: 2,
            text: 'Read already',
            arrivedAt: DateTime.utc(2026, 8, 1),
            unread: false,
          ),
        ]);
        await settled(container);

        expect(container.read(noticesProvider).map((a) => a.noticeId), [1, 2]);
        expect(container.read(hasUnreadNoticeProvider), isFalse);
      },
    );

    test('keep a 300-character text whole', () async {
      final text = 'a' * 300;
      final container = containerOf([
        announcementNotice(text: text, arrivedAt: DateTime.utc(2026, 8, 1)),
      ]);
      await settled(container);

      expect(container.read(noticesProvider).single.text, text);
    });

    test('keep the markup for the card to read', () async {
      const text = '**Note** [status](https://panel.example.com/s) _now_';
      final container = containerOf([
        announcementNotice(text: text, arrivedAt: DateTime.utc(2026, 8, 1)),
      ]);
      await settled(container);

      expect(container.read(noticesProvider).single.text, text);
    });
  });
}
