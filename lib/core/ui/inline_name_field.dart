// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_tokens.dart';

/// Renaming happens where the name already is, so the field borrows the label's
/// text style and only adds the box around it.
///
/// Losing focus commits rather than discards: the field is opened deliberately
/// from a menu, and a tap elsewhere reads as "done", not "undo".
class InlineNameField extends StatefulWidget {
  const InlineNameField({
    required this.initialValue,
    required this.style,
    required this.onSubmitted,
    required this.onCancelled,
    this.textAlign = TextAlign.start,
    super.key,
  });

  /// The design leaves 4 above and below the text, which sits under
  /// `spacing-xs` and has no token of its own.
  static const verticalPadding = 4.0;

  final String initialValue;
  final TextStyle style;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCancelled;
  final TextAlign textAlign;

  @override
  State<InlineNameField> createState() => _InlineNameFieldState();
}

class _InlineNameFieldState extends State<InlineNameField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChanged);
  bool _closed = false;

  void _onFocusChanged() {
    if (!_focus.hasFocus) _submit();
  }

  void _submit() {
    if (_closed) return;
    _closed = true;
    widget.onSubmitted(_controller.text);
  }

  void _cancel() {
    if (_closed) return;
    _closed = true;
    widget.onCancelled();
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _cancel();
              return null;
            },
          ),
        },
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          autofocus: true,
          textAlign: widget.textAlign,
          style: widget.style,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colors.bg,
            contentPadding: EdgeInsets.symmetric(
              horizontal: tokens.metrics.spacingXs,
              vertical: InlineNameField.verticalPadding * scale,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
              borderSide: BorderSide(color: colors.border, width: scale),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
              borderSide: BorderSide(color: colors.border, width: scale),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
              borderSide: BorderSide(color: colors.accentBlue, width: scale),
            ),
          ),
        ),
      ),
    );
  }
}
