// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// A run of controls Tab finishes before it leaves: a card, a section, a table,
/// a list, one row with its menu. Inside the group the controls follow the
/// reading order; the group as a whole takes its place among its siblings by
/// where its first control sits, or by [order] under a parent whose policy is
/// `OrderedTraversalPolicy`.
///
/// Without a group, Flutter orders every control of a screen by position alone,
/// so Tab leaves a card for the one beside it and returns to the first.
class GlitchFocusGroup extends StatelessWidget {
  const GlitchFocusGroup({required this.child, this.order, super.key});

  final Widget child;

  /// The group's place under an ordered parent, null where the parent reads by
  /// position.
  final FocusOrder? order;

  @override
  Widget build(BuildContext context) {
    final group = FocusTraversalGroup(child: child);
    final place = order;

    return place == null
        ? group
        : FocusTraversalOrder(order: place, child: group);
  }
}

/// The regions of a shell, the order Tab visits them in: the top bar, the rail,
/// the page, then what sits under the page.
abstract final class GlitchShellFocusOrder {
  static const topBar = NumericFocusOrder(0);
  static const rail = NumericFocusOrder(1);
  static const page = NumericFocusOrder(2);
  static const statusBar = NumericFocusOrder(3);

  /// The phone's bottom bar comes after the page it navigates.
  static const bottomBar = NumericFocusOrder(3);
}
