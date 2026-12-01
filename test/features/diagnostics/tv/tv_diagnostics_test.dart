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

      final glitch = homeGroups().firstWhere(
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

  testWidgets('the way up from the run stops it and shows the result', (
    tester,
  ) async {
    await underAndroid(() async {
      await open(tester);
      await startRun(tester);

      await pressKeys(tester, [_left]);
      expect(focusedSpot(), tvScreenBackLabel);
      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(run.stops, 1);
      expect(find.text(_labels.diagnostics.title), findsOneWidget);
      expect(find.text(_labels.diagnostics.stop), findsNothing);
    });
  });

  group('leaving a result that was not sent asks first', () {
    final discard = _labels.diagnostics.discard;

    Future<void> openResult(WidgetTester tester) async {
      await open(tester);
      await startRun(tester);
      await pressBack(tester);
      await settleTv(tester);
    }

    testWidgets('Back asks, Discard returns to About on its row', (
      tester,
    ) async {
      await underAndroid(() async {
        await openResult(tester);

        await pressBack(tester);
        await settleTv(tester);

        expect(find.text(discard.title), findsOneWidget);
        expect(find.text(_labels.diagnostics.title), findsOneWidget);

        await tester.tap(find.text(discard.verb));
        await settleTv(tester);

        expect(find.text(discard.title), findsNothing);
        expect(find.text(_labels.diagnostics.title), findsNothing);
        expect(focusedSpot(), _labels.settings.about.collectDiagnostics);
      });
    });

    testWidgets('Cancel keeps the result', (tester) async {
      await underAndroid(() async {
        await openResult(tester);

        await pressBack(tester);
        await settleTv(tester);
        await tester.tap(find.text(_labels.common.cancel));
        await settleTv(tester);

        expect(find.text(discard.title), findsNothing);
        expect(find.text(_labels.deviceLink.send), findsOneWidget);
      });
    });

    testWidgets("the band's Settings asks as well", (tester) async {
      await underAndroid(() async {
        await openResult(tester);

        await pressKeys(tester, [_left]);
        await pressKeys(tester, [_select]);
        await settleTv(tester);

        expect(find.text(discard.title), findsOneWidget);
      });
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
    final save = _labels.common.save;
    final cancel = _labels.common.cancel;
    const changed = 'https://changed.example/ping';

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

    testWidgets('OK on a field opens the overlay on the keyboard with the '
        'stored address', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);

        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(
          find.descendant(
            of: find.byType(TextField).last,
            matching: find.text(firstAddress),
          ),
          findsOneWidget,
        );
        expect(find.text(cancel), findsNothing);
      });
    });

    testWidgets('Back hides the keyboard and leaves Cancel and Save on Save, '
        'and a second Back keeps the address and lands on the row', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, changed);

        await pressBack(tester);
        await settleTv(tester);

        expect(find.text(cancel), findsOneWidget);
        expect(focusedSpot(), save);

        await pressBack(tester);
        await settleTv(tester);

        expect(find.text(cancel), findsNothing);
        expect(find.text(_labels.diagnostics.title), findsOneWidget);
        expect(focusedSpot(), firstAddress);
        expect(find.text(changed), findsNothing);
      });
    });

    testWidgets('with the keyboard hidden the arrows walk between the field '
        'and the buttons, and OK on the field brings the keyboard back', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await pressBack(tester);
        await settleTv(tester);
        expect(focusedSpot(), save);

        await pressKeys(tester, [_up]);
        expect(focusedSpot(), isNot(save));
        expect(focusedSpot(), isNot(cancel));
        expect(find.text(save), findsOneWidget, reason: 'no keyboard forced');

        await pressKeys(tester, [_down]);
        expect(focusedSpot(), save);

        await pressKeys(tester, [_up, _select]);
        await settleTv(tester);
        expect(find.text(save), findsNothing);
      });
    });

    testWidgets('Done on a row just added lands on that row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        await pressKeys(tester, [_select]);
        await typeOnKeyboard(tester, changed);

        await pressKeyboardDone(tester);

        expect(focusedSpot(), changed);
      });
    });

    testWidgets('Cancel closes without writing and lands on the row', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, changed);
        await pressBack(tester);
        await settleTv(tester);

        await pressKeys(tester, [_left, _select]);
        await settleTv(tester);

        expect(find.text(save), findsNothing);
        expect(focusedSpot(), firstAddress);
        expect(find.text(changed), findsNothing);
      });
    });

    testWidgets('Done writes the address and lands on its row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, changed);

        await pressKeyboardDone(tester);

        expect(tester.testTextInput.hasAnyClients, isFalse);
        expect(focusedSpot(), changed);
      });
    });

    testWidgets('Save writes like Done', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, changed);
        await pressBack(tester);
        await settleTv(tester);

        await pressKeys(tester, [_select]);
        await settleTv(tester);

        expect(focusedSpot(), changed);
      });
    });

    testWidgets('«Add address» opens the overlay empty', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);

        await pressKeys(tester, [_select]);

        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(
          find.descendant(
            of: find.byType(TextField).last,
            matching: find.text(firstAddress),
          ),
          findsNothing,
        );
      });
    });

    testWidgets('Done on a row added and left empty drops it and lands on '
        '«Add address»', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        final rows = find.byType(GlitchField).evaluate().length;
        await pressKeys(tester, [_select]);

        await pressKeyboardDone(tester);

        expect(focusedSpot(), _labels.diagnostics.addAddress);
        expect(find.byType(GlitchField), findsNWidgets(rows));
      });
    });

    testWidgets('Cancel on a row just added drops it', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await downTo(tester, _labels.diagnostics.addAddress);
        final rows = find.byType(GlitchField).evaluate().length;
        await pressKeys(tester, [_select]);
        await typeOnKeyboard(tester, changed);
        await pressBack(tester);
        await settleTv(tester);

        await pressBack(tester);
        await settleTv(tester);

        expect(focusedSpot(), _labels.diagnostics.addAddress);
        expect(find.byType(GlitchField), findsNWidgets(rows));
      });
    });

    testWidgets('Done on a saved address emptied drops it and lands on the '
        'next row', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, '');

        await pressKeyboardDone(tester);

        expect(focusedSpot(), defaultCheckAddresses[1]);
        expect(find.text(firstAddress), findsNothing);
      });
    });

    testWidgets('Done on a duplicate drops the row and lands on the next', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, defaultCheckAddresses[1]);

        await pressKeyboardDone(tester);

        expect(focusedSpot(), defaultCheckAddresses[1]);
        expect(find.text(firstAddress), findsNothing);
      });
    });

    testWidgets('an address that does not read stays open with its message, '
        'and Save brings the keyboard back', (tester) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, 'htps://example.com/ping');

        await pressKeyboardDone(tester);

        expect(find.text(_labels.url.schemeUnsupported), findsOneWidget);
        expect(tester.testTextInput.hasAnyClients, isTrue);

        await pressBack(tester);
        await settleTv(tester);
        expect(tester.testTextInput.hasAnyClients, isFalse);
        expect(find.text(cancel), findsOneWidget);

        await pressKeys(tester, [_select]);
        await settleTv(tester);

        expect(find.text(_labels.url.schemeUnsupported), findsOneWidget);
        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(find.text(cancel), findsNothing);
      });
    });

    testWidgets('the arrows and OK belong to the keyboard while typing', (
      tester,
    ) async {
      await underAndroid(() async {
        await openAddresses(tester);
        await pressKeys(tester, [_down, _select]);
        await typeOnKeyboard(tester, 'abc');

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

        final field = tester.widget<TextField>(find.byType(TextField).last);
        expect(field.keyboardType, TextInputType.url);
        expect(field.textInputAction, TextInputAction.done);
      });
    });
  });
}
