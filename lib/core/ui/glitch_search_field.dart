// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_field.dart';

/// Clears one [GlitchSearchField] without replacing it, so the field keeps
/// its focus, and puts the caret in it. One controller drives one field.
class GlitchSearchController {
  _GlitchSearchFieldState? _field;

  void clear({bool refocus = true}) => _field?._clear(refocus: refocus);

  void focus() => _field?._focusNode.requestFocus();
}

/// F2's search over a list. The field owns the text unless the caller gives it
/// as [text], and the caller hears each change. [controller] empties that text
/// without replacing the field.
class GlitchSearchField extends StatefulWidget {
  const GlitchSearchField({
    required this.placeholder,
    required this.onChanged,
    this.controller,
    this.text,
    this.compact = false,
    this.enabled = true,
    super.key,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;
  final GlitchSearchController? controller;

  /// The text of a search that outlives its field, so that what the field shows
  /// is what the caller filters by.
  final TextEditingController? text;

  /// The 32 search of a phone toolbar, where every control of the row has one
  /// height.
  final bool compact;

  /// False draws F2's disabled state, for a search with nothing to search.
  final bool enabled;

  @override
  State<GlitchSearchField> createState() => _GlitchSearchFieldState();
}

class _GlitchSearchFieldState extends State<GlitchSearchField> {
  late final _ownText = TextEditingController();
  final _focusNode = FocusNode();

  TextEditingController get _text => widget.text ?? _ownText;

  @override
  void initState() {
    super.initState();
    widget.controller?._field = this;
  }

  @override
  void didUpdateWidget(GlitchSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    if (oldWidget.controller?._field == this) {
      oldWidget.controller?._field = null;
    }
    widget.controller?._field = this;
  }

  @override
  void dispose() {
    if (widget.controller?._field == this) widget.controller?._field = null;
    if (widget.text == null) _ownText.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _clear({required bool refocus}) {
    clearSearchText(_text, widget.onChanged);
    // The tap that clears lands outside the field, which drops the caret.
    if (refocus) _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) => GlitchField(
    type: GlitchFieldType.search,
    compact: widget.compact,
    enabled: widget.enabled,
    controller: _text,
    focusNode: _focusNode,
    placeholder: widget.placeholder,
    onChanged: widget.onChanged,
  );
}
