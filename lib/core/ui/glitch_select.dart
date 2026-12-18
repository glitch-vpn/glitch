// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_field.dart';
import 'glitch_options_menu.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';
import 'surface_stroke.dart';

/// K14's dropdown: the F2 field's box with the chosen value in `body` and a
/// chevron, over an F18 panel that hangs 4 under it at its width. The trigger
/// fills the width it is given; [compact] is for a row whose controls share
/// F2's single-line height.
///
/// A null [onChanged] is a value the user cannot change, drawn as F2's
/// disabled state.
class GlitchSelect<T> extends StatelessWidget {
  const GlitchSelect({
    required this.value,
    required this.options,
    required this.onChanged,
    this.compact = false,
    this.semanticLabel,
    this.applyAfterClose = false,
    this.visibleRows,
    this.onOpen,
    super.key,
  });

  static const compactHeight = GlitchField.regularHeight;
  final T value;
  final List<({T value, String label})> options;
  final ValueChanged<T>? onChanged;
  final bool compact;

  /// What the control is, read with the chosen option as its value. The
  /// option's own text stays on screen and is not read again.
  final String? semanticLabel;

  /// A pick is handed to [onChanged] once the list has closed, for a choice
  /// that moves what stands under the pointer.
  final bool applyAfterClose;

  /// How many options show before the list scrolls inside its panel.
  final int? visibleRows;

  /// Where the choices open on a shell that shows them in a sheet of its own:
  /// a tap calls this instead of opening the panel.
  final VoidCallback? onOpen;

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
            width: handle.anchor.width,
            visibleRows: visibleRows,
            children: [
              for (final option in options)
                GlitchMenuRow(
                  label: option.label,
                  checked: option.value == value,
                  autofocus: handle.opensByKeyboard && option.value == value,
                  onTap:
                      () => handle.choose(
                        () => onChanged?.call(option.value),
                        afterClose: applyAfterClose,
                      ),
                ),
            ],
          ),
      triggerBuilder:
          (context, open, toggle) => _Trigger(
            label: _label,
            semanticLabel: semanticLabel,
            open: open,
            enabled: _enabled,
            height: compact ? compactHeight * scale : tokens.metrics.control,
            onTap: onOpen ?? toggle,
          ),
    );
  }
}

class _Trigger extends StatelessWidget {
  const _Trigger({
    required this.label,
    required this.semanticLabel,
    required this.open,
    required this.enabled,
    required this.height,
    required this.onTap,
  });

  final String label;
  final String? semanticLabel;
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

    final trigger = GlitchKeyboardFocus(
      builder:
          (context, focused) => GlitchFocusRing.around(
            visible: focused && enabled,
            radius: tokens.metrics.roundControl,
            child: Opacity(
              opacity: enabled ? 1 : GlitchMetrics.disabledOpacity,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: GlitchSurface(
                  calm: colors.bg,
                  hovered: colors.bg,
                  pressed: colors.bg,
                  enabled: enabled,
                  focus: GlitchSurfaceFocus.none,
                  onTap: enabled ? onTap : null,
                  decoration:
                      (fill, state) => BoxDecoration(
                        color: fill,
                        borderRadius: radius,
                        border: Border.all(
                          color: fieldStroke(colors, state, open: open),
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
                          child: ExcludeSemantics(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.body.copyWith(
                                color: colors.fg,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.metrics.spacingXs),
                        GlyphSlot(
                          icon:
                              open
                                  ? tokens.icons.chevronUp
                                  : tokens.icons.chevronDown,
                          size: GlitchMetrics.chevronGlyphSize,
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
    return Semantics(
      button: true,
      enabled: enabled,
      expanded: open,
      label: semanticLabel ?? label,
      value: semanticLabel == null ? null : label,
      child: trigger,
    );
  }
}
