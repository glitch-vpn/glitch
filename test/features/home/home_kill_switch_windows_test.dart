// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/glyph_slot.dart';
import 'package:glitch/data/db/tables.dart' show HomeStyle;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/settings/presentation/app_update_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/favourites_harness.dart';
import '../../support/home_harness.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  final words = AppLocale.en.buildSync();

  for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
    testWidgets('collecting leaves out the held line on $mode', (tester) async {
      await pumpHome(
        tester,
        mode: mode,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(vpn: FakeVpnService()),
          homeCollectingProvider.overrideWithValue(true),
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      expect(find.text(words.home.status.collecting), findsOneWidget);
      expect(find.text(words.home.killSwitchHolds), findsNothing);
    }, variant: windows);
  }

  for (final (scene, phase, held) in [
    ('not connected', ConnectionPhase.disconnected, true),
    ('after an error', ConnectionPhase.error, true),
    ('connecting', ConnectionPhase.connecting, false),
    ('connected', ConnectionPhase.connected, false),
  ]) {
    testWidgets('the List Home, $scene', (tester) async {
      await pumpPlayHome(
        tester,
        mode: ShellMode.desktopSimple,
        phase: phase,
        connected: phase == ConnectionPhase.connected,
        extraOverrides: [
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      expect(
        find.text(words.home.killSwitchHolds),
        held ? findsOneWidget : findsNothing,
      );
    }, variant: windows);
  }

  for (final collecting in [false, true]) {
    testWidgets('the List Home with no servers'
        '${collecting ? ', before the first status' : ''}', (tester) async {
      await pumpPlayHome(
        tester,
        mode: ShellMode.desktopSimple,
        groups: const [],
        collecting: collecting,
        extraOverrides: [
          windowsKillSwitchProvider.overrideWithValue(
            const WindowsKillSwitchState(on: true, reported: true),
          ),
        ],
      );
      expect(
        find.text(words.home.killSwitchHolds),
        collecting ? findsNothing : findsOneWidget,
      );
      expect(find.text(words.home.empty.title), findsOneWidget);
    }, variant: windows);
  }

  for (final service in [
    WindowsServicePresence.running,
    WindowsServicePresence.stopped,
    WindowsServicePresence.absent,
  ]) {
    for (final (style, mode) in [
      (HomeStyle.button, ShellMode.desktopSimple),
      (HomeStyle.list, ShellMode.desktopSimple),
      (HomeStyle.table, ShellMode.desktopAdvanced),
    ]) {
      for (final size in [mode.frame, const Size(1600, 1000)]) {
        testWidgets('disconnected says it with the service ${service.name}: '
            '${style.name}, ${mode.name}, ${size.width.round()} wide', (
          tester,
        ) async {
          await pumpHomeOver(
            tester,
            root: const HomeShell(animate: false),
            mode: mode,
            size: size,
            phase: ConnectionPhase.disconnected,
            extraOverrides: [
              homeStyleProvider.overrideWithValue(style),
              homeCollectingProvider.overrideWithValue(false),
              windowsKillSwitchProvider.overrideWithValue(
                WindowsKillSwitchState(service: service, on: true),
              ),
            ],
          );
          expect(
            find.text(words.home.killSwitchHolds).hitTestable(),
            findsOneWidget,
          );
        }, variant: windows);
      }
    }
  }

  testWidgets('the List Home whose servers cannot be read', (tester) async {
    await pumpHomeOver(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      groupsStream: Stream.error(const StoreKeyUnavailable()),
      extraOverrides: [
        homeStyleProvider.overrideWithValue(HomeStyle.list),
        windowsKillSwitchProvider.overrideWithValue(
          const WindowsKillSwitchState(on: true, reported: true),
        ),
      ],
    );
    expect(find.text(words.storeFailure.title), findsOneWidget);
    expect(find.text(words.home.killSwitchHolds), findsOneWidget);
  }, variant: windows);

  testWidgets('the line stands after the state, or under it where the room is '
      'short, in Russian and German', (tester) async {
    for (final locale in [AppLocale.ru, AppLocale.de]) {
      final texts = (await tester.runAsync(locale.build))!;
      for (final (width, scale, beside) in [
        (360.0, 1.0, true),
        (320.0, 2.0, false),
      ]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await pumpPlayHome(
          tester,
          locale: locale,
          size: Size(width, 780),
          extraOverrides: [
            windowsKillSwitchHoldsProvider.overrideWithValue(true),
          ],
        );
        final state = tester.getRect(find.text(texts.home.status.notConnected));
        final line = tester.getRect(find.byType(KillSwitchStatusLine));
        final glyph = tester.getRect(
          find.descendant(
            of: find.byType(KillSwitchStatusLine),
            matching: find.byType(GlyphSlot),
          ),
        );
        final reason = '${locale.languageCode} at $width';
        if (beside) {
          expect(line.left - state.right, 16, reason: reason);
          expect(line.center.dy, closeTo(state.center.dy, 0.5), reason: reason);
        } else {
          expect(line.left, state.left, reason: reason);
          expect(line.top, greaterThan(state.bottom), reason: reason);
          // The glyph is on the first of the wrapped lines.
          expect(line.height, greaterThan(state.height), reason: reason);
          expect(glyph.center.dy, lessThan(line.center.dy), reason: reason);
        }
        expect(tester.takeException(), isNull, reason: reason);
        await tester.pumpWidget(const SizedBox.shrink());
      }
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    }
  });

  testWidgets('an update check warns with no action', (tester) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const Material(child: AppUpdateGroup()),
      overrides: [
        ...homeOverrides(vpn: FakeVpnService()),
        windowsKillSwitchProvider.overrideWithValue(
          const WindowsKillSwitchState(on: true, reported: true),
        ),
      ],
    );
    await tester.tap(find.text(words.settings.about.update.checkNow));
    await pumpFrames(tester);

    final toast = tester.widget<GlitchToast>(find.byType(GlitchToast));
    expect(toast.type, GlitchToastType.warning);
    expect(toast.actionLabel, isNull);
    expect(find.text(words.settings.killSwitch.connectFirst), findsOneWidget);
  }, variant: windows);

  testWidgets('Check ping shows the time of the server and says nothing', (
    tester,
  ) async {
    final store = await storeWithGroups(names: ['Alpha']);
    final server = store.groups.single.servers.single;
    final vpn = FakeVpnService()..pingDelays = {server.rawLink: 41};
    final live = LiveGroups(advancedHomeContainer);
    addTearDown(live.stream.close);
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      vpn: vpn,
      groupsStream: live.stream.stream,
      extra: [
        windowsKillSwitchProvider.overrideWithValue(
          const WindowsKillSwitchState(on: true, reported: true),
        ),
      ],
    );
    await live.push(tester);
    expect(find.text('41'), findsNothing);

    await rightClickOn(tester, find.text('Alpha'));
    await tester.tap(find.text(words.serverSelection.serverMenu.checkPing));
    await pumpFrames(tester);
    await live.push(tester);

    expect(find.text('41'), findsOneWidget);
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets('Check ping of a server the switch lets nobody ping says to '
      'connect first', (tester) async {
    final store = await storeWithGroups(names: ['Alpha']);
    final group = store.groups.single;
    final vpn = FakeVpnService();
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: [
        ProviderWithServers(
          provider: group.provider,
          servers: [
            group.servers.single.copyWith(
              rawLink:
                  'vless://id@a.test:443?security=tls'
                  '&ech=a.test%2Budp%3A%2F%2F192.0.2.1%3A53#Alpha',
            ),
          ],
        ),
      ],
      vpn: vpn,
      extra: [
        windowsKillSwitchProvider.overrideWithValue(
          const WindowsKillSwitchState(on: true, reported: true),
        ),
      ],
    );

    await rightClickOn(tester, find.text('Alpha'));
    await tester.tap(find.text(words.serverSelection.serverMenu.checkPing));
    await pumpFrames(tester);

    expect(vpn.pingedLinks, isEmpty);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).message,
      words.settings.killSwitch.connectFirst,
    );
  }, variant: windows);
}
