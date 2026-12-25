// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show CheckedState;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';

final _labels = AppLocale.en.buildSync();

/// Keeps what the setters were given and whether the scale's choice was still
/// on screen when it arrived.
class _RecordingSettings extends SettingsRepository {
  _RecordingSettings(super.db, this.choiceOnScreen);

  final bool Function() choiceOnScreen;
  final scales = <double>[];
  final scaleWrittenWithChoiceOnScreen = <bool>[];
  final palettes = <LightPalette>[];
  final themeModes = <AppThemeMode>[];

  @override
  Future<Result<void, RepositoryFailure>> setInterfaceScale(double scale) {
    scales.add(scale);
    scaleWrittenWithChoiceOnScreen.add(choiceOnScreen());
    return super.setInterfaceScale(scale);
  }

  @override
  Future<Result<void, RepositoryFailure>> setLightPalette(
    LightPalette palette,
  ) {
    palettes.add(palette);
    return super.setLightPalette(palette);
  }

  @override
  Future<Result<void, RepositoryFailure>> setThemeMode(AppThemeMode mode) {
    themeModes.add(mode);
    return super.setThemeMode(mode);
  }
}

/// What no golden shows: a choice row's checked flag for a screen reader, and
/// the scale reaching its setting only after the container has left.
void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late _RecordingSettings settings;
  late WidgetTester currentTester;

  setUp(() {
    db = AppDatabase.inMemory();
    // The sheet's rows are led by «Aa» and the select's list holds the option
    // «1.25», which nothing else on the screen draws.
    settings = _RecordingSettings(
      db,
      () =>
          currentTester.any(find.text('Aa')) ||
          currentTester.any(find.text('1.25')),
    );
  });
  tearDown(() => db.close());

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    bool interface = true,
  }) async {
    currentTester = tester;
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: settingsOverrides(
        db,
        advanced: false,
        mode: mode,
        repository: settings,
      ),
      // The screen waits on a preferences stream that rebuilds on a ticker.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    if (mode == ShellMode.mobile && interface) {
      await tester.tap(find.text(_labels.settings.interfaceSection));
      await pumpFrames(tester);
    }
  }

  bool inForce(WidgetTester tester, String label) =>
      tester
          .getSemantics(find.widgetWithText(StandardChoiceRow, label))
          .getSemanticsData()
          .flagsCollection
          .isChecked ==
      CheckedState.isTrue;

  Future<void> open(WidgetTester tester, String row) async {
    await tester.tap(find.text(row));
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('a language pick is stored on the ${mode.name}', (
      tester,
    ) async {
      await pumpSettings(tester, mode, interface: false);
      await open(tester, _labels.settings.language.title);
      await tester.tap(find.text(_labels.settings.language.de));
      await pumpFrames(tester);

      expect((await settings.read()).localeCode, 'de');
      expect(find.text(_labels.settings.language.de), findsNothing);
    });
  }

  group('on the phone', () {
    testWidgets('App theme and Interface scale are rows naming their value', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.mobile);

      expect(find.text(_labels.settings.theme.title), findsOneWidget);
      expect(find.text(_labels.settings.theme.dark), findsOneWidget);
      expect(find.text(_labels.settings.scale.title), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text(_labels.settings.theme.lightRose), findsNothing);
      expect(find.text('1.25'), findsNothing);
    });

    testWidgets('the theme sheet lists four themes with the one in force', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, _labels.settings.theme.title);

      final names = _labels.settings.theme;
      expect(inForce(tester, names.dark), isTrue);
      expect(inForce(tester, names.lightNeutral), isFalse);
      expect(inForce(tester, names.lightRose), isFalse);
      expect(inForce(tester, names.lightCyan), isFalse);
      handle.dispose();
    });

    testWidgets(
      'a theme pick applies and closes; the one in force only closes',
      (tester) async {
        await pumpSettings(tester, ShellMode.mobile);
        await open(tester, _labels.settings.theme.title);

        await tester.tap(find.text(_labels.settings.theme.dark).last);
        await pumpFrames(tester);
        expect(settings.themeModes, isEmpty);
        expect(find.text(_labels.settings.theme.lightRose), findsNothing);

        await open(tester, _labels.settings.theme.title);
        await tester.tap(find.text(_labels.settings.theme.lightRose));
        await pumpFrames(tester);

        expect(settings.palettes, [LightPalette.rose]);
        expect(settings.themeModes, [AppThemeMode.light]);
        expect(find.text(_labels.settings.theme.lightCyan), findsNothing);
      },
    );

    testWidgets('the scale sheet lists four scales, each led by Aa', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, _labels.settings.scale.title);

      expect(inForce(tester, '1'), isTrue);
      for (final value in const ['0.75', '1.25', '1.5']) {
        expect(inForce(tester, value), isFalse);
      }
      expect(find.text('Aa'), findsNWidgets(4));
      handle.dispose();
    });

    testWidgets(
      'a scale pick reaches the setting only once the sheet is gone',
      (tester) async {
        await pumpSettings(tester, ShellMode.mobile);
        await open(tester, _labels.settings.scale.title);

        await tester.tap(find.text('1.25'));
        await tester.pump();
        expect(settings.scales, isEmpty, reason: 'the sheet is leaving');

        await pumpFrames(tester, frames: 20);

        expect(settings.scales, [1.25]);
        expect(settings.scaleWrittenWithChoiceOnScreen, [false]);
      },
    );

    testWidgets('the scale in force only closes the sheet', (tester) async {
      await pumpSettings(tester, ShellMode.mobile);
      await open(tester, _labels.settings.scale.title);

      await tester.tap(find.text('1').last);
      await pumpFrames(tester, frames: 20);

      expect(settings.scales, isEmpty);
      expect(find.text('Aa'), findsNothing);
    });
  });

  group('on the desktop', () {
    testWidgets('App theme keeps its swatches inline and applies a pick', (
      tester,
    ) async {
      await pumpSettings(tester, ShellMode.desktopSimple);

      await tester.tap(find.byTooltip(_labels.settings.theme.lightCyan));
      await pumpFrames(tester);

      expect(settings.palettes, [LightPalette.cyan]);
    });

    testWidgets(
      'Interface scale is a select that applies after its list closes',
      (tester) async {
        await pumpSettings(tester, ShellMode.desktopSimple);

        await tester.tap(find.byType(GlitchSelect<double>));
        await pumpFrames(tester);
        await tester.tap(find.text('1.25'));
        await tester.pump();
        expect(settings.scales, isEmpty, reason: 'the list is closing');

        await pumpFrames(tester, frames: 20);

        expect(settings.scales, [1.25]);
        expect(settings.scaleWrittenWithChoiceOnScreen, [false]);
      },
    );
  });
}
