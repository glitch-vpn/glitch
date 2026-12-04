// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_select.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';
import 'package:glitch_vpn/features/notifications/presentation/notice_list.dart';
import 'package:glitch_vpn/features/notifications/presentation/notification_centre.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

// K30's frames (US1, UP1, UM1, US2, UM2, UM4) and K46's history (US8, UM5, UM7,
// UM13, UM17, UM18, UM19, US13): the centre in its container under the bell's
// dot. The frames' home sits under the scrim; here the body is empty, so the
// centre is the subject of the image. The text is made up, a provider's own.
const _bodyKey = Key('centre-host-body');

// A local time, so a date head does not move with the machine's zone.
final _now = DateTime(2026, 8, 5, 12);

NoticeItem _announcement(
  int id,
  int providerId,
  String provider,
  String text, {
  required Duration age,
  bool unread = true,
}) => announcementNotice(
  id: id,
  providerId: providerId,
  providerName: provider,
  text: text,
  arrivedAt: _now.subtract(age),
  unread: unread,
);

NoticeItem _notice(
  int id,
  NoticeKind kind, {
  required Duration age,
  int? providerId,
  String? provider,
  String? text,
  DateTime? endsAt,
  String? version,
  bool security = false,
  int? statusCode,
  bool unread = true,
}) => NoticeItem(
  id: id,
  kind: kind,
  providerId: providerId,
  providerName: provider,
  text: text,
  endsAt: endsAt,
  version: version,
  security: security,
  statusCode: statusCode,
  arrivedAt: _now.subtract(age),
  readAt: unread ? null : _now.subtract(age),
);

final _maintenance = _announcement(
  1,
  1,
  'Glitch VPN',
  'Servers in **Frankfurt** restart tonight from 02:00 to 03:00 UTC. '
      'Status: [status page](https://glitchvpn.net/status). Partner offer: '
      'https://vpn-deals.example/glitch',
  age: const Duration(hours: 2),
);

final _newServers = _announcement(
  2,
  2,
  'SecureNet VPN',
  'New servers in Istanbul and Warsaw are in the list.',
  age: const Duration(days: 3),
  unread: false,
);

// The longest text a provider's announcement keeps, in the longest script of
// the six locales' texts the design measured: 300 characters.
final _atLimitRussian = _announcement(
  2,
  2,
  'SecureNet VPN',
  'Плановые работы на серверах в Германии и Нидерландах пройдут в ночь на '
      'субботу с 02:00 до 04:00 по Москве. В это время подключение может '
      'прерываться на несколько минут. Если сервер не отвечает, выберите Auto. '
      'Новые серверы в Турции и в Казахстане уже в списке. Статус работ: '
      'https://securenet.example/status.',
  age: const Duration(hours: 1),
);

final _atLimitEnglish = _announcement(
  1,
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

// K46's history (UM5, US8): a new announcement, an ending, a version, an
// earlier ending, and the month before.
final _history = [
  _announcement(
    1,
    1,
    'SecureNet VPN',
    'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC.',
    age: const Duration(minutes: 12),
  ),
  _notice(
    2,
    NoticeKind.subscriptionEnding,
    providerId: 1,
    provider: 'Glitch VPN',
    endsAt: DateTime(2026, 8, 6, 9),
    age: const Duration(hours: 2),
  ),
  _notice(
    3,
    NoticeKind.newVersion,
    version: '1.4.0',
    age: const Duration(days: 1),
    unread: false,
  ),
  _notice(
    4,
    NoticeKind.subscriptionEnding,
    providerId: 1,
    provider: 'Glitch VPN',
    endsAt: DateTime(2026, 8, 6, 12),
    age: const Duration(days: 2),
    unread: false,
  ),
  _announcement(
    5,
    1,
    'Glitch VPN',
    'New servers in Istanbul and Warsaw are in the list.',
    age: const Duration(days: 3),
    unread: false,
  ),
  _announcement(
    6,
    2,
    'SecureNet VPN',
    'Hysteria2 servers in Finland are in the list.',
    age: const Duration(days: 20),
    unread: false,
  ),
];

// UM7: a one-word text, a name longer than its line, a security fix, an ended
// subscription with no site to renew at, and a text cut at 300 characters, newest
// first.
final _corners = [
  _announcement(1, 4, 'SpeedyVPN', 'Thanks!', age: const Duration(minutes: 1)),
  _announcement(
    2,
    6,
    'Northern Lights Secure Network Premium',
    'New servers in Oslo.',
    age: const Duration(hours: 1),
    unread: false,
  ),
  _notice(
    3,
    NoticeKind.newVersion,
    version: '1.4.1',
    security: true,
    age: const Duration(hours: 3),
  ),
  _notice(
    4,
    NoticeKind.subscriptionEnded,
    providerId: 5,
    provider: 'VPN Cloud',
    age: const Duration(days: 1),
    unread: false,
  ),
  _announcement(
    5,
    2,
    'SecureNet VPN',
    'From Monday our servers in Germany, the Netherlands and Finland move to '
        'a new data centre. Connections may drop for a few minutes while each '
        'one moves, and Auto picks another server for you. Servers in Turkey '
        'and Kazakhstan stay where they are. Prices do not change, and your '
        'subscription runs as…',
    age: const Duration(days: 2),
    unread: false,
  ),
];

// UM13: a refusal with a long answer, one with none, a security fix beside the
// ordinary update, and a subscription that has ended.
final _refusals = [
  _notice(
    1,
    NoticeKind.updateRefused,
    providerId: 3,
    provider: 'VPN Cloud',
    statusCode: 403,
    text:
        'Access denied. This subscription key was revoked by the '
        'administrator because it was used on more devices than the plan '
        'allows. Contact support at support@vpncloud.example to get a new key…',
    age: const Duration(minutes: 5),
  ),
  _notice(
    2,
    NoticeKind.updateRefused,
    providerId: 4,
    provider: 'SpeedyVPN',
    statusCode: 410,
    age: const Duration(hours: 1),
  ),
  _notice(
    3,
    NoticeKind.newVersion,
    version: '1.4.1',
    security: true,
    age: const Duration(hours: 4),
    unread: false,
  ),
  _notice(
    4,
    NoticeKind.subscriptionEnded,
    providerId: 7,
    provider: 'Northwind',
    age: const Duration(days: 1),
    unread: false,
  ),
  _notice(
    5,
    NoticeKind.newVersion,
    version: '1.4.0',
    age: const Duration(days: 12),
    unread: false,
  ),
];

// UM6 and US12: the history's first notices, then a long stretch of earlier
// ones, drawn scrolled.
final _long = [
  ..._history.take(4),
  for (var i = 0; i < 40; i++)
    _announcement(
      100 + i,
      1 + i % 2,
      i.isEven ? 'Glitch VPN' : 'SecureNet VPN',
      'Update number ${40 - i} of the service notes.',
      age: Duration(days: 8 + i * 3),
      unread: false,
    ),
];

Map<int, SubscriptionWithProvider> _subscriptionsOf(List<NoticeItem> items) => {
  for (final item in items)
    if (item.providerId case final id?)
      id: subscriptionWithProvider(
        providerId: id,
        providerName: item.providerName ?? '',
        subscriptionHost: id == 2 ? 'securenet.example' : 'glitchvpn.net',
        webPageUrl: id == 1 ? 'https://glitchvpn.net/account' : null,
      ),
};

Future<void> _openCentre(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
  required List<NoticeItem> shown,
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
        subscriptions: _subscriptionsOf(shown),
        notices: shown,
      ),
      noticeMomentProvider.overrideWithValue(_now),
      // The shell's own consumer sits under muted tickers, where a provider
      // that was loading never rebuilds it; the dot is what is drawn here.
      hasUnreadNoticeProvider.overrideWithValue(
        shown.any((notice) => notice.unread),
      ),
    ],
  );

  unawaited(
    showNotificationCentre(
      tester.element(find.byKey(_bodyKey)),
      captured,
      onSettings: () {},
      onUpdate: (_) {},
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(
    find.bySemanticsLabel(AppLocale.en.translations.accessibility.moreOptions),
  );
  await tester.pumpAndSettle();
}

Future<void> _openFilter(WidgetTester tester) async {
  await tester.tap(find.byType(GlitchSelect<int?>));
  await tester.pumpAndSettle();
}

Future<void> _filterTo(WidgetTester tester, String provider) async {
  await _openFilter(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(GlitchSheet),
      matching: find.text(provider),
    ),
  );
  await tester.pumpAndSettle();
}

/// Drawn scrolled into the older months: the head stays, and the month under it
/// is the one whose notices pass beneath.
Future<void> _scrollDown(WidgetTester tester) async {
  await tester.drag(find.byType(NoticeList), const Offset(0, -1500));
  await tester.pumpAndSettle();
}

typedef _Scene =
    ({
      List<NoticeItem> shown,
      bool phoneOnly,
      bool simpleOnly,
      Future<void> Function(WidgetTester tester)? then,
    });

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  // Design golden: US1 goldens/notification_centre_announcements_simple
  // Design golden: UP1 goldens/notification_centre_announcements_advanced
  // Design golden: UM1 goldens/notification_centre_announcements_mobile
  // Design golden: US2 goldens/notification_centre_at_limit_simple
  // Design golden: UM2 goldens/notification_centre_at_limit_mobile
  // Design golden: UM4 goldens/notification_centre_empty_mobile
  // Design golden: US8 goldens/notification_centre_history_simple
  // Design golden: UM5 goldens/notification_centre_history_mobile
  // Design golden: UM7 goldens/notification_centre_corners_mobile
  // Design golden: UM13 goldens/notification_centre_refusals_mobile
  // Design golden: UM6 goldens/notification_centre_scrolled_mobile
  // Design golden: US12 goldens/notification_centre_scrolled_simple
  // Design golden: UM17 goldens/notification_centre_menu_mobile
  // Design golden: UM18 goldens/notification_centre_filter_sheet_mobile
  // Design golden: UM19 goldens/notification_centre_filtered_mobile
  // Design golden: US13 goldens/notification_centre_filter_open_simple
  final scenes = <String, _Scene>{
    'announcements': (
      shown: [_maintenance, _newServers],
      phoneOnly: false,
      simpleOnly: false,
      then: null,
    ),
    'at_limit': (
      shown: [_atLimitRussian, _atLimitEnglish],
      phoneOnly: false,
      simpleOnly: false,
      then: null,
    ),
    'empty': (
      shown: const <NoticeItem>[],
      phoneOnly: true,
      simpleOnly: false,
      then: null,
    ),
    'history': (
      shown: _history,
      phoneOnly: false,
      simpleOnly: false,
      then: null,
    ),
    'corners': (
      shown: _corners,
      phoneOnly: false,
      simpleOnly: false,
      then: null,
    ),
    'refusals': (
      shown: _refusals,
      phoneOnly: true,
      simpleOnly: false,
      then: null,
    ),
    'scrolled': (
      shown: _long,
      phoneOnly: false,
      simpleOnly: false,
      then: _scrollDown,
    ),
    'menu': (
      shown: _history,
      phoneOnly: true,
      simpleOnly: false,
      then: _openMenu,
    ),
    'filter_sheet': (
      shown: _history,
      phoneOnly: true,
      simpleOnly: false,
      then: _openFilter,
    ),
    'filtered': (
      shown: _history,
      phoneOnly: true,
      simpleOnly: false,
      then: (tester) => _filterTo(tester, 'SecureNet VPN'),
    ),
    'filter_open': (
      shown: _history,
      phoneOnly: false,
      simpleOnly: true,
      then: _openFilter,
    ),
  };

  for (final scene in scenes.entries) {
    for (final variant in goldenVariants.entries) {
      for (final shell in goldenShells.entries) {
        if (scene.value.phoneOnly && shell.value != ShellMode.mobile) continue;
        if (scene.value.simpleOnly && shell.value != ShellMode.desktopSimple) {
          continue;
        }

        testWidgets('${scene.key} ${shell.key} ${variant.key}', (tester) async {
          await _openCentre(
            tester,
            mode: shell.value,
            variant: variant.value,
            shown: scene.value.shown,
          );
          await scene.value.then?.call(tester);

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
