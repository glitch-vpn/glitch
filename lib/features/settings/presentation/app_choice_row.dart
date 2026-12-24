// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icon.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';

/// What an [AppChoiceRow] writes under the app's name.
enum AppRowDetail { value, path, none }

/// What a row says of a value that [list] holds and an addition moves, null
/// when none does.
String? movesHereText(Translations t, RuleOutcome? list) => switch (list) {
  RuleOutcome.direct => t.settings.routing.wizard.movesHere.bypass,
  RuleOutcome.proxy => t.settings.routing.wizard.movesHere.through,
  RuleOutcome.reject => t.settings.routing.wizard.movesHere.block,
  RuleOutcome.route || null => null,
};

/// K18's app row: a list row (56 on the phone, 48 on the desktop) with a 32
/// disc for the app's icon, the name over its package or executable, and the
/// checkbox in a 32 slot, left out when [checked] is null (a picker that takes
/// one app on a tap). [movesFrom] names the opposite list that already
/// holds the app: the row grows by one line saying ticking it moves it.
///
/// [detail] is the line under the name: the package or executable (the
/// default), a running process's whole path cut at its start, or none, which
/// leaves a one-line row.
class AppChoiceRow extends StatelessWidget {
  const AppChoiceRow({
    required this.app,
    required this.checked,
    required this.onTap,
    this.movesFrom,
    this.icon,
    this.detail = AppRowDetail.value,
    this.grouped = false,
    this.lifted = false,
    super.key,
  });

  final PickableApp app;
  final bool? checked;
  final RuleOutcome? movesFrom;

  /// The app's artwork once it has arrived; the disc stays plain until then.
  final Uint8List? icon;
  final VoidCallback onTap;
  final AppRowDetail detail;

  /// A row of an F19 block: square, the block draws the fill and the lines.
  final bool grouped;

  /// The row holds the television's D-pad: the fill the pointer gives it.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final path = detail == AppRowDetail.path ? app.subtitle : null;
    final conflict = movesHereText(context.t, movesFrom);

    // The row's parts are unread one by one, not the row as a whole: the path's
    // tooltip needs a node to hang its bubble on.
    return Semantics(
      container: true,
      checked: checked,
      button: checked == null,
      label: app.label,
      child: GlitchSurface(
        calm: lifted ? colors.surface2 : Colors.transparent,
        hovered: colors.surface2,
        pressed: colors.surface3,
        onTap: onTap,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius:
                  grouped
                      ? BorderRadius.zero
                      : BorderRadius.circular(metrics.roundControl),
            ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            metrics.spacingSm,
            0,
            metrics.spacingSm,
            conflict == null ? 0 : metrics.spacingXs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      detail == AppRowDetail.none && app.value == app.label
                          ? metrics.listRow
                          : metrics.listRowTall,
                ),
                child: Row(
                  spacing: metrics.spacingSm,
                  children: [
                    ExcludeSemantics(child: AppIcon(size: 32, artwork: icon)),
                    Expanded(
                      child: Column(
                        // The row's box already sets the minimum, so the
                        // lines take only the height they need.
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: metrics.spacing2xs,
                        children: [
                          ExcludeSemantics(
                            child: Text(
                              app.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.rowTitle.copyWith(
                                color: colors.fg,
                              ),
                            ),
                          ),
                          if (path != null)
                            Tooltip(
                              message: path,
                              excludeFromSemantics: true,
                              child: ExcludeSemantics(
                                child: _StartCutText(
                                  path,
                                  style: tokens.typography.codeS.copyWith(
                                    color: colors.mutedFg,
                                  ),
                                ),
                              ),
                            )
                          else if (detail == AppRowDetail.value &&
                              app.value != app.label)
                            ExcludeSemantics(
                              child: Text(
                                app.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.typography.codeS.copyWith(
                                  color: colors.mutedFg,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (checked case final checked?)
                      ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 32 * metrics.scale,
                          child: Center(child: GlitchCheckbox(value: checked)),
                        ),
                      ),
                  ],
                ),
              ),
              if (conflict != null)
                ExcludeSemantics(
                  child: Text(
                    conflict,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.warningFg,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A one-line text that, where it does not fit, loses its start to an
/// ellipsis rather than its end, so a path keeps its exe and its folder.
class _StartCutText extends StatelessWidget {
  const _StartCutText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      double width(String candidate) =>
          (TextPainter(
            text: TextSpan(text: candidate, style: style),
            maxLines: 1,
            textDirection: TextDirection.ltr,
          )..layout()).width;

      var shown = text;
      if (width(text) > constraints.maxWidth) {
        var low = 0;
        var high = text.length;
        // The least start offset whose tail, after the ellipsis, fits.
        while (low < high) {
          final middle = (low + high) ~/ 2;
          if (width('…${text.substring(middle)}') <= constraints.maxWidth) {
            high = middle;
          } else {
            low = middle + 1;
          }
        }
        shown = '…${text.substring(low)}';
      }
      return Text(shown, maxLines: 1, softWrap: false, style: style);
    },
  );
}
