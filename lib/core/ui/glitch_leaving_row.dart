// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_motion.dart';

/// Keeps [row] in place while it leaves: its height closes over F3's 200 ms,
/// or at once when [still]. [builder] is handed null once it has gone,
/// so the rows after it stand as if it had never been there. A row comes back
/// at once.
class GlitchLeavingRow extends StatefulWidget {
  const GlitchLeavingRow({
    required this.shown,
    required this.row,
    required this.builder,
    this.still = false,
    this.onFocusLost,
    super.key,
  });

  final bool shown;
  final Widget row;
  final Widget Function(BuildContext context, Widget? row) builder;

  /// Reduce motion is on: the row goes at once.
  final bool still;

  /// Called when the row leaves with the keyboard's focus in it.
  final VoidCallback? onFocusLost;

  @override
  State<GlitchLeavingRow> createState() => _GlitchLeavingRowState();
}

class _GlitchLeavingRowState extends State<GlitchLeavingRow>
    with SingleTickerProviderStateMixin {
  final _focus = FocusNode(
    debugLabel: 'leaving row',
    canRequestFocus: false,
    skipTraversal: true,
  );
  late final _height = AnimationController(
    vsync: this,
    duration: GlitchMotion.stateDuration,
    value: widget.shown ? 1 : 0,
  )..addStatusListener((status) {
    if (status.isDismissed) setState(() {});
  });
  late final _eased = CurvedAnimation(
    parent: _height,
    curve: GlitchMotion.stateCurve,
  );

  @override
  void didUpdateWidget(GlitchLeavingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown == oldWidget.shown) return;
    if (widget.shown) {
      _height.value = 1;
      return;
    }
    if (_focus.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFocusLost?.call();
      });
    }
    if (widget.still || MediaQuery.disableAnimationsOf(context)) {
      _height.value = 0;
    } else {
      _height.reverse();
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _height.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    !widget.shown && _height.isDismissed
        ? null
        : SizeTransition(
          sizeFactor: _eased,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: double.infinity,
            child: IgnorePointer(
              ignoring: !widget.shown,
              child: ExcludeSemantics(
                excluding: !widget.shown,
                child: ExcludeFocus(
                  excluding: !widget.shown,
                  child: Focus(
                    focusNode: _focus,
                    includeSemantics: false,
                    child: widget.row,
                  ),
                ),
              ),
            ),
          ),
        ),
  );
}
