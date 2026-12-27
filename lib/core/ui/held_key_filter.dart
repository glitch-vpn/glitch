// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The keys Flutter's default shortcuts activate a control with.
const activationKeys = [
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
];

/// Makes a held key one press for the controls under it. The system repeats a
/// held key and Flutter's shortcuts activate on each repeat, so a control whose
/// press changes what the next one does would undo its own press.
class HeldKeyFilter extends StatelessWidget {
  const HeldKeyFilter({
    required this.child,
    this.keys = activationKeys,
    super.key,
  });

  final List<LogicalKeyboardKey> keys;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent:
        (_, event) =>
            event is KeyRepeatEvent && keys.contains(event.logicalKey)
                ? KeyEventResult.handled
                : KeyEventResult.ignored,
    child: child,
  );
}

/// Keeps a key that is down when [inputHeld] ends from acting on what [child]
/// shows: its press was meant for what stood there before. Its repeats are
/// swallowed until it is let go or pressed again.
class InputHoldKeyFilter extends StatefulWidget {
  const InputHoldKeyFilter({
    required this.inputHeld,
    required this.child,
    super.key,
  });

  final bool inputHeld;
  final Widget child;

  @override
  State<InputHoldKeyFilter> createState() => _InputHoldKeyFilterState();
}

class _InputHoldKeyFilterState extends State<InputHoldKeyFilter> {
  Set<LogicalKeyboardKey> _stillDown = {};

  @override
  void didUpdateWidget(InputHoldKeyFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.inputHeld || widget.inputHeld) return;
    _stillDown =
        activationKeys
            .where(HardwareKeyboard.instance.isLogicalKeyPressed)
            .toSet();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyRepeatEvent) {
      return _stillDown.contains(event.logicalKey)
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    _stillDown.remove(event.logicalKey);
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _onKeyEvent,
    child: widget.child,
  );
}
