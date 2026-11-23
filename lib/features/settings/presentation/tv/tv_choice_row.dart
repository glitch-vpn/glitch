// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../standard_routing_rows.dart';

/// K16's choice row for a remote, a row of an F19 block: the radio alone marks
/// the one in force, and the D-pad lifts the fill and rings the row.
class TvChoiceRow extends StatelessWidget {
  const TvChoiceRow({
    required this.label,
    required this.selected,
    required this.onSelect,
    this.hint,
    this.description,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final bool selected;
  final String? hint;
  final String? description;
  final bool enabled;
  final bool autofocus;
  final FocusNode? focusNode;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final radius = context.tokens.metrics.roundCard;

    return TvFocusBox(
      label: label,
      radius: radius,
      enabled: enabled,
      autofocus: autofocus,
      focusNode: focusNode,
      onSelect: onSelect,
      builder:
          (context, focused) => ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: StandardChoiceRow(
              grouped: true,
              lifted: focused,
              label: label,
              hint: hint,
              description: description,
              address: description != null,
              enabled: enabled,
              selected: selected,
              onTap: onSelect,
            ),
          ),
    );
  }
}
