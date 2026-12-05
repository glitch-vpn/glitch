// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/notifications/application/notice_centre.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';
import 'package:glitch_vpn/features/notifications/presentation/notice_list.dart';
import 'package:glitch_vpn/features/notifications/presentation/tv_notice_history.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _centre = AppLocale.en.translations.notificationCentre;
final _now = DateTime(2026, 12, 5, 12);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a screen reader reaches a card\'s dismiss in the list', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpScreen(
      tester,
      NoticeList(
        groups: [
          NoticeGroup(NoticeDay.today, null, [
            NoticeEntry(
              noticeId: 7,
              kind: NoticeKind.announcement,
              arrivedAt: DateTime(2026, 12, 5, 11),
              unread: false,
              providerName: 'Northwind',
              text: 'The tunnel is up.',
            ),
          ]),
        ],
        now: _now,
        reach: 8,
      ),
    );

    _expectOwnTap(tester, _centre.dismiss);
    semantics.dispose();
  });

  testWidgets('a screen reader reaches a card\'s update in the history', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpScreen(
      tester,
      TvNoticeHistory(
        groups: [
          NoticeGroup(NoticeDay.today, null, [
            NoticeEntry(
              noticeId: 3,
              kind: NoticeKind.newVersion,
              arrivedAt: DateTime(2026, 12, 5, 11),
              unread: false,
              version: '2.0.0',
              canUpdate: true,
            ),
          ]),
        ],
        now: _now,
        filterLabel: 'All',
        onFilter: () {},
        onRead: () {},
        onSettings: () {},
        onLeave: () {},
        onNavigation: () {},
        onUpdate: (_) {},
      ),
      mode: ShellMode.television,
    );

    _expectOwnTap(tester, AppLocale.en.translations.appUpdate.update);
    semantics.dispose();
  });
}

void _expectOwnTap(WidgetTester tester, String label) {
  final button = find.bySemanticsLabel(label);
  expect(button, findsOneWidget);
  expect(
    tester
        .getSemantics(button)
        .getSemanticsData()
        .hasAction(SemanticsAction.tap),
    isTrue,
  );
}
