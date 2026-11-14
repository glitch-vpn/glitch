// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import 'config_editor/config_editing_controller.dart';
import 'glitch_field.dart';

/// The config editor with a value the user reads and selects but does not
/// change: numbered, coloured and scrolling like K7's field, with no message
/// line. Under a bounded height it scrolls inside; lay it out under a
/// `BudgetedColumn` to have it give way to what stands beside it.
class GlitchConfigPreview extends StatefulWidget {
  const GlitchConfigPreview({required this.text, super.key});

  final String text;

  @override
  State<GlitchConfigPreview> createState() => _GlitchConfigPreviewState();
}

class _GlitchConfigPreviewState extends State<GlitchConfigPreview> {
  late final ConfigEditingController _controller = ConfigEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(GlitchConfigPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlitchField.configEditor(
      controller: _controller,
      readOnly: true,
      messageLine: false,
    );
  }
}
