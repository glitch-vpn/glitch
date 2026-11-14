// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';

/// The width of the control column of a desktop setting row (K13).
const desktopControlColumn = 360.0;

/// The label width a row keeps when the control column has to give way.
const _narrowLabelWidth = 120.0;

/// The label column of a described row (K13's `DESCRIBED_LABEL_COLUMN`).
const describedLabelColumn = 240.0;

/// K13's desktop setting row: the lead icon and the label take what is left,
/// the control sits in a 360 column — a select fills it, segments and swatches
/// start at its left edge, a toggle ends at its right. A row of the desktop's 32
/// grid is 40 tall with no gap beside the next; a taller control grows it.
class DesktopSettingRow extends StatelessWidget {
  const DesktopSettingRow({
    required this.label,
    required this.control,
    this.icon,
    this.controlAlignment = Alignment.centerLeft,
    this.onTap,
    super.key,
  });

  /// A row with no lead, such as a provider's, starts its label at the edge.
  final IconData? icon;
  final String label;
  final Widget control;
  final AlignmentGeometry controlAlignment;

  /// A row that opens something answers hover and press as a whole.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    final line = LayoutBuilder(
      // The control column gives way to the label in a strip a drawer narrows.
      builder:
          (context, constraints) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: metrics.listRow),
            child: Row(
              spacing: metrics.spacingLg,
              children: [
                Expanded(
                  child: Row(
                    spacing: metrics.spacing2xs,
                    children: [
                      if (icon case final lead?)
                        GlyphSlot(
                          icon: lead,
                          size: 16,
                          box: 32,
                          color: tokens.colors.fg,
                        ),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.typography.rowTitle.copyWith(
                            color: tokens.colors.fg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: math.min(
                    desktopControlColumn * metrics.scale,
                    constraints.maxWidth -
                        metrics.spacingLg -
                        _narrowLabelWidth * metrics.scale,
                  ),
                  child: Align(alignment: controlAlignment, child: control),
                ),
              ],
            ),
          ),
    );

    return _Tappable(onTap: onTap, child: line);
  }
}

/// K13's described row: the label in a 240 column, the description in `body-s`
/// `muted-fg` beside it, a warning or danger note under that, the control at the
/// end. One line of description makes it 40.
class DesktopDescribedRow extends StatelessWidget {
  const DesktopDescribedRow({
    required this.label,
    required this.control,
    this.description,
    this.danger,
    this.onTap,
    super.key,
  });

  final String label;
  final Widget control;
  final String? description;

  /// A note in `danger`, under the description.
  final String? danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return _Tappable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: metrics.spacingLg,
          children: [
            SizedBox(
              width: describedLabelColumn * metrics.scale,
              child: Padding(
                padding: EdgeInsets.only(top: 2 * metrics.scale),
                child: Text(
                  label,
                  style: tokens.typography.rowTitle.copyWith(color: colors.fg),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: metrics.spacing2xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (description case final text?)
                      Text(
                        text,
                        style: tokens.typography.bodyS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    if (danger case final text?)
                      Text(
                        text,
                        style: tokens.typography.bodyS.copyWith(
                          color: colors.danger,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: 24 * metrics.scale),
              child: Align(alignment: Alignment.centerRight, child: control),
            ),
          ],
        ),
      ),
    );
  }
}

/// A desktop described row of one boolean setting: the whole row toggles.
class DesktopToggleRow extends ConsumerWidget {
  const DesktopToggleRow({
    required this.label,
    required this.value,
    required this.write,
    this.description,
    this.danger,
    super.key,
  });

  final String label;
  final bool value;
  final Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
  write;
  final String? description;
  final String? danger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DesktopDescribedRow(
      label: label,
      description: description,
      danger: danger,
      control: GlitchRowToggle(value: value),
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(await write(ref.read(settingsRepositoryProvider)));
      },
    );
  }
}

/// A row with no fill at rest on the page's `bg`: a tap target answers hover
/// with `surface` and press with `surface2`, a plain one draws as it is.
class _Tappable extends StatelessWidget {
  const _Tappable({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return child;

    final tokens = context.tokens;
    final colors = tokens.colors;

    return GlitchSurface(
      calm: Colors.transparent,
      hovered: colors.surface,
      pressed: colors.surface2,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          ),
      child: child,
    );
  }
}
