// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_add_harness.dart';
import '../../../support/tv_harness.dart';

// The television's add flow (TV18, TV20, TV21): the D-pad's order, the Back
// chain with «Stop adding?», and what Add stores. The system keyboard over
// TV20 is not drawn by a widget test, so a typed link is entered into the
// field directly and Done is the field's own action.

final _t = AppLocale.en.translations;

Finder _text(String text) => find.text(text);

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

Future<void> _typeLink(WidgetTester tester, String link) async {
  await enterLink(tester, link);
  await pressKeyboardDone(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('TV18 holds the D-pad on the first way, and down walks on', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);

      expect(_text(_t.addConfig.title), findsOneWidget);
      expect(_focused(), _t.settings.routing.newGroup.fromFile);

      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(_focused(), _t.addConfig.tvTypeLink);
    });
  });

  testWidgets('Back from TV18 returns to the page that opened it', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await pressBack(tester);

      expect(find.byKey(tvAddOpener), findsOneWidget);
      expect(_text(_t.addConfig.title), findsNothing);
    });
  });

  testWidgets('a typed link opens step 2.2 with Add holding the ring', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      expect(find.byType(GlitchField), findsOneWidget);

      await _typeLink(tester, tvAddedLink);

      expect(_focused(), _t.addConfig.submit);
      expect(_text(_t.accessibility.paste), findsNothing);
    });
  });

  testWidgets('Back from step 2.2 asks «Stop adding?», and Stop leaves', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedLink);

      await pressBack(tester);
      expect(_text(_t.addConfig.exit.title), findsOneWidget);

      await tester.tap(_text(_t.common.cancel));
      await pumpFrames(tester);
      expect(_text(_t.addConfig.exit.title), findsNothing);
      expect(_text(_t.addConfig.submit), findsOneWidget);

      await pressBack(tester);
      await tester.tap(_text(_t.addConfig.exit.verb));
      await pumpFrames(tester);
      expect(find.byKey(tvAddOpener), findsOneWidget);
    });
  });

  testWidgets('Add stores a config and returns to Home', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);
      expect(RecordingAddController.stored, isEmpty);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await letLinkRead(tester);

      expect(RecordingAddController.stored, [tvAddedServer]);
      expect(find.byKey(tvAddOpener), findsOneWidget);
    });
  });

  testWidgets('Back from a config that reads asks nothing', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);

      await pressBack(tester);

      expect(find.byKey(tvAddOpener), findsOneWidget);
      expect(RecordingAddController.stored, isEmpty);
    });
  });

  testWidgets('Import from file leads to step 2.2 with the file read', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester, pickedFile: tvAddedServer);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await letLinkRead(tester);

      expect(_text(_t.addConfig.submit), findsOneWidget);
      expect(_focused(), _t.addConfig.submit);
    });
  });

  testWidgets('a picker that returns nothing stays on TV18', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await letLinkRead(tester);

      expect(_text(_t.settings.routing.newGroup.fromFile), findsOneWidget);
      expect(_text(_t.addConfig.submit), findsNothing);
    });
  });
}
