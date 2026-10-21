// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../i18n/translations.g.dart';

class AddConfigSheet extends StatefulWidget {
  const AddConfigSheet({required this.onSubmit, this.onScanQr, super.key});

  /// The sheet's body scrolls, so the editor needs a height of its own.
  /// Fitted, not measured: room for a subscription link and a few config lines.
  static const editorHeight = 160.0;
  static const docsUrl = 'https://glitch-vpn.github.io/docs';

  final Future<void> Function(String blob) onSubmit;
  final VoidCallback? onScanQr;

  @override
  State<AddConfigSheet> createState() => _AddConfigSheetState();
}

class _AddConfigSheetState extends State<AddConfigSheet> {
  final _controller = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.trim().isNotEmpty) _controller.text = text;
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(_controller.text);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final hasText = _controller.text.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.t.addConfig.subtitle,
          style: tokens.typography.title.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        const _DocsHint(),
        SizedBox(height: tokens.metrics.spacingMd),
        Row(
          children: [
            GlitchButton.secondaryIcon(
              icon: tokens.icons.paste,
              onPressed: _paste,
            ),
            if (widget.onScanQr != null) ...[
              SizedBox(width: tokens.metrics.spacingSm),
              GlitchButton.secondaryIcon(
                icon: tokens.icons.scanQr,
                onPressed: widget.onScanQr,
              ),
            ],
            const Spacer(),
            GlitchButton.secondaryIcon(
              icon: tokens.icons.close,
              onPressed: hasText ? _controller.clear : null,
            ),
          ],
        ),
        SizedBox(height: tokens.metrics.spacingMd),
        SizedBox(
          height: AddConfigSheet.editorHeight * tokens.metrics.scale,
          child: _Editor(controller: _controller),
        ),
        SizedBox(height: tokens.metrics.spacingSm),
        GlitchButton.secondary(
          label: context.t.addConfig.submit,
          icon: tokens.icons.add,
          block: true,
          loading: _submitting,
          onPressed: hasText ? _submit : null,
        ),
      ],
    );
  }
}

class _DocsHint extends StatefulWidget {
  const _DocsHint();

  @override
  State<_DocsHint> createState() => _DocsHintState();
}

class _DocsHintState extends State<_DocsHint> {
  late final TapGestureRecognizer _tap =
      TapGestureRecognizer()
        ..onTap = () => launchUrl(Uri.parse(AddConfigSheet.docsUrl));

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text.rich(
      TextSpan(
        style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
        children: [
          TextSpan(text: '${context.t.addConfig.hint}\n'),
          TextSpan(
            text: AddConfigSheet.docsUrl,
            recognizer: _tap,
            style: TextStyle(
              color: tokens.colors.accentBlue,
              decoration: TextDecoration.underline,
              decorationColor: tokens.colors.accentBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return GlitchField(
      type: GlitchFieldType.config,
      controller: controller,
      expands: true,
      messageLine: false,
      placeholder: context.t.addConfig.placeholder,
    );
  }
}
