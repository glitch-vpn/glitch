// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';

/// The label of every node of the semantics tree as it stands: what a screen
/// reader is given. Needs `tester.ensureSemantics()` held by the test.
List<String> semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

/// Whether a screen reader is given [text], alone or inside a longer label.
bool semanticsRead(WidgetTester tester, String text) =>
    semanticsLabels(tester).any((label) => label.contains(text));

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
