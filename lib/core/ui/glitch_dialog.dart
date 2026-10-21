// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_container_header.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';

/// The affected object of a destructive dialog: its name on one line and, under
/// it, a detail of at most two.
class GlitchDialogScope {
  const GlitchDialogScope({required this.name, this.icon, this.detail});

  final String name;
  final String? detail;
  final IconData? icon;
}

/// F13, the card of a dialog. A dialog is for the destructive alone — an
/// irreversible action or the loss of done work — so the icon is always
/// `accent-pink` on `accent-bg-pink` and the verb is always the danger button;
/// it has no tone and no ×. The scrim and the motion belong to the route that
/// shows it (`showGlitchDialog`).
class GlitchDialog extends StatelessWidget {
  const GlitchDialog({
    required this.title,
    required this.cancel,
    required this.verb,
    this.icon,
    this.body,
    this.scope,
    this.desktop = false,
    super.key,
  });

  /// The desktop card is this wide at any window width; elsewhere it fills the
  /// column the route leaves it.
  static const desktopWidth = 400.0;
  static const iconBox = 40.0;
  static const iconGlyph = 24.0;
  static const scopeIconGlyph = 16.0;

  /// The scope's icon sits on the name's first line, which is 20 tall.
  static const scopeIconOffset = 2.0;
  static const scopeDetailLines = 2;

  final String title;
  final String cancel;
  final String verb;
  final IconData? icon;

  /// Names the consequence, never «Are you sure?».
  final String? body;
  final GlitchDialogScope? scope;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final card = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(metrics.roundDialog),
          side: BorderSide(color: colors.border, width: metrics.scale),
        ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingLg),
          child: GlitchInitialFocus(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacingMd,
              children: [
                if (icon != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: iconBox * metrics.scale,
                      height: iconBox * metrics.scale,
                      decoration: BoxDecoration(
                        color: colors.accentBgPink,
                        borderRadius: BorderRadius.circular(
                          metrics.roundControl,
                        ),
                      ),
                      child: Center(
                        child: GlyphSlot(
                          icon: icon!,
                          size: iconGlyph,
                          color: colors.accentPink,
                        ),
                      ),
                    ),
                  ),
                Text(
                  title,
                  maxLines: GlitchContainerHeader.titleLines,
                  overflow: TextOverflow.clip,
                  style: tokens.typography.title.copyWith(color: colors.fg),
                ),
                if (body != null)
                  Text(
                    body!,
                    style: tokens.typography.body.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                if (scope != null) _Scope(scope: scope!),
                Row(
                  spacing: metrics.spacingSm,
                  children: [
                    Expanded(
                      child: GlitchButton.secondary(
                        label: cancel,
                        block: true,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    Expanded(
                      child: GlitchButton.danger(
                        label: verb,
                        block: true,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return desktop
        ? SizedBox(width: desktopWidth * metrics.scale, child: card)
        : card;
  }
}

class _Scope extends StatelessWidget {
  const _Scope({required this.scope});

  final GlitchDialogScope scope;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        border: Border.all(color: colors.border, width: metrics.scale),
      ),
      child: Padding(
        padding: EdgeInsets.all(metrics.spacingSm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: metrics.spacingXs,
          children: [
            if (scope.icon != null)
              Padding(
                padding: EdgeInsets.only(
                  top: GlitchDialog.scopeIconOffset * metrics.scale,
                ),
                child: GlyphSlot(
                  icon: scope.icon!,
                  size: GlitchDialog.scopeIconGlyph,
                  color: colors.mutedFg,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: metrics.spacing2xs,
                children: [
                  Text(
                    scope.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.body.copyWith(color: colors.fg),
                  ),
                  if (scope.detail != null)
                    Text(
                      scope.detail!,
                      maxLines: GlitchDialog.scopeDetailLines,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
