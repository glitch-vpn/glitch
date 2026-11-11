// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_field.dart';

/// F2's search over a list, owning the text it holds: the caller hears each
/// change and keeps no controller.
class GlitchSearchField extends StatefulWidget {
  const GlitchSearchField({
    required this.placeholder,
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  /// The 32 search of a phone toolbar, where every control of the row has one
  /// height.
  final bool compact;

  @override
  State<GlitchSearchField> createState() => _GlitchSearchFieldState();
}

class _GlitchSearchFieldState extends State<GlitchSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlitchField(
    type: GlitchFieldType.search,
    compact: widget.compact,
    controller: _controller,
    placeholder: widget.placeholder,
    onChanged: widget.onChanged,
  );
}
