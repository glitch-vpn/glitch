// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/notifications/presentation/notice_list.dart';
import 'package:glitch/features/notifications/presentation/tv_notice_history.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _centre = AppLocale.en.translations.notificationCentre;
final _version = _centre.kind.version;
final _update = AppLocale.en.translations.appUpdate.update;
final _now = DateTime(2026, 12, 5, 12);
const _noticeId = 3;

/// Goldens paint the cards, and a picture cannot show a screen reader merging
/// a card into one label or the television's focused row speaking its text.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'a screen reader reaches dismiss, update and the unread mark on a card',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(
        tester,
        NoticeList(
          groups: [
            NoticeGroup(NoticeDay.today, null, [
              NoticeEntry(
                noticeId: 7,
                kind: NoticeKind.newVersion,
                arrivedAt: DateTime(2026, 12, 5, 11),
                unread: true,
                version: '2.0.0',
                canUpdate: true,
              ),
            ]),
          ],
          now: _now,
          reach: 8,
          onUpdate: (_) {},
        ),
        overrides: [noticeMomentProvider.overrideWithValue(_now)],
      );

      _expectOwnNode(tester, _centre.dismiss, tap: true);
      _expectOwnNode(tester, _update, tap: true);
      _expectOwnNode(tester, _centre.unread);
      _expectOwnNode(tester, _version.title);
      semantics.dispose();
    },
  );

  testWidgets(
    'the television\'s focused row reads the card and update stays its own',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(
        tester,
        TvNoticeHistory(
          groups: [
            NoticeGroup(NoticeDay.today, null, [
              NoticeEntry(
                noticeId: _noticeId,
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
        overrides: [noticeMomentProvider.overrideWithValue(_now)],
      );

      final row = find.byKey(const ValueKey<Object>(_noticeId));
      tester
          .widget<Focus>(
            find.descendant(of: row, matching: find.byType(Focus)).first,
          )
          .focusNode!
          .requestFocus();
      // The focus lands in this frame; the row's semantics read it on the next.
      await tester.pump();
      await tester.pump();

      final data =
          tester.getSemantics(find.text(_version.title)).getSemanticsData();
      expect(data.flagsCollection.isFocused, Tristate.isTrue);
      expect(data.label, contains(_version.title));
      expect(data.label, contains(_version.text(version: '2.0.0')));
      expect(data.label, contains(_centre.time.hours(n: 1)));
      _expectOwnNode(tester, _update, tap: true);
      semantics.dispose();
    },
  );

  testWidgets(
    'a television row with no tap reads the card and keeps update a button',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(
        tester,
        TvNoticeHistory(
          groups: [
            NoticeGroup(NoticeDay.today, null, [
              NoticeEntry(
                noticeId: _noticeId,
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
        ),
        mode: ShellMode.television,
        overrides: [noticeMomentProvider.overrideWithValue(_now)],
      );

      // A row that accepts OK keeps Update apart by that tap alone. This row
      // has none, so the action's boundary is what keeps Update a button.
      final row = find.byKey(const ValueKey<Object>(_noticeId));
      tester
          .widget<Focus>(
            find.descendant(of: row, matching: find.byType(Focus)).first,
          )
          .focusNode!
          .requestFocus();
      await tester.pump();
      await tester.pump();

      final rowSemantics =
          tester.getSemantics(find.text(_version.title)).getSemanticsData();
      expect(rowSemantics.flagsCollection.isFocused, Tristate.isTrue);
      expect(rowSemantics.flagsCollection.isButton, isFalse);
      expect(rowSemantics.flagsCollection.isEnabled, isNot(Tristate.isFalse));
      expect(rowSemantics.label, contains(_version.title));
      expect(rowSemantics.label, contains(_version.text(version: '2.0.0')));
      expect(rowSemantics.label, contains(_centre.time.hours(n: 1)));
      expect(rowSemantics.label, isNot(contains(_update)));
      expect(rowSemantics.hasAction(SemanticsAction.tap), isFalse);

      final updateButton =
          tester
              .getSemantics(find.bySemanticsLabel(_update))
              .getSemanticsData();
      expect(updateButton.label, _update);
      expect(updateButton.flagsCollection.isButton, isTrue);
      expect(updateButton.flagsCollection.isEnabled, Tristate.isFalse);
      expect(updateButton.hasAction(SemanticsAction.tap), isFalse);
      semantics.dispose();
    },
  );
}

void _expectOwnNode(WidgetTester tester, String label, {bool tap = false}) {
  final node = find.bySemanticsLabel(label);
  expect(node, findsOneWidget);
  final data = tester.getSemantics(node).getSemanticsData();
  expect(data.label, label);
  if (tap) expect(data.hasAction(SemanticsAction.tap), isTrue);
}
