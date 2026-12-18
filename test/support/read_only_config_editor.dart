// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch/core/ui/config_editor/config_editing_controller.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/i18n/translations.g.dart';

/// The config editor holding a value it only reads: numbered, coloured and
/// foldable, without a message line.
class ReadOnlyConfigEditor extends StatefulWidget {
  const ReadOnlyConfigEditor({required this.text, super.key});

  final String text;

  @override
  State<ReadOnlyConfigEditor> createState() => _ReadOnlyConfigEditorState();
}

class _ReadOnlyConfigEditorState extends State<ReadOnlyConfigEditor> {
  late final _controller = ConfigEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlitchField.configEditor(
    controller: _controller,
    semanticLabel: context.t.serverSelection.shareRows.config,
    readOnly: true,
    messageLine: false,
  );
}
