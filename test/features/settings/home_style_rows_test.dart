// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_mode_provider.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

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
    final List<Override> overrides = [
      // The Home in force follows the shell the screen stands for.
      shellModeProvider.overrideWithValue(mode),
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith(
        (ref) => Stream.value(
          preferences(homeStyle: homeStyle, connectLook: connectLook),
        ),
      ),
      appDatabaseProvider.overrideWithValue(db),
      settingsRepositoryProvider.overrideWithValue(settings),
    ];
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides,
      // The screen waits on a preferences stream that rebuilds on a ticker.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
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

    testWidgets(
      'a stored Table is for the desktop and reads as Button elsewhere',
      (tester) async {
        await pumpSettings(
          tester,
          ShellMode.desktopSimple,
          homeStyle: HomeStyle.table,
        );
        expect(find.text(homeStyle.table), findsOneWidget);

        await pumpSettings(
          tester,
          ShellMode.mobile,
          homeStyle: HomeStyle.table,
        );
        expect(find.text(homeStyle.table), findsNothing);
        expect(find.text(homeStyle.button), findsOneWidget);
      },
    );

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

    testWidgets(
      'the desktop offers Table in its drawer and a pick applies it',
      (tester) async {
        await pumpSettings(tester, ShellMode.desktopSimple);
        await open(tester, homeStyle.title);

        expect(find.text(homeStyle.table), findsOneWidget);

        await tester.tap(find.text(homeStyle.table));
        await pumpFrames(tester);

        expect(settings.homeStyles, [HomeStyle.table]);
        expect(find.text(homeStyle.table), findsNothing);
      },
    );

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
        ShellMode.desktopSimple,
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

    testWidgets('the look in force only closes the container', (tester) async {
      await pumpSettings(tester, ShellMode.desktopSimple);
      await open(tester, connectButton.title);

      await tester.tap(find.text(connectButton.glitchDog).last);
      await pumpFrames(tester);

      expect(settings.connectLooks, isEmpty);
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
