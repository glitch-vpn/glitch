// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/first_run/first_run_gate.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_loader.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/link_confirm.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/empty_subscription_home.dart';
import '../support/fake_listening_link.dart';
import '../support/fake_os_link_source.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/kill_switch_hold.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

final _t = AppLocale.en.translations;

final _added = [
  ProviderWithServers(
    provider: subscriptionProvider(1, 'Example VPN'),
    servers: [savedServer(1, 'Amsterdam 1')],
  ),
];

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('the first run', () {
    testWidgets('shows on a fresh database, Skip while nothing is added', (
      tester,
    ) async {
      await pumpFirstRun(tester);

      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
      expect(find.text(_t.common.skip), findsOneWidget);
      expect(find.text(_t.common.next), findsNothing);
      expect(find.byKey(homeReached), findsNothing);
    });

    testWidgets('keeps Skip while only the empty My servers group exists', (
      tester,
    ) async {
      await pumpFirstRun(
        tester,
        groups: [ProviderWithServers(provider: manualProvider, servers: [])],
      );

      expect(find.text(_t.serverSelection.myOwnServers), findsNothing);

      expect(find.text(_t.common.skip), findsOneWidget);
      expect(find.text(_t.common.next), findsNothing);
    });

    testWidgets('shows nothing while the stored fact loads', (tester) async {
      await pumpFirstRun(tester, loaded: false);

      expect(find.text(_t.onboarding.addServers.title), findsNothing);
      expect(find.byKey(homeReached), findsNothing);
      expect(find.byType(GlitchLoader), findsNothing);
    });

    for (final (answer, stored) in [
      ('has loaded', Stream.value(preferences())),
      ('does not answer', Stream<AppPreferences>.error('no store')),
    ]) {
      test('has a page once the store $answer, not before', () async {
        final settings = StreamController<AppPreferences>();
        final container = ProviderContainer(
          overrides: [
            preferencesProvider.overrideWith((ref) => settings.stream),
          ],
        );
        addTearDown(container.dispose);
        var known = false;
        unawaited(firstPageKnown(container).then((_) => known = true));
        await pumpEventQueue();
        expect(known, isFalse);

        unawaited(settings.addStream(stored));
        await pumpEventQueue();
        expect(known, isTrue);
      });
    }

    test('a store that is slow to answer does not hold the window back', () {
      FakeAsync().run((time) {
        final container = ProviderContainer(
          overrides: [
            preferencesProvider.overrideWith((ref) => const Stream.empty()),
          ],
        );
        var completed = false;
        unawaited(firstPageKnown(container).then((_) => completed = true));
        time.elapse(firstPagePatience - const Duration(milliseconds: 1));
        expect(completed, isFalse);

        time.elapse(const Duration(milliseconds: 1));
        expect(completed, isTrue);
        container.dispose();
      });
    });

    testWidgets('a window shown before the store answers says it is loading, '
        'and can be closed', (tester) async {
      await pumpFirstRun(tester, mode: ShellMode.desktopSimple, loaded: false);

      expect(find.byType(GlitchLoader), findsOneWidget);
      expect(find.bySemanticsLabel(_t.accessibility.close), findsOneWidget);
    });

    testWidgets('never shows once it is done', (tester) async {
      await pumpFirstRun(tester, done: true);

      expect(find.byKey(homeReached), findsOneWidget);
      expect(find.text(_t.onboarding.addServers.title), findsNothing);
    });

    testWidgets('a skip goes on to Home style and the first run goes on', (
      tester,
    ) async {
      final settings = await pumpFirstRun(tester);

      await _tap(tester, _t.common.skip);

      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      expect(settings.done, isFalse);
      expect(find.byKey(homeReached), findsNothing);
    });

    testWidgets(
      'choosing List then Button before the next frame keeps Button',
      (tester) async {
        final settings = await pumpFirstRun(tester);
        await _tap(tester, _t.common.skip);
        await tester.tap(find.text(_t.settings.homeStyle.list));
        await tester.tap(find.text(_t.settings.homeStyle.button));
        await pumpFrames(tester);
        expect(settings.homeStyle, HomeStyle.button);
      },
    );

    testWidgets('offers Next once something is added, and the steps write '
        'their choices, Advanced on Done', (tester) async {
      final settings = await pumpFirstRun(tester, groups: _added);

      expect(find.text('Example VPN'), findsOneWidget);
      expect(find.text(_t.common.skip), findsNothing);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      await _tap(tester, _t.settings.homeStyle.list);
      expect(settings.homeStyle, HomeStyle.list);
      expect(settings.done, isFalse);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.onboarding.mode.title), findsOneWidget);
      expect(find.text(_t.common.done), findsOneWidget);
      await _tap(tester, _t.onboarding.mode.advanced);
      // The desktop window grows with Advanced, so it waits for Done.
      expect(settings.advanced, isFalse);

      await _tap(tester, _t.common.done);
      expect(settings.advanced, isTrue);
      expect(settings.done, isTrue);
      expect(find.byKey(homeReached), findsOneWidget);
    });

    testWidgets('Back returns to the step before', (tester) async {
      await pumpFirstRun(tester, groups: _added);

      await _tap(tester, _t.common.next);
      await tester.tap(find.bySemanticsLabel(_t.accessibility.back));
      await pumpFrames(tester);

      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
    });

    for (final mode in [ShellMode.mobile, ShellMode.tablet]) {
      testWidgets("the system's back returns to the step before, and leaves "
          'the first one to the system, on ${mode.name}', (tester) async {
        await pumpFirstRun(tester, groups: _added, mode: mode);
        final page =
            ModalRoute.of(
              tester.element(find.text(_t.onboarding.addServers.title)),
            )!;
        final first = page.popDisposition;

        await _tap(tester, _t.common.next);
        expect(page.popDisposition, RoutePopDisposition.doNotPop);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester);

        expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
        expect(page.popDisposition, first);
        expect(first, RoutePopDisposition.bubble);
      });
    }

    // The first-run frame cannot show whether closing a confirmation disposes
    // its flow or starts a new listener.
    testWidgets('TV confirms a transfer and starts fresh after Add and Back', (
      tester,
    ) async {
      await underAndroid(() async {
        final receiver = FakeConfigReceiver();
        final stored = RecordingAddController.stored..clear();
        addTearDown(stored.clear);
        final settings = await pumpFirstRun(
          tester,
          mode: ShellMode.television,
          overrides: [
            configReceiverOpenerProvider.overrideWithValue(receiver.opener),
            receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
            homeControllerProvider.overrideWith(RecordingAddController.new),
          ],
        );
        await pumpFrames(tester);

        Future<LinkConfirmBody> receive(String config, int round) async {
          expect(receiver.opened, hasLength(round));
          expect(receiver.latest.closed, isFalse);
          receiver.latest.settle(Ok(receivedText(config)));
          await pumpFrames(tester);
          expect(receiver.latest.closed, isTrue);
          expect(find.byType(EditableText), findsNothing);
          expect(focusedSpot(), _t.addConfig.submit);
          return tester.widget<LinkConfirmBody>(find.byType(LinkConfirmBody));
        }

        final first = await receive(tvReceivedAmneziaConfig, 1);
        expect(stored, isEmpty);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        expect(stored, [tvReceivedAmneziaConfig]);
        expect(first.flow.isDisposed, isTrue);
        expect(find.text(_t.onboarding.addServers.title), findsOneWidget);

        final discarded = await receive(tvReceivedServer, 2);
        expect(discarded.flow, isNot(same(first.flow)));
        await pressBack(tester);
        expect(find.text(_t.addConfig.exit.title), findsOneWidget);
        await _tap(tester, _t.addConfig.exit.verb);
        expect(stored, [tvReceivedAmneziaConfig]);
        expect(discarded.flow.isDisposed, isTrue);
        expect(find.text(_t.onboarding.addServers.title), findsOneWidget);

        final retry = await receive(tvAddedServer, 3);
        expect(retry.flow, isNot(same(discarded.flow)));
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        expect(stored, [tvReceivedAmneziaConfig, tvAddedServer]);
        expect(retry.flow.isDisposed, isTrue);
        expect(settings.done, isFalse);
      });
    });

    testWidgets('a launch through an import link starts after the add step', (
      tester,
    ) async {
      await pumpFirstRun(
        tester,
        links: FakeOsLinkSource(
          'glitch://import/${base64Text('https://sub.example.invalid/token')}',
        ),
      );
      await pumpFrames(tester, frames: 12);

      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      expect(find.text(_t.onboarding.addServers.title), findsNothing);
    });

    testWidgets('the desktop offers Table and no camera', (tester) async {
      await pumpFirstRun(tester, mode: ShellMode.desktopSimple, groups: _added);

      expect(find.text(_t.scanner.title), findsNothing);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.table), findsOneWidget);
      await _tap(tester, _t.settings.homeStyle.table);
      await pumpFrames(tester);
      expect(find.text(_t.common.back), findsOneWidget);
    });

    for (final (name, escapes) in [('add drawer', 0), ('discard dialog', 1)]) {
      testWidgets('the desktop $name leaves the window its header', (
        tester,
      ) async {
        await pumpFirstRun(
          tester,
          mode: ShellMode.desktopSimple,
          // The app's reader works off the test's clock.
          overrides: [
            pastedLinkReaderProvider.overrideWithValue(
              (text) async => ImportedSubscription(text),
            ),
          ],
        );
        final header = find.byType(GlitchTopBar);
        final add = find.descendant(
          of: header,
          matching: find.widgetWithIcon(
            GlitchButton,
            tester.element(header).tokens.icons.add,
          ),
        );

        await tester.tap(add);
        await pumpFrames(tester);
        await tester.enterText(
          find.byType(TextField),
          'https://spellbox.io/sub/8f3ac91e2b7d',
        );
        await pumpFrames(tester);
        for (var i = 0; i < escapes; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await pumpFrames(tester);
        }

        expect(
          find.text(_t.addConfig.exit.title),
          escapes == 0 ? findsNothing : findsOneWidget,
        );
        // Minimise and close answer the pointer, so no scrim lies over them
        // or over the bar that drags the window.
        expect(
          find.byKey(const ValueKey('window-sign')).hitTestable(),
          findsNWidgets(2),
        );
        expect(
          tester.widget<GlitchButton>(add).onPressed,
          escapes == 0 ? isNotNull : isNull,
        );
      });
    }

    for (final supported in [true, false]) {
      final way = supported ? 'offers its download' : 'leads to Settings';
      testWidgets(
        'an empty subscription under the kill switch $way',
        (tester) async {
          final settings = await pumpFirstRun(
            tester,
            mode: ShellMode.desktopSimple,
            groups: [spellbox()],
            noServersStore: NoServersStore(emptySubscription(null)),
            overrides: [
              ...KillSwitchHold().stateOverrides,
              fetchPassSupportedProvider.overrideWith((ref) async => supported),
            ],
          );
          final words = _t.subscription.noServers;
          expect(find.text(words.killSwitch), findsOneWidget);
          if (supported) {
            expect(
              find.text(words.letThrough.onceTo(host: emptyHost)),
              findsOneWidget,
            );
            expect(find.text(words.letThrough.allow), findsOneWidget);
            return;
          }

          await _tap(tester, _t.settings.killSwitch.title);
          expect(settings.done, isTrue);
          final container = ProviderScope.containerOf(
            tester.element(find.byKey(homeReached)),
          );
          expect(
            container.read(shellControllerProvider).destination,
            ShellDestination.settings,
          );
        },
        variant: const TargetPlatformVariant({TargetPlatform.windows}),
      );
    }

    testWidgets('the phone offers the camera and no Table', (tester) async {
      await pumpFirstRun(tester);

      expect(find.text(_t.scanner.title), findsOneWidget);
    });

    testWidgets('the tablet draws the same steps', (tester) async {
      await pumpFirstRun(tester, mode: ShellMode.tablet, groups: _added);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.list), findsOneWidget);
      expect(find.text(_t.settings.homeStyle.table), findsNothing);
    });
  });
}
