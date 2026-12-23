// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

/// Takes the picks the panel makes and answers them the way the store does, by
/// putting the choice into the preferences the panel watches.
class _RecordingSettings extends SettingsRepository {
  _RecordingSettings(super.db, this._preferences);

  final StreamController<AppPreferences> _preferences;
  final selections = <ServerSelection>[];
  Result<void, RepositoryFailure> answer = const Ok(null);

  @override
  Future<Result<void, RepositoryFailure>> setUpdateServer(
    ServerSelection selection,
  ) async {
    selections.add(selection);
    if (answer is Ok) {
      _preferences.add(
        preferences(
          desktopAdvanced: true,
          updateRoute: UpdateRouteChoice.server,
          updateServer: selection,
        ),
      );
    }
    return answer;
  }

  @override
  Future<Result<void, RepositoryFailure>> setUpdateRoute(
    UpdateRouteChoice choice, {
    String? proxy,
  }) async {
    final result = await super.setUpdateRoute(choice, proxy: proxy);
    _preferences.add(preferences(desktopAdvanced: true, updateRoute: choice));
    return result;
  }
}

/// The sample provider's name, which the phone's ABOUT row also draws for the
/// app: the picker's rows stand last in the tree, the settings page's first.
final _provider = find.text('Example VPN');

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late StreamController<AppPreferences> stream;
  late _RecordingSettings settings;

  setUp(() {
    db = AppDatabase.inMemory();
    stream = StreamController<AppPreferences>();
    settings = _RecordingSettings(db, stream);
  });
  tearDown(() async {
    await stream.close();
    await db.close();
  });

  Future<void> pumpSettings(
    WidgetTester tester,
    ShellMode mode, {
    AppPreferences? initial,
  }) async {
    stream.add(initial ?? preferences(desktopAdvanced: true));
    final overrides = <Override>[
      // A drift stream outlives the tree; the section it feeds is not under test.
      subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
      preferencesProvider.overrideWith((ref) => stream.stream),
      configGroupsProvider.overrideWith(
        (ref) => Stream.value([
          ProviderWithServers(provider: manualProvider, servers: const []),
          ...sampleProviders(),
        ]),
      ),
      settingsRepositoryProvider.overrideWithValue(settings),
    ];
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      overrides: overrides,
      // The screen shows its loader until the preferences stream emits, and
      // that stream rebuilds on a ticker: frames are pumped by hand instead.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> openPanel(WidgetTester tester, ShellMode mode) async {
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);
    if (mode == ShellMode.mobile) {
      await tester.scrollUntilVisible(
        find.text(_labels.settings.updates.title),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpFrames(tester);
    }
    await tester.tap(find.text(_labels.settings.updates.title));
    await pumpFrames(tester);
  }

  /// The phone's whole card opens the choice; the desktop's «Change» does.
  Future<void> openPicker(
    WidgetTester tester,
    ShellMode mode,
    String shownTitle,
  ) async {
    await tester.tap(
      mode.isDesktopScope
          ? find.text(_labels.serverSelection.change)
          : find.text(shownTitle),
    );
    await pumpFrames(tester);
  }

  bool rowSelected(WidgetTester tester, String label) =>
      tester
          .widget<StandardChoiceRow>(
            find.widgetWithText(StandardChoiceRow, label),
          )
          .selected;

  // The panel's three rows, which the picker replaces.
  final choices = find.byType(StandardChoiceRow);
  final choose = _labels.settings.routing.route.chooseServer;
  final serverRow = _labels.settings.updates.server;

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    group('on the ${mode.name} shell', () {
      testWidgets('the third row is picked before a server is chosen and '
          'stores nothing', (tester) async {
        await pumpSettings(tester, mode);
        await openPanel(tester, mode);

        expect(find.text(serverRow), findsOneWidget);
        expect(find.text(choose), findsNothing);

        await tester.tap(find.text(serverRow));
        await pumpFrames(tester);

        expect(rowSelected(tester, serverRow), isTrue);
        expect(rowSelected(tester, _labels.settings.updates.direct), isFalse);
        expect(find.text(choose), findsOneWidget);
        expect(settings.selections, isEmpty);
        expect(
          (await db.select(db.appSettings).getSingle()).updateRoute,
          UpdateRouteChoice.directly,
        );
      });

      testWidgets('the button opens the providers under the back arrow, and '
          'a server pick is stored and shown', (tester) async {
        await pumpSettings(tester, mode);
        await openPanel(tester, mode);
        await tester.tap(find.text(serverRow));
        await pumpFrames(tester);

        await openPicker(tester, mode, choose);
        expect(
          find.text(_labels.serverSelection.chooseProvider),
          findsOneWidget,
        );
        expect(choices, findsNothing);
        expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);

        await tester.tap(_provider.last);
        await pumpFrames(tester);
        await tester.tap(find.text('Amsterdam'));
        await pumpFrames(tester);

        expect(settings.selections, [const SelectedServer(101)]);
        expect(choices, findsNWidgets(3));
        expect(rowSelected(tester, serverRow), isTrue);
        expect(find.text('Amsterdam'), findsOneWidget);
        expect(_provider.first, findsOneWidget);
        expect(find.byType(CountryFlag), findsOneWidget);
      });

      testWidgets("a provider's Auto is stored as that provider's", (
        tester,
      ) async {
        await pumpSettings(tester, mode);
        await openPanel(tester, mode);
        await tester.tap(find.text(serverRow));
        await pumpFrames(tester);

        await openPicker(tester, mode, choose);
        await tester.tap(_provider.last);
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.serverSelection.auto.title).last);
        await pumpFrames(tester);

        expect(settings.selections, [SelectedBalancer.ofProvider(42)]);
        expect(
          find.descendant(
            of: find.byType(SelectServerButton),
            matching: find.text(_labels.serverSelection.auto.title),
          ),
          findsOneWidget,
        );
        expect(_provider.first, findsOneWidget);
      });

      testWidgets('Auto across every provider is stored as such', (
        tester,
      ) async {
        await pumpSettings(tester, mode);
        await openPanel(tester, mode);
        await tester.tap(find.text(serverRow));
        await pumpFrames(tester);

        await openPicker(tester, mode, choose);
        await tester.tap(find.text(_labels.serverSelection.auto.title).last);
        await pumpFrames(tester);

        expect(settings.selections, [const SelectedAllProviders()]);
        expect(choices, findsNWidgets(3));
        expect(rowSelected(tester, serverRow), isTrue);
      });

      testWidgets('the picker marks the stored server, and back leaves the '
          'choice as it was', (tester) async {
        await pumpSettings(
          tester,
          mode,
          initial: preferences(
            desktopAdvanced: true,
            updateRoute: UpdateRouteChoice.server,
            updateServer: const SelectedServer(101),
          ),
        );
        await openPanel(tester, mode);
        expect(find.text('Amsterdam'), findsOneWidget);

        await openPicker(tester, mode, 'Amsterdam');
        await tester.tap(find.byIcon(GlitchIcons.arrowBack));
        await pumpFrames(tester);

        expect(settings.selections, isEmpty);
        expect(choices, findsNWidgets(3));
        expect(find.text('Amsterdam'), findsOneWidget);
      });

      testWidgets('a failed pick is reported and leaves the stored route', (
        tester,
      ) async {
        settings.answer = const Err(ServerMissing(101));
        await pumpSettings(tester, mode);
        await openPanel(tester, mode);
        await tester.tap(find.text(serverRow));
        await pumpFrames(tester);

        await openPicker(tester, mode, choose);
        await tester.tap(_provider.last);
        await pumpFrames(tester);
        await tester.tap(find.text('Amsterdam'));
        await pumpFrames(tester);

        expect(find.text(_labels.providerGroup.serverMissing), findsOneWidget);
        expect(rowSelected(tester, _labels.settings.updates.direct), isTrue);
        expect(rowSelected(tester, serverRow), isFalse);
      });

      testWidgets('a server choice the store has lost reads as none chosen', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          mode,
          initial: preferences(
            desktopAdvanced: true,
            updateRoute: UpdateRouteChoice.server,
          ),
        );
        await openPanel(tester, mode);

        expect(rowSelected(tester, serverRow), isTrue);
        expect(find.text(choose), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a choice naming a server that is no longer listed reads as '
          'none chosen', (tester) async {
        await pumpSettings(
          tester,
          mode,
          initial: preferences(
            desktopAdvanced: true,
            updateRoute: UpdateRouteChoice.server,
            updateServer: const SelectedServer(999),
          ),
        );
        await openPanel(tester, mode);

        expect(find.text(choose), findsOneWidget);
      });

      testWidgets('Directly stores itself and leaves the server row', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          mode,
          initial: preferences(
            desktopAdvanced: true,
            updateRoute: UpdateRouteChoice.server,
            updateServer: const SelectedServer(101),
          ),
        );
        await openPanel(tester, mode);

        await tester.tap(find.text(_labels.settings.updates.direct));
        await pumpFrames(tester);

        expect(
          (await db.select(db.appSettings).getSingle()).updateRoute,
          UpdateRouteChoice.directly,
        );
        expect(rowSelected(tester, _labels.settings.updates.direct), isTrue);
        expect(find.text('Amsterdam'), findsNothing);
      });
    });
  }

  testWidgets('the Settings row reads the route in force', (tester) async {
    await pumpSettings(
      tester,
      ShellMode.desktopAdvanced,
      initial: preferences(
        desktopAdvanced: true,
        updateRoute: UpdateRouteChoice.server,
        updateServer: const SelectedAllProviders(),
      ),
    );
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    expect(find.text(serverRow), findsOneWidget);
  });
}
