// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

/// Names a control whose visible child is an icon or a bare hit area as a
/// button, and says whether it is the selected one. What the child itself
/// reports is dropped, so the name is the only one read; [onTap] is the action
/// a screen reader runs.
class SelectableButtonSemantics extends StatelessWidget {
  const SelectableButtonSemantics({
    required this.label,
    required this.selected,
    required this.child,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: child,
  );
}
