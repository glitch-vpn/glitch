// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/l10n/proxy_session.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../support/first_run_host.dart';
import '../support/panel_host.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/small_phone.dart';
import '../support/tv_harness.dart';

// A golden draws a frame-sized screen with no navigation bar and cannot tell
// whether a button is under one or past the edge.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in smallPhoneLocales) {
    final name = locale.languageCode;

    testWidgets('the first run keeps its steps in reach, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpFirstRun(
        tester,
        locale: locale,
        size: smallPhoneSize,
        statusBar: false,
      );
      final labels = locale.translations;
      for (final (title, onward) in [
        (labels.onboarding.addServers.title, labels.common.skip),
        (labels.settings.homeStyle.title, labels.common.next),
        (labels.onboarding.mode.title, labels.common.done),
      ]) {
        expect(find.text(title), findsOneWidget);
        for (final tile
            in tester
                .widgetList<ThumbnailTile>(find.byType(ThumbnailTile))
                .toList()) {
          final name = find.text(tile.label);
          await expectInReach(tester, name);
          expectNothingCut(tester, name);
        }
        await expectInReach(tester, find.byType(GlitchButton));
        await tester.tap(find.widgetWithText(GlitchButton, onward));
        await pumpFrames(tester);
      }
      expect(find.byKey(homeReached), findsOneWidget);
    });

    for (final (screen, widget) in [
      ('the VPN disclosure', const VpnDisclosureScreen()),
      (
        'the VPN disclosure from Kill switch',
        const VpnDisclosureScreen(asker: VpnConsentAsker.killSwitchRow),
      ),
      (
        'the notifications rationale',
        const NotificationRationaleScreen(again: true),
      ),
    ]) {
      testWidgets('$screen keeps both answers in reach, $name', (tester) async {
        useSmallPhone(tester);
        await pumpScreen(tester, widget, size: smallPhoneSize, locale: locale);
        await expectInReach(tester, find.byType(GlitchButton));
      });
    }

    testWidgets('a dialog keeps both answers in reach, $name', (tester) async {
      useSmallPhone(tester);
      await pumpPanelHost(tester, size: smallPhoneSize, locale: locale);
      final host = tester.element(find.byType(Scaffold).first);
      unawaited(
        showGlitchDialog(
          host,
          mode: ShellMode.mobile,
          title: locale.translations.linkWarning.title,
          body: List.filled(6, locale.translations.linkWarning.line).join(' '),
          cancel: locale.translations.common.cancel,
          verb: locale.translations.linkWarning.open,
        ),
      );
      await tester.pumpAndSettle();
      await expectInReach(
        tester,
        find.descendant(
          of: find.byType(GlitchDialog),
          matching: find.byType(GlitchButton),
        ),
      );
    });

    testWidgets('Home keeps Disconnect and the server choice in reach, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpHomeOver(
        tester,
        locale: locale,
        size: smallPhoneSize,
        mode: ShellMode.mobile,
        root: const HomeShell(animate: false),
        selection: const SelectedServer(11),
        connected: true,
        liveServerId: 11,
      );
      await expectInReach(tester, find.byType(HomeConnect));
      await expectInReach(tester, find.byType(SelectServerButton));
      expect(
        tester.getTopLeft(find.byType(SelectServerButton)).dy -
            tester.getBottomLeft(find.byType(ConnectionStatus)).dy,
        greaterThanOrEqualTo(16),
      );
    });

    testWidgets('the List home keeps the status and its time whole, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpPlayHome(
        tester,
        locale: locale,
        size: smallPhoneSize,
        connected: true,
        linkLost: true,
      );
      final head = find.byType(PlayStatusHead);
      Rect line(String text) => tester.getRect(
        find.descendant(of: head, matching: find.textContaining(text)),
      );

      final status = line(
        locale.translations.connectionInfo.state.reconnecting,
      );
      final time = line('23m');
      for (final part in [status, time]) {
        expect(part.right, lessThanOrEqualTo(smallPhoneSize.width - 16));
      }
      // The German status is short enough to keep the time beside it.
      if (locale == AppLocale.ru) {
        expect(time.top, greaterThanOrEqualTo(status.bottom));
        expect(time.left, status.left);
      }
    });

    for (final (connectionMode, linkLost) in [
      (ConnectionMode.proxy, false),
      (ConnectionMode.systemProxy, false),
      (ConnectionMode.systemProxy, true),
    ]) {
      final state =
          '${connectionMode.name} ${linkLost ? 'reconnecting' : 'running'}';
      final session = [
        statusModeProvider.overrideWithValue(connectionMode),
        runningProxyProvider.overrideWithValue(
          SessionProxy(mode: connectionMode, port: 10808),
        ),
      ];
      // The words are the locale's only once a screen has loaded it.
      List<String> parts() => [
        proxyModeWord(locale.translations, connectionMode),
        linkLost
            ? locale.translations.connectionInfo.state.reconnecting
            : '127.0.0.1:10808',
        '23m',
      ];

      testWidgets('the List home keeps $state whole, $name', (tester) async {
        useSmallPhone(tester);
        await pumpPlayHome(
          tester,
          locale: locale,
          size: smallPhoneSize,
          connected: true,
          linkLost: linkLost,
          extraOverrides: session,
        );
        _expectWholeAndApart(tester, find.byType(PlayStatusHead), parts());
      });

      testWidgets('Home keeps $state whole, $name', (tester) async {
        useSmallPhone(tester);
        final service = await pumpHomeOver(
          tester,
          locale: locale,
          size: smallPhoneSize,
          mode: ShellMode.mobile,
          root: const HomeShell(animate: false),
          selection: const SelectedServer(11),
          connected: true,
          liveServerId: 11,
          extraOverrides: session,
        );
        for (final linkUp in [true, if (linkLost) false]) {
          service.emitStats(
            VpnStats.now(4404019, 439398, 1438000, linkUp: linkUp),
          );
          await pumpFrames(tester);
        }
        _expectWholeAndApart(tester, find.byType(ConnectionStatus), [
          ...parts(),
          if (!linkLost) '4.2',
        ]);
      });
    }

    testWidgets('the List home scrolls its status away with the list, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpPlayHome(
        tester,
        locale: locale,
        size: smallPhoneSize,
        connected: true,
      );
      final head = find.byType(PlayStatusHead);
      final before = tester.getTopLeft(head).dy;
      await tester.drag(head, const Offset(0, -80));
      await pumpFrames(tester);
      expect(tester.getTopLeft(head).dy, lessThan(before - 40));
    });

    testWidgets('the List home with nothing added keeps Add in reach, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpPlayHome(
        tester,
        locale: locale,
        size: smallPhoneSize,
        groups: const [],
        selection: null,
      );
      await expectInReach(
        tester,
        find.widgetWithText(
          GlitchButton,
          locale.translations.home.empty.action,
        ),
      );
    });
  }

  group('a phone on its side at the ordinary text size', () {
    const size = Size(844, 390);
    const bars = FakeViewPadding(top: 24, bottom: 24);

    testWidgets('Home keeps the server choice under a Connect that scrolls', (
      tester,
    ) async {
      useSystemBars(tester, bars);
      await pumpHomeOver(
        tester,
        size: size,
        mode: ShellMode.mobile,
        root: const HomeShell(animate: false),
        selection: const SelectedServer(11),
      );
      final select = find.byType(SelectServerButton);
      expect(select.hitTestable(), findsOneWidget);
      final place = tester.getRect(select);

      await tester.ensureVisible(find.byType(HomeConnect));
      await pumpFrames(tester);
      expect(tester.getRect(select), place);
      expect(place.top - bars.top - 56, greaterThanOrEqualTo(48));
    });

    testWidgets('the List home scrolls its status away with the list', (
      tester,
    ) async {
      useSystemBars(tester, bars);
      await pumpPlayHome(tester, size: size);
      final head = find.byType(PlayStatusHead);
      final place = tester.getRect(head);

      await tester.dragFrom(
        Offset(size.width / 2, place.bottom + 24),
        const Offset(0, -80),
      );
      await pumpFrames(tester);
      expect(tester.getRect(head).top, lessThan(place.top - 40));
    });
  });
}

/// Each of [texts] within [status] is drawn whole, inside the page's sides, and
/// over none of the others.
void _expectWholeAndApart(
  WidgetTester tester,
  Finder status,
  List<String> texts,
) {
  final drawn = <Rect>[];
  for (final text in texts) {
    final line = find.descendant(
      of: status,
      matching: find.textContaining(text),
    );
    expectNothingCut(tester, line);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: line,
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );
    expect(
      paragraph.size.height,
      greaterThanOrEqualTo(paragraph.textSize.height),
      reason: text,
    );
    final rect = tester.getRect(line);
    expect(rect.left, greaterThanOrEqualTo(16), reason: text);
    expect(rect.right, lessThanOrEqualTo(smallPhoneSize.width - 16));
    for (final other in drawn) {
      expect(rect.overlaps(other), isFalse, reason: '$rect over $other');
    }
    drawn.add(rect);
  }
}
