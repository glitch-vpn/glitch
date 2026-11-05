// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'glitch_button.dart';

/// The header button of a phone list's Edit mode: «Edit», and «Done» while the
/// mode lasts. It switches a mode and goes nowhere, so it is an F1 secondary
/// compact rather than a link.
class ListEditButton extends StatelessWidget {
  const ListEditButton({
    required this.editing,
    required this.editLabel,
    required this.doneLabel,
    required this.onPressed,
    super.key,
  });

  final bool editing;
  final String editLabel;
  final String doneLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => GlitchButton.secondary(
    label: editing ? doneLabel : editLabel,
    onPressed: onPressed,
    size: GlitchButtonSize.compact,
  );
}
