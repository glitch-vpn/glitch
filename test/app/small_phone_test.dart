// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/home/presentation/permission_flow.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/first_run_host.dart';
import '../support/panel_host.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

/// A stress size, in dp, under any phone the design draws: the system bars and
/// the largest text a person picks.
const _phone = Size(320, 480);
const _topBar = 24.0;
const _bottomBar = 48.0;
const _textScale = 2.0;

/// The two with the longest words.
const _locales = [AppLocale.ru, AppLocale.de];

void _smallPhone(WidgetTester tester) {
  const bars = FakeViewPadding(top: _topBar, bottom: _bottomBar);
  tester.view
    ..padding = bars
    ..viewPadding = bars;
  tester.platformDispatcher.textScaleFactorTestValue = _textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Each widget [actions] finds scrolls into view inside the safe area, where a
/// tap would land on it.
Future<void> _expectInReach(WidgetTester tester, Finder actions) async {
  final count = actions.evaluate().length;
  expect(count, greaterThan(0), reason: '$actions');
  final safe = Rect.fromLTRB(
    0,
    _topBar,
    _phone.width,
    _phone.height - _bottomBar,
  );
  for (var index = 0; index < count; index++) {
    final action = actions.at(index);
    await tester.ensureVisible(action);
    await pumpFrames(tester);
    final rect = tester.getRect(action);
    expect(safe.expandToInclude(rect), safe, reason: '$action $rect');
    expect(action.hitTestable(), findsOneWidget, reason: '$action');
  }
}

// A golden draws a frame-sized screen with no navigation bar and cannot tell
// whether a button is under one or past the edge.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in _locales) {
    final name = locale.languageCode;

    testWidgets('the first run keeps its steps in reach, $name', (
      tester,
    ) async {
      _smallPhone(tester);
      await pumpFirstRun(
        tester,
        locale: locale,
        size: _phone,
        statusBar: false,
      );
      await _expectInReach(tester, find.byType(GlitchButton));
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
        _smallPhone(tester);
        await pumpScreen(tester, widget, size: _phone, locale: locale);
        await _expectInReach(tester, find.byType(GlitchButton));
      });
    }

    testWidgets('a dialog keeps both answers in reach, $name', (tester) async {
      _smallPhone(tester);
      await pumpPanelHost(tester, size: _phone, locale: locale);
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
      await _expectInReach(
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
      _smallPhone(tester);
      await pumpHomeOver(
        tester,
        locale: locale,
        size: _phone,
        mode: ShellMode.mobile,
        root: const HomeShell(animate: false),
        selection: const SelectedServer(11),
        connected: true,
        liveServerId: 11,
      );
      await _expectInReach(tester, find.byType(HomeConnect));
      await _expectInReach(tester, find.byType(SelectServerButton));
    });

    testWidgets('the List home with nothing added keeps Add in reach, $name', (
      tester,
    ) async {
      _smallPhone(tester);
      await pumpPlayHome(
        tester,
        locale: locale,
        size: _phone,
        groups: const [],
        selection: null,
      );
      await _expectInReach(
        tester,
        find.widgetWithText(
          GlitchButton,
          locale.translations.home.empty.action,
        ),
      );
    });
  }
}
