// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_field.dart';

/// Renaming happens where the name already is, so the field takes the place of
/// the label and is F2's rename: the check saves, the cross and Esc cancel.
///
/// Losing focus commits rather than discards: the field is opened deliberately
/// from a menu, and a tap elsewhere reads as "done", not "undo".
class InlineNameField extends StatefulWidget {
  const InlineNameField({
    required this.initialValue,
    required this.onSubmitted,
    required this.onCancelled,
    super.key,
  });

  final String initialValue;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCancelled;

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
    return GlitchField(
      type: GlitchFieldType.rename,
      controller: _controller,
      focusNode: _focus,
      autofocus: true,
      messageLine: false,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      onCancelled: _cancel,
    );
  }
}
