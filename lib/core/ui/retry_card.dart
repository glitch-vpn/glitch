// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'no_servers_card.dart';

/// The design draws no failure state for a list that will not load, so this is
/// the empty card's own box and chrome with its three actions replaced by one
/// retry — a failure reads as part of the product rather than as a dead screen.
class RetryCard extends StatelessWidget {
  const RetryCard({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: BoxConstraints(minHeight: NoServersCard.height * scale),
        decoration: BoxDecoration(
          color: tokens.colors.surface,
          borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          border: Border.all(color: tokens.colors.border, width: scale),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingXl,
          vertical: tokens.metrics.spacingLg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: tokens.typography.headline.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
            SizedBox(height: tokens.metrics.spacingLg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(color: tokens.colors.fg),
            ),
            SizedBox(height: tokens.metrics.spacingLg),
            GlitchButton.primary(
              label: actionLabel,
              icon: tokens.icons.refresh,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
