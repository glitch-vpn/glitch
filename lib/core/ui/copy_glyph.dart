// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';

/// K5's copy mark: a `copy` glyph of 12 beside a caption, which turns into a
/// `check` in `accent-green` for a second once [text] is on the clipboard. The
/// confirmation is the glyph itself, as F1's «copied»; there is no toast.
///
/// With no [text] there is nothing to copy and the glyph is disabled.
class CopyGlyph extends StatefulWidget {
  const CopyGlyph({required this.text, required this.semanticLabel, super.key});

  static const glyphSize = 12.0;

  /// F1's minimum click target.
  static const targetSize = 24.0;

  final String? text;
  final String semanticLabel;

  @override
  State<CopyGlyph> createState() => _CopyGlyphState();
}

class _CopyGlyphState extends State<CopyGlyph> {
  bool _copied = false;
  bool _hovered = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(GlitchButton.copiedDuration, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final text = widget.text;

    final glyph = GlyphSlot(
      icon: _copied ? tokens.icons.check : tokens.icons.copy,
      size: CopyGlyph.glyphSize,
      box: CopyGlyph.targetSize,
      color: switch ((_copied, _hovered)) {
        (true, _) => colors.accentGreen,
        (_, true) => colors.fg,
        _ => colors.mutedFg,
      },
    );

    return Semantics(
      button: true,
      enabled: text != null,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: Opacity(
        opacity: text == null ? GlitchMetrics.disabledOpacity : 1,
        child: MouseRegion(
          cursor:
              text == null
                  ? SystemMouseCursors.forbidden
                  : SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: text == null ? null : () => _copy(text),
            child: glyph,
          ),
        ),
      ),
    );
  }
}
