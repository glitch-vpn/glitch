// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/link_form.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

// A golden cannot see the keyboard type the platform is asked for.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('Address and Code name the editable controls once', (
    tester,
  ) async {
    final controller = LinkFormController(
      open:
          ({required address, required port, required code}) =>
              throw UnimplementedError(),
    );
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      LinkForm(controller: controller, onConnect: () {}),
    );

    final labels = AppLocale.en.translations.deviceLink;
    for (final name in [labels.address, labels.code]) {
      final field = tester.getSemantics(find.bySemanticsLabel(name));
      expect(field.flagsCollection.isTextField, isTrue);
      expect(field.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(
        semanticsLabels(tester).where((label) => label == name),
        hasLength(1),
      );
    }
  });

  testWidgets(
    'the Address field asks for a keyboard with digits, dot and colon, and '
    'takes what was typed as it is',
    (tester) async {
      final controller = LinkFormController(
        open:
            ({required address, required port, required code}) =>
                throw UnimplementedError(),
      );
      addTearDown(controller.dispose);
      await pumpScreen(
        tester,
        LinkForm(controller: controller, onConnect: () {}),
      );

      final address = find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.controller == controller.address,
      );
      expect(
        tester.widget<TextField>(address).keyboardType,
        TextInputType.datetime,
      );

      await tester.enterText(address, '192.168.1.22:38919');
      expect(controller.address.text, '192.168.1.22:38919');
    },
  );

  test('a code filled from an invitation reads with its dash, as the TV '
      'shows it', () {
    final controller = LinkFormController(
      open:
          ({required address, required port, required code}) =>
              throw UnimplementedError(),
    );
    addTearDown(controller.dispose);

    controller.fill((
      address: InternetAddress('192.168.1.22'),
      port: 38919,
      code: 'AGBYW6',
      direction: LinkDirection.fromListener,
    ));

    expect(controller.address.text, '192.168.1.22:38919');
    expect(controller.code.text, 'AGB-YW6');
    expect(controller.canConnect, isTrue);
  });
}
