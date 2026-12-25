// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/features/settings/presentation/hwid_rows.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/copy_button.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _translations = AppLocale.en.buildSync();
final _labels = _translations.settings.hwid;

const _nextHwid = 'c40e8b7d19f2463ab58d6e0a7c93f1b4';
const _dashedHwid = '7f3a9c1e-5b2d-4860-9ae4-c7f1038bd652';

/// Answers the rows as the store does, by putting each write into the
/// preferences they watch. With [refusing] it takes no write.
class _HwidStore extends SettingsRepository {
  _HwidStore(super.db, this._updates, {required this.refusing});

  final StreamController<AppPreferences> _updates;
  final bool refusing;
  late AppPreferences stored;

  void put({required bool shared, required String? hwid}) =>
      _updates.add(stored = preferences(shareHwid: shared, hwid: hwid));

  @override
  Future<Result<void, RepositoryFailure>> setShareHwid(bool share) async {
    if (refusing) return const Err(StoreUnavailable(StoreUnwritable()));
    put(shared: share, hwid: stored.hwid);
    return const Ok(null);
  }

  @override
  Future<String> hwid() async {
    if (refusing) throw const StoreUnwritable();
    if (stored.hwid == null) put(shared: stored.shareHwid, hwid: _nextHwid);
    return stored.hwid!;
  }

  @override
  Future<Result<String, RepositoryFailure>> regenerateHwid() async {
    if (refusing) return const Err(StoreUnavailable(StoreUnwritable()));
    put(shared: stored.shareHwid, hwid: _nextHwid);
    return const Ok(_nextHwid);
  }
}

/// The row on a page that is built anew when the screen turns, as a tablet's is.
class _Row extends ConsumerWidget {
  const _Row();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();
    return Align(
      key: ValueKey(MediaQuery.orientationOf(context)),
      alignment: Alignment.topCenter,
      child: GlitchSettingsGroup(
        children: [
          HwidRow(shared: preferences.shareHwid, hwid: preferences.hwid),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<_HwidStore> pumpRow(
    WidgetTester tester, {
    bool shared = true,
    String? hwid = sampleHwid,
    bool refusing = false,
    double width = 390,
  }) async {
    final db = AppDatabase.inMemory();
    final updates = StreamController<AppPreferences>();
    addTearDown(() async {
      await updates.close();
      await db.close();
    });
    final store = _HwidStore(db, updates, refusing: refusing)
      ..put(shared: shared, hwid: hwid);
    await pumpScreen(
      tester,
      const Material(child: _Row()),
      size: Size(width, 480),
      variant: ThemeVariant.dark,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(store),
        preferencesProvider.overrideWith((ref) => updates.stream),
      ],
      // The preferences stream rebuilds on a ticker; frames are pumped by hand.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    return store;
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(findIconButton(label));
    await pumpFrames(tester);
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(GlitchButton, label));
    await pumpFrames(tester);
  }

  bool switchedOn(WidgetTester tester) =>
      tester.widget<GlitchRowToggle>(find.byType(GlitchRowToggle)).value;

  Color? numberColor(WidgetTester tester) =>
      tester.widget<Text>(find.text(sampleHwid)).style?.color;

  testWidgets('copies the number and asks nothing', (tester) async {
    final copied = <String?>[];
    captureClipboard(copied.add);
    await pumpRow(tester);

    await tapButton(tester, _translations.accessibility.copy);

    expect(copied, [sampleHwid]);
    expect(find.text(_labels.change.confirm.title), findsNothing);
    // The button's check stands for a second.
    await tester.pump(GlitchButton.copiedDuration);
  });

  testWidgets('changes the number once the dialog agrees, and the button '
      'confirms it for a second', (tester) async {
    bool confirmed() =>
        tester
            .widget<GlitchButton>(findIconButton(_labels.change.title))
            .confirmed;
    await pumpRow(tester);

    await tapButton(tester, _labels.change.title);
    expect(find.text(_labels.change.confirm.body), findsOneWidget);
    expect(find.text(sampleHwid), findsOneWidget);
    await answer(tester, _labels.change.confirm.action);

    expect(find.text(_nextHwid), findsOneWidget);
    expect(find.text(sampleHwid), findsNothing);
    expect(confirmed(), isTrue);

    await tester.pump(GlitchButton.copiedDuration);
    expect(confirmed(), isFalse);
  });

  testWidgets('Cancel keeps the number', (tester) async {
    await pumpRow(tester);

    await tapButton(tester, _labels.change.title);
    await answer(tester, _translations.common.cancel);

    expect(find.text(sampleHwid), findsOneWidget);
  });

  testWidgets('switches off once the dialog agrees; the number stays, muted', (
    tester,
  ) async {
    await pumpRow(tester);
    final shownColor = numberColor(tester);

    await tester.tap(find.text(_labels.title));
    await pumpFrames(tester);
    expect(find.text(_labels.turnOff.body), findsOneWidget);
    expect(switchedOn(tester), isTrue);
    await answer(tester, _translations.settings.killSwitch.keep.turnOff);

    expect(switchedOn(tester), isFalse);
    expect(numberColor(tester), isNot(shownColor));
  });

  Future<void> turnScreen(WidgetTester tester) async {
    final row = tester.state(find.byType(HwidRow));
    tester.view.physicalSize = tester.view.physicalSize.flipped;
    await pumpFrames(tester);
    expect(row.mounted, isFalse);
  }

  testWidgets('changes the number when the screen turned under the dialog', (
    tester,
  ) async {
    final store = await pumpRow(tester);

    await tapButton(tester, _labels.change.title);
    await turnScreen(tester);
    await answer(tester, _labels.change.confirm.action);

    expect(store.stored.hwid, _nextHwid);
    expect(find.text(_nextHwid), findsOneWidget);
  });

  testWidgets('switches off when the screen turned under the dialog', (
    tester,
  ) async {
    final store = await pumpRow(tester);

    await tester.tap(find.text(_labels.title));
    await pumpFrames(tester);
    await turnScreen(tester);
    await answer(tester, _translations.settings.killSwitch.keep.turnOff);

    expect(store.stored.shareHwid, isFalse);
    expect(switchedOn(tester), isFalse);
  });

  testWidgets('a refusal is told when the screen turned under the dialog', (
    tester,
  ) async {
    await pumpRow(tester, refusing: true);

    await tapButton(tester, _labels.change.title);
    await turnScreen(tester);
    await answer(tester, _labels.change.confirm.action);

    expect(find.text(_translations.storeFailure.notSaved), findsOneWidget);
    // The toast's own time.
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Cancel keeps it shared', (tester) async {
    await pumpRow(tester);

    await tester.tap(find.text(_labels.title));
    await pumpFrames(tester);
    await answer(tester, _translations.common.cancel);

    expect(switchedOn(tester), isTrue);
  });

  testWidgets('switches on with no question', (tester) async {
    await pumpRow(tester, shared: false);

    await tester.tap(find.text(_labels.title));
    await pumpFrames(tester);

    expect(find.text(_labels.turnOff.title), findsNothing);
    expect(switchedOn(tester), isTrue);
  });

  testWidgets('a press on the number toggles nothing', (tester) async {
    await pumpRow(tester);

    await tester.tap(find.text(sampleHwid));
    await pumpFrames(tester);

    expect(find.text(_labels.turnOff.title), findsNothing);
    expect(switchedOn(tester), isTrue);
  });

  testWidgets('a refused change is told, and the number on screen stays', (
    tester,
  ) async {
    await pumpRow(tester, refusing: true);

    await tapButton(tester, _labels.change.title);
    await answer(tester, _labels.change.confirm.action);

    expect(find.text(_translations.storeFailure.notSaved), findsOneWidget);
    expect(find.text(sampleHwid), findsOneWidget);
    expect(
      tester
          .widget<GlitchButton>(findIconButton(_labels.change.title))
          .confirmed,
      isFalse,
    );
    // The toast's own time.
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a refused switch is told, and stays on', (tester) async {
    await pumpRow(tester, refusing: true);

    await tester.tap(find.text(_labels.title));
    await pumpFrames(tester);
    await answer(tester, _translations.settings.killSwitch.keep.turnOff);

    expect(find.text(_translations.storeFailure.notSaved), findsOneWidget);
    expect(switchedOn(tester), isTrue);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('makes the number when no request has needed one yet', (
    tester,
  ) async {
    final store = await pumpRow(tester, hwid: null);

    expect(store.stored.hwid, _nextHwid);
    expect(find.text(_nextHwid), findsOneWidget);
  });

  testWidgets('a screen reader meets the switch, the number and both buttons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpRow(tester);

    for (final label in [
      _labels.title,
      sampleHwid,
      _labels.change.title,
      _translations.accessibility.copy,
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    semantics.dispose();
  });

  for (final (name, width, hwid, level) in [
    ('a desktop column', 656.0, _dashedHwid, true),
    ('a phone of 412', 380.0, sampleHwid, true),
    ('a phone of 390', 358.0, sampleHwid, false),
    ('a phone of 412, 36 characters', 380.0, _dashedHwid, false),
    ('a phone of 320, 36 characters', 288.0, _dashedHwid, false),
  ]) {
    testWidgets(
      'the number starts ${level ? 'level with the text' : 'at the '
              'icon\'s edge'} in $name',
      (tester) async {
        await pumpRow(tester, width: width, hwid: hwid);

        final start = tester.getTopLeft(find.text(hwid)).dx;
        final text = tester.getTopLeft(find.text(_labels.title)).dx;
        expect(start, level ? closeTo(text, 0.5) : lessThan(text));
      },
    );
  }
}
