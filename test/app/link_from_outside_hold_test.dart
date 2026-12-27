// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/presentation/edit_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_sending_link.dart';
import '../support/fixtures.dart';
import '../support/os_link_app.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';

// What a link from outside holds off: a step it swapped into an open sheet
// takes no tap until the step has finished moving and the guard has passed,
// and it never takes the place of a scan, a fetch or a pasted subscription
// the person has in hand. Goldens cannot see either.

final _labels = AppLocale.en.translations;
const _scannedToListener =
    'glitch://link/to-listener/192.168.1.50:40000/ABCDEF';
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=tcp&security=none#Amsterdam%201';
final _serverLink = 'glitch://import/${base64Text(_vless)}';

/// A swapped step's own crossfade and height change, then the guard.
final _stepAndGuard =
    GlitchContainerMotion.step + GlitchContainerMotion.externalInputGuard;

void main() {
  setUpAll(loadAppFonts);

  final app = OsLinkApp();

  Future<void> openAddStepper(WidgetTester tester) async {
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);
  }

  Future<void> tapConnect(WidgetTester tester) async {
    final connect = find.text(_labels.deviceLink.connect);
    if (connect.evaluate().isNotEmpty) {
      await tester.tap(connect.first, warnIfMissed: false);
    }
  }

  const address = 'https://sub.example.invalid/token';
  final link = 'glitch://import/${base64Text(address)}';

  Future<void> editServer(WidgetTester tester) async {
    await app.pump(tester, ShellMode.mobile);
    final shell = tester.element(find.byIcon(GlitchIcons.add).first);
    unawaited(showEditConfig(shell, savedServer(1, 'A')));
    await pumpFrames(tester);
    await tester.enterText(find.byType(EditableText).last, 'unfinished');
    await tester.pump();
  }

  testWidgets('a subscription opens only after the server edit is discarded', (
    tester,
  ) async {
    await editServer(tester);
    await app.deliver(tester, link);
    await tester.tap(find.text(_labels.common.cancel));
    await pumpFrames(tester);
    expect(find.text('unfinished'), findsOneWidget);
    expect(openAddConfigOf(tester).flow, isNull);

    await app.deliver(tester, link);
    final discard = find.text(_labels.editConfig.discard.verb);
    Focus.of(tester.element(discard)).requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(openAddConfigOf(tester).flow?.inputHeld, isTrue);
    await pumpFrames(tester);
    await pumpPastLinkHold(tester);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text(_labels.editConfig.title), findsNothing);
    expect(openAddConfigOf(tester).flow?.step, AddConfigStep.linkConfirm);
    expect(find.text(address), findsNothing);
    expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
  });

  testWidgets('a routing link takes the place of a subscription waiting for '
      'Discard on an edit', (tester) async {
    await editServer(tester);
    await app.deliver(tester, link);
    const profile = '{"proxy":["example.org"]}';
    await app.deliver(tester, 'glitch://routing/add/${base64Text(profile)}');
    expect(find.text(_labels.routingImport.title), findsNothing);

    await tester.tap(find.text(_labels.editConfig.discard.verb));
    await pumpFrames(tester);
    expect(find.text(_labels.routingImport.title), findsOneWidget);
    expect(openAddConfigOf(tester).flow, isNull);
  });

  group('a step a link from outside swapped into an open sheet', () {
    testWidgets('takes no tap until its own transition and the guard have '
        'passed: an idle stepper over Send to TV', (tester) async {
      await app.pump(tester, ShellMode.mobile);
      await openAddStepper(tester);

      app.source.controller.add(toListenerLink);
      await tester.pump();
      final taken = await tapUntilTaken(
        tester,
        tap: () => tapConnect(tester),
        taken: () async => app.sending.opened.isNotEmpty,
      );

      expect(taken, isNotNull);
      expect(taken, greaterThanOrEqualTo(_stepAndGuard));
    });

    for (final gap in [0, 50, 150, 250]) {
      testWidgets('takes no tap until the guard has passed: Send to TV filled '
          '$gap ms after a tap opened it', (tester) async {
        await app.pump(tester, ShellMode.mobile);
        await openAddStepper(tester);
        await tester.tap(find.text(_labels.deviceLink.sendToTv));
        await tester.pump();
        await tester.pump(Duration(milliseconds: gap));

        app.source.controller.add(toListenerLink);
        await tester.pump();
        final taken = await tapUntilTaken(
          tester,
          tap: () => tapConnect(tester),
          taken: () async => app.sending.opened.isNotEmpty,
        );

        final stillMoving =
            GlitchContainerMotion.step - Duration(milliseconds: gap);
        expect(taken, isNotNull);
        expect(
          taken,
          greaterThanOrEqualTo(
            (stillMoving > Duration.zero ? stillMoving : Duration.zero) +
                GlitchContainerMotion.externalInputGuard,
          ),
        );
      });
    }

    testWidgets('takes no tap on the confirmation a link opened over a pasted '
        'one until it has settled, so Add stored nothing early', (
      tester,
    ) async {
      await app.pump(tester, ShellMode.mobile);
      await openAddStepper(tester);
      final stepOneAdd = tester.getCenter(find.text(_labels.addConfig.submit));

      app.source.controller.add(_serverLink);
      var frames = 0;
      while (openAddConfigOf(tester).flow?.confirming == null && frames < 200) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        frames++;
      }
      expect(openAddConfigOf(tester).flow?.confirming, isNotNull);

      final taken = await tapUntilTaken(
        tester,
        tap: () => tester.tapAt(stepOneAdd),
        taken: () async {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump();
          final stored =
              (await tester.runAsync(
                () => app.database.select(app.database.servers).get(),
              ))!;
          return stored.isNotEmpty || openAddConfigOf(tester).flow == null;
        },
        limit: const Duration(seconds: 2),
      );

      expect(taken, isNotNull);
      expect(taken, greaterThanOrEqualTo(_stepAndGuard));
    });
  });

  group('a link from outside leaves a scan the person started', () {
    final entries = <String, Future<void> Function(WidgetTester tester)>{
      "the stepper's own scanner": (tester) async {
        await openAddStepper(tester);
        await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
        await pumpFrames(tester);
      },
      "the top bar's scanner": (tester) async {
        await tester.tap(find.byIcon(GlitchIcons.qrScan).first);
        await pumpFrames(tester);
      },
    };

    for (final entry in entries.entries) {
      for (final link in [fromListenerLink, toListenerLink]) {
        final direction = link == fromListenerLink ? 'from' : 'to';

        testWidgets('while ${entry.key} connects: a $direction-listener '
            'link', (tester) async {
          final deferred = FakeLinkOpener<SendingLink>.deferred();
          await app.pump(tester, ShellMode.mobile, sendWith: deferred);
          await entry.value(tester);
          app.scanner.scan(_scannedToListener);
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 300)),
          );
          await pumpFrames(tester);
          expect(find.text(_labels.scanner.connecting), findsOneWidget);

          await app.deliver(tester, link);

          expect(find.text(_labels.scanner.connecting), findsOneWidget);
          expect(find.byType(TextField), findsNothing);
          expect(app.receiving.opened, isEmpty);

          final scanned = FakeSendingLink();
          deferred.pending.single.complete(Ok(scanned));
          await pumpFrames(tester);
          await tester.pump(const Duration(seconds: 2));

          expect(scanned.closed, isFalse);
          expect(deferred.opened, hasLength(1));
        });
      }
    }
  });

  group('a link from outside leaves an add stepper that asks before '
      'closing', () {
    for (final link in [fromListenerLink, toListenerLink]) {
      final direction = link == fromListenerLink ? 'from' : 'to';

      testWidgets('with a subscription pasted: a $direction-listener link '
          'raises no Discard dialog and opens nothing', (tester) async {
        await app.pump(tester, ShellMode.mobile);
        await openAddStepper(tester);
        await tester.enterText(
          find.byType(TextField).last,
          'https://sub.example.invalid/api/abc',
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)),
        );
        await pumpFrames(tester);
        final flow = openAddConfigOf(tester).flow!;
        expect(flow.step, AddConfigStep.subscription);
        expect(flow.asksBeforeClosing, isTrue);

        await app.deliver(tester, link);

        expect(find.text(_labels.addConfig.exit.title), findsNothing);
        expect(find.text(_labels.deviceLink.receiveFromTv), findsNothing);
        expect(flow.isDisposed, isFalse);
        expect(flow.step, AddConfigStep.subscription);
        expect(app.receiving.opened, isEmpty);
      });
    }
  });
}
