// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import 'rule_labels.dart';

/// K16 and K21: all available matcher types, wrapping at the column's edge.
class RuleTypeChoices extends StatelessWidget {
  const RuleTypeChoices({
    required this.kinds,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<RuleKind> kinds;
  final RuleKind selected;
  final ValueChanged<RuleKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Wrap(
      spacing: tokens.metrics.spacingXs,
      runSpacing: tokens.metrics.spacingXs,
      children: [
        for (final kind in kinds)
          SelectableButtonSemantics(
            label: ruleKindLabel(context.t, kind),
            selected: kind == selected,
            onTap: () => onSelected(kind),
            child:
                kind == selected
                    ? GlitchButton.primary(
                      label: ruleKindLabel(context.t, kind),
                      onPressed: () => onSelected(kind),
                    )
                    : GlitchButton.secondary(
                      label: ruleKindLabel(context.t, kind),
                      onPressed: () => onSelected(kind),
                    ),
          ),
      ],
    );
  }
}
