// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_container_header.dart';
import 'glitch_dialog_card.dart';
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

/// What the verb of a [GlitchDialog] does to what the user has.
enum GlitchDialogTone {
  /// An irreversible action or the loss of done work: the icon `accent-pink` on
  /// `accent-bg-pink`, the verb the danger button.
  destructive,

  /// A confirmation of a step that destroys nothing but has a consequence to
  /// accept first: the icon `fg` on `surface2`, the verb an F1 primary.
  neutral,

  /// News with a way out: the title says what came, the icon `fg` on
  /// `surface2` and the verb an F1 secondary, since nothing is being asked.
  news,

  /// [news] that must not be missed: the icon `warning-mark` on
  /// `accent-bg-yellow`.
  newsWarning,
}

/// F13, the card of a dialog: the destructive, or a neutral confirmation of a
/// step with a consequence. It has no × and no third button. The scrim and the
/// motion belong to the route that shows it (`showGlitchDialog`).
class GlitchDialog extends StatelessWidget {
  const GlitchDialog({
    required this.title,
    required this.cancel,
    required this.verb,
    this.icon,
    this.body,
    this.scope,
    this.content,
    this.head,
    this.tone = GlitchDialogTone.destructive,
    this.desktop = false,
    this.tablet = false,
    this.cancelHoldsFocus = false,
    this.verbEnabled = true,
    this.onCancel,
    this.onVerb,
    super.key,
  });

  /// The desktop card is this wide at any window width; elsewhere it fills the
  /// column the route leaves it.
  static const desktopWidth = 400.0;

  /// The tablet's card is the phone's, centred on its screen.
  static const tabletWidth = 358.0;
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

  /// What a dialog carries under its title and [body]: a news dialog's text, or
  /// the address a link warning asks about.
  final Widget? content;

  /// What stands over the icon: the step bars of a confirmation that takes two
  /// steps, the second replacing the first in the same card (F13 «steps»).
  final Widget? head;
  final GlitchDialogTone tone;
  final bool desktop;
  final bool tablet;

  /// Cancel takes the focus when the card opens, for a remote that has no
  /// pointer to reach it with (the television's exit, K32).
  final bool cancelHoldsFocus;

  /// When false, the verb button is disabled (for example while an in-app
  /// update downloads, VM15).
  final bool verbEnabled;

  /// Overrides the cancel button's action; defaults to popping false.
  final VoidCallback? onCancel;

  /// Overrides the verb button's action; defaults to popping true.
  final VoidCallback? onVerb;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final news =
        tone == GlitchDialogTone.news || tone == GlitchDialogTone.newsWarning;
    final neutral = tone == GlitchDialogTone.neutral || news;
    final warning = tone == GlitchDialogTone.newsWarning;

    final card = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: GlitchDialogCard(
        child: GlitchInitialFocus(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingMd,
            children: [
              // A short screen or large text scrolls what the card says, so
              // the two answers stay in reach.
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: metrics.spacingMd,
                    children: [
                      if (head != null) head!,
                      if (icon != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: iconBox * metrics.scale,
                            height: iconBox * metrics.scale,
                            decoration: BoxDecoration(
                              color:
                                  warning
                                      ? colors.accentBgYellow
                                      : neutral
                                      ? colors.surface2
                                      : colors.accentBgPink,
                              borderRadius: BorderRadius.circular(
                                metrics.roundControl,
                              ),
                            ),
                            child: Center(
                              child: GlyphSlot(
                                icon: icon!,
                                size: iconGlyph,
                                color:
                                    warning
                                        ? colors.warningMark
                                        : neutral
                                        ? colors.fg
                                        : colors.accentPink,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        title,
                        maxLines: GlitchContainerHeader.titleLines,
                        overflow: TextOverflow.clip,
                        style: tokens.typography.title.copyWith(
                          color: colors.fg,
                        ),
                      ),
                      if (body != null)
                        Text(
                          body!,
                          style: tokens.typography.body.copyWith(
                            color: colors.mutedFg,
                          ),
                        ),
                      if (scope != null) _Scope(scope: scope!),
                      if (content != null) content!,
                    ],
                  ),
                ),
              ),
              Row(
                spacing: metrics.spacingSm,
                children: [
                  Expanded(
                    child: GlitchButton.secondary(
                      label: cancel,
                      block: true,
                      autofocus: cancelHoldsFocus,
                      onPressed:
                          onCancel ?? () => Navigator.of(context).pop(false),
                    ),
                  ),
                  Expanded(
                    child:
                        news
                            ? GlitchButton.secondary(
                              label: verb,
                              block: true,
                              onPressed:
                                  verbEnabled
                                      ? (onVerb ??
                                          () => Navigator.of(context).pop(true))
                                      : null,
                            )
                            : neutral
                            ? GlitchButton.primary(
                              label: verb,
                              block: true,
                              onPressed:
                                  verbEnabled
                                      ? (onVerb ??
                                          () => Navigator.of(context).pop(true))
                                      : null,
                            )
                            : GlitchButton.danger(
                              label: verb,
                              block: true,
                              onPressed:
                                  verbEnabled
                                      ? (onVerb ??
                                          () => Navigator.of(context).pop(true))
                                      : null,
                            ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return desktop || tablet
        ? SizedBox(
          width: (desktop ? desktopWidth : tabletWidth) * metrics.scale,
          child: card,
        )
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
