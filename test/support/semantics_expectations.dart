// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';

/// [label] names one button and it is, or is not, the selected one. Needs
/// `tester.ensureSemantics()` held by the test.
void expectSelectableButton(
  WidgetTester tester,
  String label, {
  required bool selected,
}) {
  final flags =
      tester
          .getSemantics(find.bySemanticsLabel(label))
          .getSemanticsData()
          .flagsCollection;
  expect(flags.isButton, isTrue, reason: label);
  expect(
    flags.isSelected,
    selected ? Tristate.isTrue : Tristate.isFalse,
    reason: label,
  );
}
