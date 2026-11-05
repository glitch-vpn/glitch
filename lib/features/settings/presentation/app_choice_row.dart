// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';

/// K18's app row: a list row (56 on the phone, 48 on the desktop) with a 32
/// disc for the app's icon, the name over its package or executable, and the
/// checkbox in a 32 slot. [movesFrom] names the opposite list that already
/// holds the app: the row grows by one line saying ticking it moves it.
class AppChoiceRow extends StatelessWidget {
  const AppChoiceRow({
    required this.app,
    required this.checked,
    required this.onTap,
    this.movesFrom,
    this.icon,
    super.key,
  });

  final PickableApp app;
  final bool checked;
  final RuleOutcome? movesFrom;

  /// The app's artwork once it has arrived; the disc stays plain until then.
  final Uint8List? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final t = context.t.settings.routing;

    final conflict = switch (movesFrom) {
      RuleOutcome.direct => t.wizard.movesHere.bypass,
      RuleOutcome.proxy => t.wizard.movesHere.through,
      RuleOutcome.reject => t.wizard.movesHere.block,
      RuleOutcome.route || null => null,
    };

    return Semantics(
      checked: checked,
      label: app.label,
      child: ExcludeSemantics(
        child: GlitchSurface(
          calm: Colors.transparent,
          hovered: colors.surface2,
          pressed: colors.surface3,
          onTap: onTap,
          decoration:
              (fill, _) => BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(metrics.roundControl),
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
                SizedBox(
                  height: metrics.listRowTall,
                  child: Row(
                    spacing: metrics.spacingSm,
                    children: [
                      _Disc(icon: icon),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: metrics.spacing2xs,
                          children: [
                            Text(
                              app.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.rowTitle.copyWith(
                                color: colors.fg,
                              ),
                            ),
                            if (app.value != app.label)
                              Text(
                                app.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.typography.codeS.copyWith(
                                  color: colors.mutedFg,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox.square(
                        dimension: 32 * metrics.scale,
                        child: Center(child: GlitchCheckbox(value: checked)),
                      ),
                    ],
                  ),
                ),
                if (conflict != null)
                  Text(
                    conflict,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.accentYellow,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.icon});

  final Uint8List? icon;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final colors = context.tokens.colors;
    final size = 32 * metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface3,
        shape: BoxShape.circle,
        border: Border.all(color: colors.border, width: metrics.scale),
      ),
      child: SizedBox.square(
        dimension: size,
        child:
            icon == null
                ? null
                : ClipOval(
                  child: Image.memory(
                    icon!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                  ),
                ),
      ),
    );
  }
}
