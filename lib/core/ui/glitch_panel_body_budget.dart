// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// The height a sheet or drawer leaves its body: what the container's maximum
/// holds beyond its header and footer, and with the keyboard up less of it. A
/// body that scrolls inside the container reads it to know when its content
/// has outgrown the container (K7's config editor stops growing there).
///
/// Null where the container is not bounded.
class GlitchPanelBodyBudget extends InheritedWidget {
  const GlitchPanelBodyBudget({
    required this.maxHeight,
    required super.child,
    super.key,
  });

  /// Wraps [child] in the budget its [constraints] allow.
  static Widget fromConstraints({
    required BoxConstraints constraints,
    required Widget child,
  }) => GlitchPanelBodyBudget(
    maxHeight: constraints.hasBoundedHeight ? constraints.maxHeight : null,
    child: child,
  );

  final double? maxHeight;

  static double? maybeOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<GlitchPanelBodyBudget>()
          ?.maxHeight;

  @override
  bool updateShouldNotify(GlitchPanelBodyBudget oldWidget) =>
      maxHeight != oldWidget.maxHeight;
}
