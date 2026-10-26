// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

/// Absorbs touches on its child while the on-screen keyboard is moving and for
/// a moment after, so a tap that hides the keyboard cannot land on a control a
/// bottom-anchored container carried under the finger as it fell.
class KeyboardSettleGuard extends StatefulWidget {
  const KeyboardSettleGuard({required this.child, super.key});

  /// How long the keyboard's inset must hold still before touches pass again.
  static const settleDuration = Duration(milliseconds: 300);

  final Widget child;

  @override
  State<KeyboardSettleGuard> createState() => _KeyboardSettleGuardState();
}

class _KeyboardSettleGuardState extends State<KeyboardSettleGuard> {
  Timer? _settling;
  double? _inset;
  bool _moving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final previous = _inset;
    _inset = inset;
    if (previous == null || previous == inset) return;

    _moving = true;
    _settling?.cancel();
    _settling = Timer(KeyboardSettleGuard.settleDuration, () {
      if (mounted) setState(() => _moving = false);
    });
  }

  @override
  void dispose() {
    _settling?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AbsorbPointer(absorbing: _moving, child: widget.child);
}
