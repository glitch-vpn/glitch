// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_radio.dart';
import 'package:glitch/data/data_providers.dart' show storedLinkCacheProvider;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/stored_configs.dart'
    show StoredLinkCache;
import 'package:glitch/i18n/translations.g.dart';

import '../../support/diagnostics_step_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

bool _runEnabled(WidgetTester tester) =>
    tester
        .widget<GlitchButton>(
          find.widgetWithText(GlitchButton, _labels.diagnostics.run),
        )
        .onPressed !=
    null;

Finder get _fields => find.byType(GlitchField);

Future<void> _openAddresses(WidgetTester tester) async {
  await tester.tap(find.text(_labels.diagnostics.checkAddresses.toUpperCase()));
  await pumpFrames(tester);
}

Future<void> _type(WidgetTester tester, int index, String text) async {
  await tester.enterText(
    find.descendant(of: _fields.at(index), matching: find.byType(EditableText)),
    text,
  );
  await tester.pump();
}

/// Moves the focus off the field, which is what saves it.
Future<void> _leaveField(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late FakeCheckSettings settings;
  late List<ProviderWithServers> ran;

  tearDown(() => db.close());

  setUp(() {
    db = AppDatabase.inMemory();
    settings = FakeCheckSettings(defaultCheckAddresses, db);
    ran = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    List<ProviderWithServers>? groups,
    ShellMode mode = ShellMode.mobile,
  }) => pumpDiagnosticsStep(
    tester,
    settings: settings,
    groups: groups ?? threeProviders(),
    onRun: ran.add,
    mode: mode,
  );

  group('the caption of a large provider', () {
    testWidgets('says the fifty servers the run checks', (tester) async {
      var cachesRead = 0;
      await pumpDiagnosticsStep(
        tester,
        settings: settings,
        groups: diagnosticsSampleProviders(),
        onRun: ran.add,
        overrides: [
          storedLinkCacheProvider.overrideWith((ref) {
            cachesRead++;
            return StoredLinkCache();
          }),
        ],
      );

      expect(find.text('4200 servers, 50 to check'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open Nodes')).value,
        '4200 servers, 50 to check',
      );
      expect(find.textContaining('to check'), findsOneWidget);
      expect(cachesRead, 0);
    });
  });

  group('the provider choice', () {
    testWidgets('lists a row for each provider with servers', (tester) async {
      await pump(
        tester,
        groups: [...threeProviders(), groupOf(threeProviders()[1].provider, 0)],
      );

      expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
      expect(find.text('Example VPN'), findsOneWidget);
      expect(find.text('SecureNet VPN'), findsOneWidget);
      expect(find.byType(GlitchRadio), findsNWidgets(3));
    });

    List<bool> picked(WidgetTester tester) => [
      for (final radio in tester.widgetList<GlitchRadio>(
        find.byType(GlitchRadio),
      ))
        radio.value,
    ];

    testWidgets('opens with the first provider picked and Run enabled', (
      tester,
    ) async {
      await pump(tester);

      expect(picked(tester), [true, false, false]);
      expect(_runEnabled(tester), isTrue);
    });

    testWidgets('opens with the provider of a selected server picked', (
      tester,
    ) async {
      settings.selection = const SelectedServer(300);
      await pump(tester);

      expect(picked(tester), [false, false, true]);
    });

    testWidgets('opens with the provider of a selected balancer picked', (
      tester,
    ) async {
      settings.selection = SelectedBalancer.ofProvider(2);
      await pump(tester);

      expect(picked(tester), [false, true, false]);
    });

    testWidgets('one radio is picked at a time and Run reports it', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Example VPN'));
      await pumpFrames(tester);
      await tester.tap(find.text('SecureNet VPN'));
      await pumpFrames(tester);

      final picked = [
        for (final radio in tester.widgetList<GlitchRadio>(
          find.byType(GlitchRadio),
        ))
          radio.value,
      ];
      expect(picked, [false, false, true]);

      await tester.tap(find.text(_labels.diagnostics.run));
      await pumpFrames(tester);

      expect(ran.map((group) => group.provider.name), ['SecureNet VPN']);
    });
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group('the check addresses on ${mode.name}', () {
      testWidgets('are collapsed until the section is opened', (tester) async {
        await pump(tester, mode: mode);
        expect(_fields, findsNothing);

        await _openAddresses(tester);

        expect(_fields, findsNWidgets(defaultCheckAddresses.length));
      });

      testWidgets('Run is disabled when the list is empty', (tester) async {
        settings = FakeCheckSettings(const [], db);
        await pump(tester, mode: mode);
        await tester.tap(find.text('Example VPN'));
        await pumpFrames(tester);

        expect(_runEnabled(tester), isFalse);
      });

      testWidgets('an invalid address is flagged and not saved', (
        tester,
      ) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        await _type(tester, 0, 'ftp://example.com/ping');
        await _leaveField(tester);

        expect(find.text(_labels.url.schemeUnsupported), findsOneWidget);
        expect(settings.writes, isEmpty);
      });

      testWidgets('a valid edit is written through', (tester) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        await _type(tester, 0, 'https://example.com/ping');
        await _leaveField(tester);

        expect(find.text(_labels.url.schemeUnsupported), findsNothing);
        expect(settings.writes.single, [
          'https://example.com/ping',
          ...defaultCheckAddresses.skip(1),
        ]);
      });

      testWidgets('Done on an emptied address drops its row once', (
        tester,
      ) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        await _type(tester, 0, '');
        await pressKeyboardDone(tester);

        expect(tester.takeException(), isNull);
        expect(_fields, findsNWidgets(defaultCheckAddresses.length - 1));
        expect(settings.writes.single, defaultCheckAddresses.skip(1));
      });

      testWidgets('Done on a duplicate of a saved address drops its row once', (
        tester,
      ) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        await _type(tester, 0, defaultCheckAddresses[1]);
        await pressKeyboardDone(tester);

        expect(tester.takeException(), isNull);
        expect(_fields, findsNWidgets(defaultCheckAddresses.length - 1));
        expect(settings.writes.single, defaultCheckAddresses.skip(1));
      });

      testWidgets('Done on a valid address saves it once', (tester) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        await _type(tester, 0, 'https://example.com/ping');
        await pressKeyboardDone(tester);

        expect(tester.takeException(), isNull);
        expect(settings.writes.single, [
          'https://example.com/ping',
          ...defaultCheckAddresses.skip(1),
        ]);
      });

      testWidgets('Add stops at ten addresses', (tester) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);

        GlitchButton add() => tester.widget<GlitchButton>(
          find.widgetWithText(GlitchButton, _labels.diagnostics.addAddress),
        );
        for (var count = defaultCheckAddresses.length; count < 10; count++) {
          expect(add().onPressed, isNotNull);
          final link = find.widgetWithText(
            GlitchButton,
            _labels.diagnostics.addAddress,
          );
          await tester.ensureVisible(link);
          await tester.pump();
          await tester.tap(link);
          await pumpFrames(tester);
          await _type(tester, count, 'https://example.com/$count');
          await _leaveField(tester);
        }

        expect(_fields, findsNWidgets(maxCheckAddresses));
        expect(add().onPressed, isNull);
        expect(settings.addresses, hasLength(maxCheckAddresses));
      });
    });
  }

  Finder removers() => find.byWidgetPredicate(
    (widget) =>
        widget is GlitchButton && widget.semanticLabel == _labels.common.delete,
  );

  group('removing an address', () {
    testWidgets('on the phone only in the Edit mode', (tester) async {
      await pump(tester);
      await _openAddresses(tester);
      expect(removers(), findsNothing);

      await tester.tap(find.text(_labels.common.edit));
      await pumpFrames(tester);

      expect(removers(), findsNWidgets(defaultCheckAddresses.length));
      expect(find.text(_labels.common.done), findsOneWidget);
    });

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('${mode.name}: shows the toast, and Undo restores the list '
          'in its order', (tester) async {
        await pump(tester, mode: mode);
        await _openAddresses(tester);
        if (mode == ShellMode.mobile) {
          await tester.tap(find.text(_labels.common.edit));
          await pumpFrames(tester);
        }

        await tester.tap(removers().at(2));
        await pumpFrames(tester);

        expect(find.text(_labels.diagnostics.addressRemoved), findsOneWidget);
        expect(_fields, findsNWidgets(defaultCheckAddresses.length - 1));
        expect(settings.addresses, [
          for (final (index, address) in defaultCheckAddresses.indexed)
            if (index != 2) address,
        ]);

        await tester.tap(find.text(_labels.common.undo));
        await pumpFrames(tester);

        expect(_fields, findsNWidgets(defaultCheckAddresses.length));
        expect(settings.addresses, defaultCheckAddresses);
      });
    }
  });
}
