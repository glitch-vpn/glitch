// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_pipeline.dart' show GeoSourceNotFetched;
import 'package:glitch/data/vpn/vpn_service.dart' show GeoNotReady;
import 'package:glitch/features/settings/presentation/app_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_split_tunneling_host.dart';

// K35's split tunnelling (TV60, TV61, TV67, TV68, TV62): a screen under
// Settings with the rule type and Hide system apps in the lead and the apps in
// main.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

final _t = AppLocale.en.translations.settings.routing;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('opens on Bypass VPN in All through VPN, on the first app', (
    tester,
  ) async {
    await openTvSplitTunneling(tester);

    expect(ruleTypeInForce(tester), _t.list.bypass);
    expect(tickedApps(tester), ['Kodi', 'Plex', 'VLC']);
    expect(focusedSpot(), 'Kodi');
  });

  testWidgets('opens on Through VPN in Selected only', (tester) async {
    await openTvSplitTunneling(tester, mode: CatchAll.directAll);

    expect(ruleTypeInForce(tester), _t.list.through);
    expect(tickedApps(tester), ['Twitch']);
  });

  group('the rule type', () {
    testWidgets('passing it changes nothing', (tester) async {
      await openTvSplitTunneling(tester);
      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _t.list.bypass);

      await pressKeys(tester, [_down]);

      expect(focusedSpot(), _t.list.through);
      expect(ruleTypeInForce(tester), _t.list.bypass);
      expect(tickedApps(tester), ['Kodi', 'Plex', 'VLC']);

      await pressKeys(tester, [_up, _down]);
      expect(ruleTypeInForce(tester), _t.list.bypass);
    });

    testWidgets('OK picks it and the list keeps its rows and order', (
      tester,
    ) async {
      await openTvSplitTunneling(tester);
      final before = listedApps(tester);
      await pressKeys(tester, [_left, _down, _select]);

      expect(ruleTypeInForce(tester), _t.list.through);
      expect(tickedApps(tester), ['Twitch']);
      expect(listedApps(tester), before);
      expect(focusedSpot(), _t.list.through);
      expect(find.text(_t.wizard.movesHere.bypass), findsNWidgets(3));
    });

    testWidgets('↓ from Through VPN stays on it, and ↑ from the first app '
        'goes to the way back', (tester) async {
      await openTvSplitTunneling(tester);
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), AppLocale.en.translations.navigation.settings);

      await pressKeys(tester, [_down, _left, _down, _down]);
      expect(focusedSpot(), _t.list.through);
    });

    testWidgets('← returns to the lead row the D-pad left, → to the list', (
      tester,
    ) async {
      await openTvSplitTunneling(tester);
      await pressKeys(tester, [_left, _down, _right]);
      expect(focusedSpot(), 'Kodi');

      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _t.list.through);
    });
  });

  group('a tick', () {
    testWidgets('adds a rule through the controller and the row stays', (
      tester,
    ) async {
      final repository = await openTvSplitTunneling(tester);
      final before = listedApps(tester);

      await pressKeys(tester, [_down, _down, _select]);

      expect(focusedSpot(), 'Spotify');
      expect(repository.added, [
        (1, RuleKind.app, 'com.spotify.tv.android', RuleOutcome.direct),
      ]);
      expect(tickedApps(tester), ['Kodi', 'Plex', 'Spotify', 'VLC']);
      expect(listedApps(tester), before);
    });

    testWidgets('on a ticked row removes the rule', (tester) async {
      final repository = await openTvSplitTunneling(tester);

      await pressKeys(tester, [_select]);

      expect(repository.deleted, [1]);
      expect(tickedApps(tester), ['Plex', 'VLC']);
      expect(focusedSpot(), 'Kodi');
    });

    testWidgets('on an app of the other list moves it', (tester) async {
      final repository = await openTvSplitTunneling(tester);

      await downTo(tester, 'Twitch');
      await pressKeys(tester, [_select]);

      expect(repository.edited, [(3, null, null, RuleOutcome.direct)]);
      expect(tickedApps(tester), ['Kodi', 'Plex', 'Twitch', 'VLC']);
      expect(focusedSpot(), 'Twitch');
    });
  });

  group('Hide system apps', () {
    testWidgets('filters, and is on again when the screen is reopened', (
      tester,
    ) async {
      await openTvSplitTunneling(tester);
      expect(find.text('Chromecast built-in'), findsNothing);

      await pressKeys(tester, [_left, _up, _select]);
      expect(focusedSpot(), _t.appPicker.hideSystemApps);
      expect(find.text('Chromecast built-in'), findsOneWidget);

      await pressBack(tester);
      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(find.text('Chromecast built-in'), findsNothing);
    });
  });

  testWidgets('a key pressed while the apps load keeps the D-pad where it is', (
    tester,
  ) async {
    final loaded = Completer<void>();
    await openTvSplitTunneling(
      tester,
      installedApps: FakeInstalledApps(listed: loaded.future),
    );
    expect(focusedSpot(), _t.appPicker.hideSystemApps);

    await pressKeys(tester, [_select]);
    loaded.complete();
    await settleTv(tester);

    expect(focusedSpot(), _t.appPicker.hideSystemApps);
    expect(find.text('Chromecast built-in'), findsOneWidget);
  });

  testWidgets('a row reached at the foot stands above the fade', (
    tester,
  ) async {
    await openTvSplitTunneling(tester);
    await downTo(tester, 'YouTube');
    await settleTv(tester);

    expectFocusAboveFade(tester);
  });

  testWidgets('a long listing builds only the rows in view', (tester) async {
    await openTvSplitTunneling(
      tester,
      installedApps: FakeInstalledApps(
        launchableApps: [
          for (var index = 0; index < 200; index++)
            FakeInstalledApps.app('App $index', 'com.example.app$index'),
        ],
      ),
    );

    final built = find.byType(AppChoiceRow).evaluate().length;
    expect(built, greaterThan(3));
    expect(built, lessThan(40), reason: 'of 200 apps');

    await downTo(tester, 'App 12');
    await settleTv(tester);
    expectFocusAboveFade(tester);
    expect(find.byType(AppChoiceRow).evaluate().length, lessThan(40));
  });

  group('leaving', () {
    testWidgets('after a tick with the tunnel up raises one toast on '
        'Reconnect', (tester) async {
      await openTvSplitTunneling(tester, sessionUp: true);
      await pressKeys(tester, [_select, _down, _select]);
      expect(find.text(_t.appliesOnNextConnection), findsNothing);

      await pressBack(tester);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.appliesOnNextConnection), findsOneWidget);
      expect(focusedSpot(), 'toast action');
    });

    testWidgets('after a tick with the tunnel down raises none', (
      tester,
    ) async {
      await openTvSplitTunneling(tester);
      await pressKeys(tester, [_select]);

      await pressBack(tester);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.appliesOnNextConnection), findsNothing);
      expect(focusedSpot(), _t.splitTunneling);
    });

    testWidgets('after a tick whose write lands behind the way back is raised '
        'once it has', (tester) async {
      final repository = await openTvSplitTunneling(tester, sessionUp: true);
      final landing = Completer<void>();
      repository.landing = landing.future;
      await pressKeys(tester, [_select]);

      await pressBack(tester);
      await pumpFrames(tester, frames: 3);
      expect(find.text(_t.appliesOnNextConnection), findsNothing);
      landing.complete();
      await pumpFrames(tester, frames: 3);

      expect(repository.deleted, [1]);
      expect(find.text(_t.appliesOnNextConnection), findsOneWidget);
    });

    testWidgets('with nothing changed raises none', (tester) async {
      await openTvSplitTunneling(tester, sessionUp: true);
      await pressKeys(tester, [_left, _down, _select]);

      await pressBack(tester);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.appliesOnNextConnection), findsNothing);
    });

    testWidgets('OK on Reconnect restarts the connection', (tester) async {
      final reconnects = <String>[];
      await openTvSplitTunneling(
        tester,
        sessionUp: true,
        reconnect: () async {
          reconnects.add('reconnect');
          return const Ok(null);
        },
      );
      await pressKeys(tester, [_select]);
      await pressBack(tester);
      await pumpFrames(tester, frames: 3);

      await pressKeys(tester, [_select]);

      expect(reconnects, ['reconnect']);
    });

    testWidgets('a Reconnect the geo files are not ready for brings the '
        'notice back with the reason, in focus', (tester) async {
      await openTvSplitTunneling(
        tester,
        sessionUp: true,
        reconnect: () async => const Err(GeoNotReady(GeoSourceNotFetched(1))),
      );
      await pressKeys(tester, [_select]);
      await pressBack(tester);
      await pumpFrames(tester, frames: 3);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);

      expect(find.byType(GlitchToast), findsOneWidget);
      expect(
        find.text(AppLocale.en.translations.geo.refresh.notFetched),
        findsOneWidget,
      );
      expect(focusedSpot(), 'toast action');
    });
  });
}
