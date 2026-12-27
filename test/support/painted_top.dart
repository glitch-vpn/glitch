// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where [row] of a list is painted. On its way to a new place it is laid out
/// there already, and the layer it is drawn into moves.
double paintedTop(WidgetTester tester, Finder row) {
  RenderObject node = tester.renderObject(row);
  while (!node.isRepaintBoundary) {
    node = node.parent!;
  }
  // ignore: invalid_use_of_protected_member
  return (node.debugLayer! as OffsetLayer).offset.dy;
}
