// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';

/// K21's pushed screen: a 56 `surface` header with ← and the title, over
/// [body], which fills the rest and brings its own scrolling.
class GlitchPushedScreen extends StatelessWidget {
  const GlitchPushedScreen({
    required this.title,
    required this.onBack,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final Widget body;

  /// The screen's own F1 icon-btns at the right edge, 16 apart so their 48 hit
  /// areas meet.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: tokens.colors.surface,
            child: SizedBox(
              height: 56 * metrics.scale,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    GlitchButton.icon(
                      icon: tokens.icons.collapse,
                      semanticLabel: context.t.accessibility.back,
                      onPressed: onBack,
                    ),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.title.copyWith(
                          color: tokens.colors.fg,
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: metrics.spacingMd,
                        children: actions,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
