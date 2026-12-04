// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';
import 'package:glitch_vpn/features/notifications/presentation/notice_list.dart';

import '../support/fixtures.dart';
import '../support/fake_notice_push_texts.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;
final _moment = DateTime(2026, 12, 3, 12);
const _maintenance =
    'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. '
    'Status: securenet.example/status.';
const _providers = [
  'Aurora Proxy',
  'Blue Harbor',
  'Glitch VPN',
  'Kestrel',
  'Lantern Net',
  'Mosaic VPN',
  'Northern Lights Secure Network Premium',
  'Northwind',
  'Orbit Link',
  'Quiet Route',
  'SecureNet VPN',
  'SpeedyVPN',
  'Tundra',
  'VPN Cloud',
  'Zephyr VPN',
];

NoticeItem _announcement(
  int id,
  String provider,
  String text,
  DateTime date, {
  bool unread = false,
}) => announcementNotice(
  id: id,
  providerId: _providers.indexOf(provider) + 1,
  providerName: provider,
  text: text,
  arrivedAt: date,
  unread: unread,
);

List<NoticeItem> _history({bool unread = true}) => [
  _announcement(
    1,
    'SecureNet VPN',
    _maintenance,
    _moment.subtract(const Duration(minutes: 12)),
    unread: unread,
  ),
  NoticeItem(
    id: 2,
    kind: NoticeKind.subscriptionEnding,
    providerId: _providers.indexOf('Glitch VPN') + 1,
    providerName: 'Glitch VPN',
    arrivedAt: _moment.subtract(const Duration(hours: 2)),
    endsAt: DateTime(2026, 12, 4),
    readAt: unread ? null : _moment,
  ),
  NoticeItem(
    id: 3,
    kind: NoticeKind.newVersion,
    arrivedAt: DateTime(2026, 12, 2),
    version: '1.4.0',
    readAt: _moment,
  ),
  _announcement(
    4,
    'Glitch VPN',
    'New servers in Istanbul and Warsaw are in the list.',
    DateTime(2026, 11, 30),
  ),
  _announcement(
    5,
    'SecureNet VPN',
    'Maintenance is over. All servers are back.',
    DateTime(2026, 11, 28),
  ),
];

List<NoticeItem> _longHistory() => [
  ..._history(unread: false),
  for (var index = 0; index < 7; index++)
    _announcement(
      6 + index,
      _providers[index],
      const [
        'Maintenance tonight from 01:00 to 03:00 UTC. Connections may drop for a few minutes.',
        'New servers in Warsaw and Vilnius are in the list.',
        'Hysteria2 servers in Finland are in the list.',
      ][index % 3],
      DateTime(2026, 11, 23 - index ~/ 2),
    ),
  NoticeItem(
    id: 13,
    kind: NoticeKind.newVersion,
    arrivedAt: DateTime(2026, 11, 20),
    version: '1.3.2',
    readAt: _moment,
  ),
  for (var index = 0; index < 18; index++)
    _announcement(
      14 + index,
      _providers[index % _providers.length],
      'The Frankfurt servers are slow tonight. Auto picks another one.',
      DateTime(2026, 11, 19 - index ~/ 2),
    ),
];

Future<void> _enter(
  WidgetTester tester,
  ThemeVariant variant,
  List<NoticeItem> notices,
) async {
  await pumpTvSettings(
    tester,
    variant: variant,
    notices: notices,
    extraOverrides: [noticeMomentProvider.overrideWithValue(_moment)],
  );
  await pressKeys(tester, [_down, _down, _down, _right]);
}

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester, ThemeVariant) pump,
) => goldenFrames(
  file: 'tv_notice_history',
  name: name,
  label: label,
  pump: pump,
  settleDPad: true,
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  // Design golden: TV130 goldens/tv_notice_history_tv130
  _frames('tv130', 'Notifications and its unread dots', (
    tester,
    variant,
  ) async {
    await _enter(tester, variant, _history());
    await downTo(tester, 'notice 1');
  });

  // Design golden: TV133 goldens/tv_notice_history_tv133
  _frames('tv133', 'A foreground notification', (tester, variant) async {
    final feed = StreamController<List<NoticeItem>>();
    addTearDown(feed.close);
    feed.add(const []);
    await pumpHomeOver(
      tester,
      variant: variant,
      root: const HomeShell(animate: false),
      noticesStream: feed.stream,
      extraOverrides: [
        noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      ],
    );
    feed.add([_history().first]);
    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(noticeArrivalsProvider).add([_history().first]);
    await pumpFrames(tester, frames: 3);
    await tester.pump(const Duration(milliseconds: 2550));
  });

  // Design golden: TV134 goldens/tv_notice_history_tv134
  _frames('tv134', 'History scrolled to November', (tester, variant) async {
    await _enter(tester, variant, _longHistory());
    await downTo(tester, 'notice 13');
    await settleTv(tester);
    final row = find.byKey(const ValueKey<Object>(12));
    final dateSliver = find.byWidgetPredicate(
      (widget) =>
          widget is SliverPersistentHeader &&
          widget.delegate is NoticeDateHead &&
          (widget.delegate as NoticeDateHead).label == 'November',
    );
    final date = find.descendant(
      of: dateSliver,
      matching: find.byType(ColoredBox),
    );
    final position = Scrollable.of(tester.element(row)).position;
    position.jumpTo(
      position.pixels +
          tester.getTopLeft(row).dy -
          tester.getBottomLeft(date).dy,
    );
    await tester.pump();
  });

  // Design golden: TV135 goldens/tv_notice_history_tv135
  _frames('tv135', 'Provider choices in place', (tester, variant) async {
    await _enter(tester, variant, [
      for (final (index, name) in _providers.indexed)
        _announcement(index + 1, name, 'New servers this week.', _moment),
    ]);
    await pressKeys(tester, [_select, _down, _down, _down]);
  });
}
