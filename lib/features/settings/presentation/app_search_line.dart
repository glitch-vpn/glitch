// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';

/// The Android picker's search block (K18): the search at full width, and under
/// it «Hide system apps» at the control's height, on until it is turned off;
/// a label that needs more lines grows the row and the box stays at the first
/// line's centre.
class AppSearchLine extends ConsumerWidget {
  const AppSearchLine({
    required this.placeholder,
    required this.onChanged,
    super.key,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final hidden = ref.watch(hideSystemAppsProvider);
    final label = context.t.settings.routing.appPicker.hideSystemApps;
    final labelStyle = tokens.typography.rowTitle.copyWith(color: colors.fg);
    final labelLine = lineHeightOf(context, labelStyle);
    final firstLine = math.max(metrics.control, labelLine);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingSm,
      children: [
        GlitchSearchField(placeholder: placeholder, onChanged: onChanged),
        Semantics(
          checked: hidden,
          label: label,
          child: ExcludeSemantics(
            child: GlitchTapTarget(
              focus: GlitchSurfaceFocus.inside,
              radius: metrics.roundControl,
              onTap:
                  () => ref.read(hideSystemAppsProvider.notifier).set(!hidden),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: metrics.control),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spacingXs,
                  children: [
                    SizedBox(
                      height: firstLine,
                      child: Center(child: GlitchCheckbox(value: hidden)),
                    ),
                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: (firstLine - labelLine) / 2,
                        ),
                        child: Text(label, style: labelStyle),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
