// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// [child] in the middle of the height, scrolling where it is taller.
class CentredScroll extends StatelessWidget {
  const CentredScroll({
    required this.child,
    this.restsAtEnd = false,
    super.key,
  });

  final Widget child;

  /// Where the child is taller than the room, its end is in view at first.
  final bool restsAtEnd;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, constraints) => SingleChildScrollView(
          reverse: restsAtEnd,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        ),
  );
}
