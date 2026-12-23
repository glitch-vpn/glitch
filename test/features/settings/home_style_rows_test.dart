// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';

final _labels = AppLocale.en.buildSync();

/// Keeps what each setter was given, then writes it as the store does.
class _RecordingSettings extends SettingsRepository {
  _RecordingSettings(super.db);

  final homeStyles = <HomeStyle>[];
  final connectLooks = <ConnectLookChoice>[];

  @override
  Future<Result<void, RepositoryFailure>> setHomeStyle(HomeStyle style) {
    homeStyles.add(style);
    return super.setHomeStyle(style);
  }

  @override
  Future<Result<void, RepositoryFailure>> setConnectLook(
    ConnectLookChoice look,
  ) {
    connectLooks.add(look);
    return super.setConnectLook(look);
  }
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late _RecordingSettings settings;

  setUp(() {
    db = AppDatabase.inMemory();
    settings = _RecordingSettings(db);
  });
  tearDown(() => db.close());

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    HomeStyle homeStyle = HomeStyle.button,
    ConnectLookChoice? connectLook,
  }) async {
    await pumpScreen(
      tester,
      mode == ShellMode.tablet
          ? const TabletSettingsDetail()
          : const SettingsScreen(),
      mode: mode,
      overrides: settingsOverrides(
        db,
        advanced: false,
        mode: mode,
        homeStyle: homeStyle,
        connectLook: connectLook,
        repository: settings,
      ),
      // The screen waits on a preferences stream that rebuilds on a ticker.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.tap(find.text(_labels.settings.interfaceSection));
      await pumpFrames(tester);
    }
  }

  Future<void> open(WidgetTester tester, String row) async {
    await tester.tap(find.text(row));
    await pumpFrames(tester);
  }

  final homeStyle = _labels.settings.homeStyle;
  final connectButton = _labels.settings.connectButton;

  group('Home style', () {
    testWidgets('the phone offers Button and List and no Table', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);
      expect(find.text(homeStyle.button), findsOneWidget, reason: 'the value');

      await open(tester, homeStyle.title);

      expect(find.text(homeStyle.button), findsNWidgets(2));
      expect(find.text(homeStyle.list), findsOneWidget);
      expect(find.text(homeStyle.table), findsNothing);
    });

    testWidgets('a stored Table is the desktop\'s', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        homeStyle: HomeStyle.table,
      );

      debugDefaultTargetPlatformOverride = null;
      expect(find.text(homeStyle.table), findsOneWidget);
    });

    testWidgets('a stored Table reads as Button off the desktop', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile, homeStyle: HomeStyle.table);

      expect(find.text(homeStyle.table), findsNothing);
      expect(find.text(homeStyle.button), findsOneWidget);
    });

    testWidgets('a pick applies the style and closes the container', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, homeStyle.title);

      await tester.tap(find.text(homeStyle.list));
      await pumpFrames(tester);

      expect(settings.homeStyles, [HomeStyle.list]);
      expect(
        (await db.select(db.appSettings).getSingle()).homeStyle,
        HomeStyle.list,
      );
      expect(find.text(homeStyle.list), findsNothing);
    });

    testWidgets('the style in force only closes the container', (tester) async {
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, homeStyle.title);

      await tester.tap(find.text(homeStyle.button).last);
      await pumpFrames(tester);

      expect(settings.homeStyles, isEmpty);
      expect(find.text(homeStyle.list), findsNothing);
    });

    testWidgets('the desktop stands the Homes inline and a pick applies', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.desktopSimple);

      expect(find.text(homeStyle.table), findsOneWidget);
      expect(find.text(homeStyle.list), findsOneWidget);

      await tester.tap(find.text(homeStyle.table));
      await pumpFrames(tester);

      expect(settings.homeStyles, [HomeStyle.table]);
    });

    testWidgets('a tap on the style in force writes nothing', (tester) async {
      await pumpSettings(tester, ShellMode.desktopSimple);

      await tester.tap(find.text(homeStyle.button));
      await pumpFrames(tester);

      expect(settings.homeStyles, isEmpty);
    });

    testWidgets('the tablet draws General and Interface rows with no Table', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.tablet);

      expect(
        find.text(_labels.settings.advancedSettings.title),
        findsOneWidget,
      );
      await open(tester, homeStyle.title);
      expect(find.text(homeStyle.table), findsNothing);
    });
  });

  group('Connect button', () {
    testWidgets('the row names the look in force', (tester) async {
      await pumpSettings(tester, ShellMode.mobile);

      expect(find.text(connectButton.title), findsOneWidget);
      expect(find.text(connectButton.glitchDog), findsOneWidget);
    });

    testWidgets('the row names a stored look', (tester) async {
      await pumpSettings(
        tester,
        ShellMode.mobile,
        connectLook: ConnectLookChoice.powerComet,
      );

      expect(find.text(connectButton.powerComet), findsOneWidget);
    });

    testWidgets('a pick applies the look and closes the container', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, connectButton.title);

      expect(find.text(connectButton.glitchDog), findsNWidgets(2));
      await tester.tap(find.text(connectButton.powerComet));
      await pumpFrames(tester);

      expect(settings.connectLooks, [ConnectLookChoice.powerComet]);
      expect(find.text(connectButton.powerComet), findsNothing);
    });

    testWidgets('the desktop stands the looks inline and a pick applies', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        ShellMode.desktopSimple,
        connectLook: ConnectLookChoice.powerComet,
      );

      await tester.tap(find.text(connectButton.powerComet));
      await pumpFrames(tester);
      expect(settings.connectLooks, isEmpty, reason: 'the look in force');

      await tester.tap(find.text(connectButton.glitchDog));
      await pumpFrames(tester);
      expect(settings.connectLooks, [ConnectLookChoice.glitchDog]);
    });

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('the row is hidden under List on ${mode.name}', (
        tester,
      ) async {
        await pumpSettings(tester, mode, homeStyle: HomeStyle.list);

        expect(find.text(homeStyle.title), findsOneWidget);
        expect(find.text(connectButton.title), findsNothing);
      });
    }
  });
}
