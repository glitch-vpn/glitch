// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/settings/presentation/new_group_panel.dart';
import 'package:glitch/features/settings/presentation/rule_form_sheet.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';
import '../support/tv_harness.dart';

// A link pressed outside over something unfinished: the app says that it is not
// opened, or asks before what was chosen goes.

final _t = AppLocale.en.translations;
final _notOpened = _t.configImport.linkNotOpened;
String _import(String url) => 'glitch://import/${base64Text(url)}';
final _first = _import('https://one.example.invalid/token');
final _second = _import('https://two.example.invalid/token');
final _servers = _import(
  'trojan://p@a.example.invalid:443#A\ntrojan://p@b.example.invalid:443#B',
);
final _routing =
    'glitch://routing/add/${base64Text('{"proxy":["example.org"]}')}';

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  Future<void> openStepper(WidgetTester tester, {String? typed}) async {
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);
    if (typed == null) return;
    await tester.enterText(find.byType(TextField), typed);
    await pumpFrames(tester);
  }

  for (final (kind, link) in [
    ('a subscription', _second),
    ('several servers', _servers),
    ('a routing profile', _routing),
    ('a link to a TV', toListenerLink),
    ('a link from a TV', fromListenerLink),
  ]) {
    testWidgets('$kind over another link waiting for Add says so', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await app.deliver(tester, _first);
      expect(find.text(_notOpened), findsNothing);

      await app.deliver(tester, link);
      expect(find.text(_notOpened), findsOneWidget);
      expect(find.text('https://one.example.invalid/********'), findsOneWidget);
    });
  }

  for (final (kind, link) in [
    ('a subscription', _second),
    ('several servers', _servers),
    ('a routing profile', _routing),
    ('a link from a TV', fromListenerLink),
  ]) {
    testWidgets('$kind over typed text says so and leaves the text', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await openStepper(tester, typed: 'typed by hand');

      await app.deliver(tester, link);
      expect(find.text(_notOpened), findsOneWidget);
      expect(find.text('typed by hand'), findsOneWidget);
    });
  }

  for (final (step, open) in [
    ('Send to TV', toListenerLink),
    ('Receive from TV', fromListenerLink),
  ]) {
    testWidgets('over a filled $step every link says so', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      await app.deliver(tester, open);
      await pumpPastLinkHold(tester);
      expect(find.text(_notOpened), findsNothing);

      await app.deliver(tester, _first);
      expect(find.text(_notOpened), findsOneWidget);
      expect(find.text(_t.deviceLink.connect), findsOneWidget);
    });
  }

  testWidgets('the television says so too', (tester) async {
    await underAndroid(() async {
      await app.pump(tester, ShellMode.television);
      await app.deliver(tester, _first);
      await app.deliver(tester, _second);
      expect(find.text(_notOpened), findsOneWidget);
    });
  });

  testWidgets('a flood of links raises one toast', (tester) async {
    await app.pump(tester, ShellMode.mobile);
    await app.deliver(tester, _first);
    for (var press = 0; press < 20; press++) {
      app.source.controller.add(_second);
    }
    await app.deliver(tester, _routing);

    expect(find.text(_notOpened, skipOffstage: false), findsOneWidget);
  });

  testWidgets('the link on its confirmation, pressed again, says nothing', (
    tester,
  ) async {
    await app.pump(tester, ShellMode.mobile);
    await app.deliver(tester, _first);
    await app.deliver(tester, _first);
    expect(find.text(_notOpened), findsNothing);
  });

  testWidgets('a routing link and a subscription at once: one opens, the other '
      'says that it did not', (tester) async {
    await app.pump(tester, ShellMode.mobile);
    app.source.controller.add(_routing);
    await app.deliver(tester, _first);

    expect(find.text(_notOpened), findsOneWidget);
    final confirmed =
        openAddConfigOf(tester).flow?.step == AddConfigStep.linkConfirm;
    final imported = find.text(_t.routingImport.title).evaluate().isNotEmpty;
    expect(confirmed != imported, isTrue);
  });

  group('a link over something made in the settings', () {
    final question = _t.editConfig.discard;

    Future<void> expectAsked(WidgetTester tester, String typed) async {
      await app.deliver(tester, _first);
      expect(find.text(question.title), findsOneWidget);
      expect(find.text(question.body), findsNothing);
      await tester.tap(find.text(_t.common.cancel));
      await pumpFrames(tester);
      expect(find.text(typed), findsOneWidget);
      expect(openAddConfigOf(tester).flow, isNull);

      await app.deliver(tester, _first);
      await tester.tap(find.text(question.verb));
      await pumpFrames(tester);
      expect(find.text(typed), findsNothing);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
    }

    testWidgets('asks before a rule goes', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      final shell = tester.element(find.byType(HomeShell));
      unawaited(showRuleForm(shell, groupId: 1));
      await pumpFrames(tester);
      await tester.enterText(find.byType(EditableText).first, 'example.org');
      await tester.pump();
      await expectAsked(tester, 'example.org');
    });

    testWidgets('asks before a new group goes', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      final shell = tester.element(find.byType(HomeShell));
      unawaited(showNewGroup(shell, shell as WidgetRef));
      await pumpFrames(tester);
      await tester.enterText(find.byType(EditableText).first, 'Work');
      await tester.pump();
      await expectAsked(tester, 'Work');
    });

    testWidgets('takes the place of an untouched rule form at once', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      final shell = tester.element(find.byType(HomeShell));
      unawaited(showRuleForm(shell, groupId: 1));
      await pumpFrames(tester);

      await app.deliver(tester, _first);
      expect(find.text(question.title), findsNothing);
      expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
    });
  });
}
