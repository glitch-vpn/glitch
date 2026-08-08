// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Chosen by window width, never by platform: a narrow window on Windows must
/// render the same shell as a phone.
enum LayoutMode {
  compact,
  medium,
  expanded;

  static const compactMaxWidth = 600.0;
  static const mediumMaxWidth = 900.0;

  static LayoutMode forWidth(double width) {
    if (width < compactMaxWidth) return LayoutMode.compact;
    if (width < mediumMaxWidth) return LayoutMode.medium;
    return LayoutMode.expanded;
  }

  bool get hasRail => this != LayoutMode.compact;
  bool get hasTwoColumns => this == LayoutMode.expanded;
}

extension LayoutModeContext on BuildContext {
  LayoutMode get layoutMode =>
      LayoutMode.forWidth(MediaQuery.sizeOf(this).width);
}
