// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_field.dart';
import 'row_order_hold.dart';

/// Renaming happens where the name already is, so the field takes the place of
/// the label and is F2's rename.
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
  late final TextEditingController _controller =
      TextEditingController.fromValue(
        TextEditingValue(
          text: widget.initialValue,
          selection: TextSelection(
            baseOffset: 0,
            extentOffset: widget.initialValue.length,
          ),
        ),
      );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChanged);
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    RowOrderHold.instance.hold(this);
    // Autofocus yields to the row or menu that already holds the scope's focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _closed) return;
      _focus.requestFocus();
    });
  }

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
    RowOrderHold.instance.release(this);
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final touch = !metrics.isDesktopScope;

    final field = GlitchField(
      type: GlitchFieldType.rename,
      semanticLabel: context.t.home.rename,
      controller: _controller,
      focusNode: _focus,
      messageLine: false,
      actionsOutside: touch,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
      onCancelled: _cancel,
    );
    if (!touch) return field;

    // The phone's cross and check stand outside the field with 48 hit areas
    // (F2, rename · phone), 16 from it: 8 of gap and the 8 their areas reach
    // into. The row is as tall as an area so the areas fit it.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.iconButtonHit),
      child: Row(
        spacing: metrics.spacingXs,
        children: [
          Expanded(child: field),
          RenameTouchActions(onCancelled: _cancel, onSubmitted: _submit),
        ],
      ),
    );
  }
}
