// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_options_menu.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';

/// K14's dropdown: the F2 field's box with the chosen value in `body` and a
/// chevron, over an F18 panel that hangs 4 under it at its width. The trigger
/// fills the width it is given; it is 40 high in a setting row and 32 when
/// [compact], in a row whose controls share that height.
///
/// A null [onChanged] is a value the user cannot change, drawn as F2's
/// disabled state.
class GlitchSelect<T> extends StatelessWidget {
  const GlitchSelect({
    required this.value,
    required this.options,
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  static const regularHeight = 40.0;
  static const compactHeight = 32.0;
  static const chevronSize = 12.0;

  final T value;
  final List<({T value, String label})> options;
  final ValueChanged<T>? onChanged;
  final bool compact;

  bool get _enabled => onChanged != null;

  String get _label =>
      options.firstWhere((option) => option.value == value).label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return GlitchMenuAnchor(
      panelBuilder:
          (context, handle) => GlitchMenuPanel(
            width: math.max(
              handle.anchor.width,
              GlitchMenuPanel.minWidth * scale,
            ),
            children: [
              for (final option in options)
                GlitchMenuRow(
                  label: option.label,
                  checked: option.value == value,
                  autofocus: handle.opensByKeyboard && option.value == value,
                  onTap:
                      () => handle.choose(() => onChanged?.call(option.value)),
                ),
            ],
          ),
      triggerBuilder:
          (context, open, toggle) => _Trigger(
            label: _label,
            open: open,
            enabled: _enabled,
            height: (compact ? compactHeight : regularHeight) * scale,
            onTap: toggle,
          ),
    );
  }
}

class _Trigger extends StatelessWidget {
  const _Trigger({
    required this.label,
    required this.open,
    required this.enabled,
    required this.height,
    required this.onTap,
  });

  final String label;
  final bool open;
  final bool enabled;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(tokens.metrics.roundControl);

    return GlitchKeyboardFocus(
      builder:
          (context, focused) => GlitchFocusRing.around(
            visible: focused && enabled,
            radius: tokens.metrics.roundControl,
            scale: scale,
            child: Opacity(
              opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
              // The height is the box's outer edge, which a bordered child
              // would grow.
              child: SizedBox(
                height: height,
                child: GlitchSurface(
                  calm: colors.bg,
                  hovered: colors.bg,
                  pressed: colors.bg,
                  enabled: enabled,
                  onTap: enabled ? onTap : null,
                  decoration:
                      (fill, state) => BoxDecoration(
                        color: fill,
                        borderRadius: radius,
                        border: Border.all(
                          color: switch ((open, state)) {
                            (true, _) => colors.accentBlue,
                            (_, GlitchSurfaceState.calm) => colors.strongMuted,
                            _ => colors.fg,
                          },
                          width: scale,
                        ),
                      ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.metrics.spacingSm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.body.copyWith(
                              color: colors.fg,
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.metrics.spacingXs),
                        GlyphSlot(
                          icon:
                              open
                                  ? tokens.icons.chevronUp
                                  : tokens.icons.chevronDown,
                          size: GlitchSelect.chevronSize,
                          color: colors.mutedFg,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
