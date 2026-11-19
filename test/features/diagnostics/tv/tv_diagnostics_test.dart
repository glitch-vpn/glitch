// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart' show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/diagnostics_run.dart';
import '../../../support/fake_diagnostics_run.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

// The television's diagnostics (TV37, TV38, TV28) opened from About: the
// D-pad's order on the first step and the ways out of a run. A run is a fake.

final _labels = AppLocale.en.buildSync();

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

void main() {
  setUpAll(loadAppFonts);

  late FakeDiagnosticsRun run;
  late int ranOverProvider;

  Future<void> open(WidgetTester tester) => pumpTvDiagnostics(
    tester,
    fakeRun: (provider) {
      ranOverProvider = provider.provider.id;
      return sampleRun(count: provider.servers.length, checked: 3);
    },
    onStarted: (started) => run = started,
  );

  Future<void> startRun(WidgetTester tester) async {
    await downTo(tester, _labels.diagnostics.run);
    await pressKeys(tester, [_select]);
  }

  testWidgets('the D-pad starts on the provider picked, steps down through '
      'the providers and the check addresses and ends on Run', (tester) async {
    await underAndroid(() async {
      await open(tester);
      final spots = <String?>[focusedSpot()];
      for (var step = 0; step < 8; step++) {
        await pressKeys(tester, [_down]);
        spots.add(focusedSpot());
      }

      expect(spots.first, 'Glitch VPN');
      expect(spots, contains(_labels.diagnostics.checkAddresses));
      expect(spots.last, _labels.diagnostics.run);
      expect(
        spots.indexOf(_labels.diagnostics.checkAddresses),
        lessThan(spots.indexOf(_labels.diagnostics.run)),
        reason: 'Run stands under the check addresses',
      );
    });
  });

  testWidgets('OK on a provider picks it, and the run starts over that one', (
    tester,
  ) async {
    await underAndroid(() async {
      await open(tester);
      await pressKeys(tester, [_down, _select]);
      await startRun(tester);

      final glitch = tvGroups().firstWhere(
        (group) => group.provider.name == 'Glitch VPN',
      );
      expect(ranOverProvider, isNot(glitch.provider.id));
    });
  });

  testWidgets('a screen reader hears the provider picked, in the group', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await underAndroid(() async {
      await open(tester);

      for (final (name, picked) in [
        ('Glitch VPN', true),
        ('My own servers', false),
      ]) {
        final flags =
            tester
                .getSemantics(find.bySemanticsLabel(RegExp('^$name')))
                .getSemanticsData()
                .flagsCollection;
        expect(flags.isInMutuallyExclusiveGroup, isTrue, reason: name);
        expect(
          flags.isChecked,
          picked ? CheckedState.isTrue : CheckedState.isFalse,
          reason: name,
        );
      }
    });
    semantics.dispose();
  });

  testWidgets('Stop holds the D-pad, and OK on it leads to the result', (
    tester,
  ) async {
    await underAndroid(() async {
      await open(tester);
      await startRun(tester);
      expect(focusedSpot(), _labels.diagnostics.stop);

      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(run.stops, 1);
      expect(find.text(_labels.diagnostics.stop), findsNothing);
    });
  });

  testWidgets('the way up from the run stops it and shows the result, and '
      'Back from the result returns to About on its row', (tester) async {
    await underAndroid(() async {
      await open(tester);
      await startRun(tester);

      await pressKeys(tester, [_left]);
      expect(focusedSpot(), 'tv screen back');
      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(run.stops, 1);
      expect(find.text(_labels.diagnostics.title), findsOneWidget);
      expect(find.text(_labels.diagnostics.stop), findsNothing);

      await pressBack(tester);
      await settleTv(tester);

      expect(find.text(_labels.diagnostics.title), findsNothing);
      expect(focusedSpot(), _labels.settings.about.collectDiagnostics);
    });
  });

  testWidgets(
    'the remote\'s Back during the run stops it and shows the result',
    (tester) async {
      await underAndroid(() async {
        await open(tester);
        await startRun(tester);

        await pressBack(tester);
        await settleTv(tester);

        expect(run.stops, 1);
        expect(find.text(_labels.diagnostics.title), findsOneWidget);
      });
    },
  );

  group('the check addresses under the remote', () {
    final firstAddress = defaultCheckAddresses.first;

    Future<void> openAddresses(WidgetTester tester) async {
      await open(tester);
      await downTo(tester, _labels.diagnostics.checkAddresses);
      await pressKeys(tester, [_select]);
    }

    testWidgets('the D-pad passes a field with no keyboard', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down]);

        expect(focusedSpot(), firstAddress);
        expect(tester.testTextInput.hasAnyClients, isFalse);

        await pressKeys(tester, [_down, _down]);
        expect(focusedSpot(), defaultCheckAddresses[1]);
        expect(tester.testTextInput.hasAnyClients, isFalse);
      });
    });

    testWidgets('OK on a field types in it, and Back ends typing and stays on '
        'the row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);

        expect(tester.testTextInput.hasAnyClients, isTrue);

        await pressBack(tester);
        await settleTv(tester);

        expect(tester.testTextInput.hasAnyClients, isFalse);
        expect(find.text(_labels.diagnostics.title), findsOneWidget);
        expect(focusedSpot(), firstAddress);
      });
    });

    testWidgets('Done ends typing and stays on the row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settleTv(tester);

        expect(tester.testTextInput.hasAnyClients, isFalse);
        expect(focusedSpot(), firstAddress);
      });
    });

    testWidgets('«Add address» takes the D-pad and OK adds a row to type in', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        final rows = find.byType(GlitchField).evaluate().length;

        await pressKeys(tester, [_select]);

        expect(find.byType(GlitchField), findsNWidgets(rows + 1));
        expect(tester.testTextInput.hasAnyClients, isTrue);
      });
    });

    testWidgets('Done on a row added and left empty drops it and lands on '
        '«Add address»', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        await pressKeys(tester, [_select]);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settleTv(tester);

        expect(focusedSpot(), _labels.diagnostics.addAddress);
        expect(find.byType(GlitchField), findsNWidgets(6));
      });
    });

    testWidgets('Done on a saved address emptied drops it and lands on the '
        'next row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        tester.testTextInput.enterText('');
        await pumpFrames(tester, frames: 2);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await settleTv(tester);

        expect(focusedSpot(), defaultCheckAddresses[1]);
      });
    });

    testWidgets('Back on an address changed to a duplicate drops it, lands on '
        'the next row, and a second Back leaves', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        tester.testTextInput.enterText(defaultCheckAddresses[1]);
        await pumpFrames(tester, frames: 2);

        await pressBack(tester);
        await settleTv(tester);

        expect(focusedSpot(), defaultCheckAddresses[1]);
        expect(find.text(_labels.diagnostics.title), findsOneWidget);

        await pressBack(tester);
        await settleTv(tester);
        expect(find.text(_labels.diagnostics.title), findsNothing);
      });
    });

    testWidgets('the arrows and OK belong to the keyboard while typing', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        tester.testTextInput.enterText('abc');
        await pumpFrames(tester, frames: 2);

        for (final key in [_up, _down, _left, _right, _select]) {
          expect(await simulateKeyDownEvent(key), isFalse);
          await simulateKeyUpEvent(key);
        }
        expect(tester.testTextInput.hasAnyClients, isTrue);
      });
    });

    testWidgets('a check address is one line with the keyboard\'s Done', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);

        final field = tester.widget<TextField>(find.byType(TextField).first);
        expect(field.keyboardType, TextInputType.url);
        expect(field.textInputAction, TextInputAction.done);
      });
    });

    testWidgets('a row added empty is not announced as «Add address»', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        await pressKeys(tester, [_select]);

        expect(
          find.bySemanticsLabel(_labels.diagnostics.addAddress),
          findsOneWidget,
        );
      });
      semantics.dispose();
    });
  });
}
