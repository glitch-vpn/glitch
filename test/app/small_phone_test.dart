// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/i18n/translations.g.dart';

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
      await expectInReach(tester, find.byType(GlitchButton));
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
}
