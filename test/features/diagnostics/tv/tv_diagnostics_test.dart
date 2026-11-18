// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show CheckedState;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/diagnostics_run.dart';
import '../../../support/fake_diagnostics_run.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

// The television's diagnostics (TV37, TV38, TV28) opened from About: the
// D-pad's order on the first step and the ways out of a run. A run is a fake.

final _labels = AppLocale.en.buildSync();

const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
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
}
