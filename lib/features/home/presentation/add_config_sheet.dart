// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_icon_button.dart';
import '../../../core/ui/glitch_modal.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../i18n/translations.g.dart';

class AddConfigSheet extends StatefulWidget {
  const AddConfigSheet({
    required this.onSubmit,
    required this.onClose,
    this.onScanQr,
    super.key,
  });

  static const cardWidth = 361.0;
  static const wideCardWidth = 552.0;
  static const cardHeight = 600.0;
  static const actionIconSize = 18.0;
  static const headerIconSize = 24.0;
  static const docsUrl = 'https://docs.glitch.zone';

  final Future<void> Function(String blob) onSubmit;
  final VoidCallback onClose;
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

    final desktop = context.shellMode.isDesktop;

    return GlitchModal(
      onDismiss: widget.onClose,
      notched: desktop,
      maxWidth:
          desktop ? AddConfigSheet.wideCardWidth : AddConfigSheet.cardWidth,
      maxHeight: AddConfigSheet.cardHeight,
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            SizedBox(height: tokens.metrics.spacingLg),
            Text(
              context.t.addConfig.subtitle,
              style: tokens.typography.header5.copyWith(color: colors.fg),
            ),
            SizedBox(height: tokens.metrics.spacingSm),
            const _DocsHint(),
            SizedBox(height: tokens.metrics.spacingMd),
            Row(
              children: [
                GlitchIconButton(
                  icon: tokens.icons.paste,
                  iconSize: AddConfigSheet.actionIconSize,
                  onPressed: _paste,
                ),
                if (widget.onScanQr != null) ...[
                  SizedBox(width: tokens.metrics.spacingSm),
                  GlitchIconButton(
                    icon: tokens.icons.scanQr,
                    iconSize: AddConfigSheet.actionIconSize,
                    onPressed: widget.onScanQr,
                  ),
                ],
                const Spacer(),
                GlitchIconButton(
                  icon: tokens.icons.close,
                  iconSize: AddConfigSheet.actionIconSize,
                  color: colors.accentPink,
                  onPressed: hasText ? _controller.clear : null,
                ),
              ],
            ),
            SizedBox(height: tokens.metrics.spacingMd),
            Flexible(child: _Editor(controller: _controller)),
            SizedBox(height: tokens.metrics.spacingSm),
            GlitchButton(
              label: context.t.addConfig.submit,
              enabled: hasText && !_submitting,
              busy: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlyphSlot(
          icon: tokens.icons.vpnLock,
          size: AddConfigSheet.headerIconSize,
          color: tokens.colors.fg,
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        Flexible(
          child: Text(
            context.t.addConfig.title,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.header4.copyWith(color: tokens.colors.fg),
          ),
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
        style: tokens.typography.plainSmall.copyWith(
          color: tokens.colors.mutedFg,
        ),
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
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Container(
      padding: EdgeInsets.all(tokens.metrics.spacingXs),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
        border: Border.all(color: colors.border, width: tokens.metrics.scale),
      ),
      child: TextField(
        controller: controller,
        // What is typed here is a vless UUID or a WireGuard private key, which
        // the defaults hand to the platform keyboard's personalised dictionary.
        enableIMEPersonalizedLearning: false,
        autocorrect: false,
        enableSuggestions: false,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: tokens.typography.codeXs.copyWith(color: colors.fg),
        decoration: InputDecoration.collapsed(
          hintText: context.t.addConfig.placeholder,
          hintStyle: tokens.typography.codeXs.copyWith(color: colors.mutedFg),
        ),
      ),
    );
  }
}
