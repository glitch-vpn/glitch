// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';

/// Shown instead of a provider card when nothing is stored yet — the design has
/// no "empty group" state, so an empty group must never be rendered as one.
class NoServersCard extends StatelessWidget {
  const NoServersCard({
    required this.title,
    required this.subtitle,
    this.onAdd,
    this.onScanQr,
    this.onPaste,
    super.key,
  });

  static const height = 352.0;
  static const horizontalPadding = 48.0;

  final String title;
  final String subtitle;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: BoxConstraints(minHeight: height * scale),
        decoration: BoxDecoration(
          color: tokens.colors.surface,
          borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          border: Border.all(color: tokens.colors.border, width: scale),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding * scale,
          vertical: tokens.metrics.spacingLg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: tokens.typography.headline.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
            SizedBox(height: tokens.metrics.spacingLg),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(color: tokens.colors.fg),
            ),
            SizedBox(height: tokens.metrics.spacingLg),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlitchButton.secondaryIcon(
                  icon: tokens.icons.add,
                  semanticLabel: context.t.accessibility.add,
                  onPressed: onAdd,
                ),
                SizedBox(width: tokens.metrics.spacingSm),
                GlitchButton.secondaryIcon(
                  icon: tokens.icons.scanQr,
                  semanticLabel: context.t.accessibility.scanQr,
                  onPressed: onScanQr,
                ),
                SizedBox(width: tokens.metrics.spacingSm),
                GlitchButton.secondaryIcon(
                  icon: tokens.icons.paste,
                  semanticLabel: context.t.accessibility.paste,
                  onPressed: onPaste,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
