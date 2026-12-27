// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import 'control_semantics.dart';

/// Names a control whose visible child is an icon or a bare hit area as a
/// button, and says whether it is the selected one ([ControlSemantics]).
class SelectableButtonSemantics extends StatelessWidget {
  const SelectableButtonSemantics({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.expanded,
    super.key,
  });

  final String label;
  final bool selected;

  /// Set when the button opens and closes what stands under it.
  final bool? expanded;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ControlSemantics(
    button: true,
    selected: selected,
    expanded: expanded,
    label: label,
    onTap: onTap,
    child: child,
  );
}
