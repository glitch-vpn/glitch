// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';
import 'package:glitch_vpn/features/notifications/presentation/notification_centre.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

// K30 in the containers flow U draws it in: US1, UP1 and UM1 (a new and a read
// announcement under the bell's dot), US2 and UM2 (two at the 300-character
// limit), UM4 (the empty centre). The frames' home sits under the scrim; here
// the body is empty, so the centre is the subject of the image. The text is
// made up, a provider's own.
const _bodyKey = Key('centre-host-body');

final _now = DateTime.utc(2026, 8, 5, 12);

typedef _Announcement =
    ({SubscriptionWithProvider subscription, NoticeItem notice});

_Announcement _announcement(
  int providerId,
  String provider,
  String text, {
  required Duration age,
  bool unread = true,
  String host = 'glitchvpn.net',
}) => (
  subscription: subscriptionWithProvider(
    providerId: providerId,
    providerName: provider,
    subscriptionHost: host,
  ),
  notice: announcementNotice(
    id: providerId,
    providerId: providerId,
    providerName: provider,
    text: text,
    arrivedAt: _now.subtract(age),
    unread: unread,
  ),
);

final _maintenance = _announcement(
  1,
  'Glitch VPN',
  'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: '
      'https://glitchvpn.net/status. Partner offer: '
      'https://vpn-deals.example/glitch',
  age: const Duration(hours: 2),
);

final _newServers = _announcement(
  2,
  'SecureNet VPN',
  'New servers in Istanbul and Warsaw are in the list.',
  age: const Duration(days: 3),
  unread: false,
  host: 'securenet.example',
);

// The longest text a provider's announcement keeps, in the longest script of
// the six locales' texts the design measured: 300 characters.
final _atLimitRussian = _announcement(
  2,
  'SecureNet VPN',
  'Плановые работы на серверах в Германии и Нидерландах пройдут в ночь на '
      'субботу с 02:00 до 04:00 по Москве. В это время подключение может '
      'прерываться на несколько минут. Если сервер не отвечает, выберите Auto. '
      'Новые серверы в Турции и в Казахстане уже в списке. Статус работ: '
      'https://securenet.example/status.',
  age: const Duration(hours: 1),
  host: 'securenet.example',
);

final _atLimitEnglish = _announcement(
  1,
  'Glitch VPN',
  'Maintenance on our servers in Germany and the Netherlands runs on '
      'Saturday night from 02:00 to 04:00 UTC. Connections might drop for a few '
      'minutes during this window. If a server doesn\'t answer, pick Auto or '
      'another. New servers in Turkey and Kazakhstan are in the list. Status: '
      'https://glitchvpn.net/status.',
  age: const Duration(hours: 2),
  unread: false,
);

Future<void> _openCentre(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required List<_Announcement> shown,
}) async {
  late WidgetRef captured;
  await pumpScreen(
    tester,
    Consumer(
      builder: (context, ref, _) {
        captured = ref;
        return GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          onToggleTheme: () {},
          onNotifications:
              () => unawaited(showNotificationCentre(context, ref)),
          unreadNotifications: ref.watch(hasUnreadNoticeProvider),
          onMinimize: mode.isDesktopScope ? () {} : null,
          onClose: mode.isDesktopScope ? () {} : null,
          body: const SizedBox.expand(key: _bodyKey),
        );
      },
    ),
    mode: mode,
    variant: variant,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        subscriptions: {
          for (final announcement in shown)
            announcement.subscription.providerId: announcement.subscription,
        },
        notices: [for (final announcement in shown) announcement.notice],
      ),
      noticeMomentProvider.overrideWithValue(_now),
      // The shell's own consumer sits under muted tickers, where a provider
      // that was loading never rebuilds it; the dot is what is drawn here.
      hasUnreadNoticeProvider.overrideWithValue(
        shown.any((announcement) => announcement.notice.unread),
      ),
    ],
  );

  unawaited(
    showNotificationCentre(tester.element(find.byKey(_bodyKey)), captured),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  // Design golden: US1 goldens/notification_centre_announcements_simple
  // Design golden: UP1 goldens/notification_centre_announcements_advanced
  // Design golden: UM1 goldens/notification_centre_announcements_mobile
  // Design golden: US2 goldens/notification_centre_at_limit_simple
  // Design golden: UM2 goldens/notification_centre_at_limit_mobile
  // Design golden: UM4 goldens/notification_centre_empty_mobile
  final scenes = <String, ({List<_Announcement> shown, bool phoneOnly})>{
    'announcements': (shown: [_maintenance, _newServers], phoneOnly: false),
    'at_limit': (shown: [_atLimitRussian, _atLimitEnglish], phoneOnly: false),
    'empty': (shown: const [], phoneOnly: true),
  };

  for (final scene in scenes.entries) {
    for (final variant in goldenVariants.entries) {
      for (final shell in goldenShells.entries) {
        if (scene.value.phoneOnly && shell.value != ShellMode.mobile) continue;

        testWidgets('${scene.key} ${shell.key} ${variant.key}', (tester) async {
          await _openCentre(
            tester,
            mode: shell.value,
            variant: variant.value,
            shown: scene.value.shown,
          );

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/notification_centre_${scene.key}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
