// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';

/// K3, «Nothing to connect»: a title, one line of what to do and the one way
/// to add a subscription. The shell mode is handed in; this widget never reads it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.mode,
    this.description,
    this.actionLabel,
    this.onAction,
    this.actionFocus,
    this.onActionKeyEvent,
    super.key,
  });

  static const textWidth = 300.0;

  final String title;
  final ShellMode mode;

  /// The line of what to do, and the one button; the television's empty
  /// provider (K33) is a title alone, with the head's Update beside it.
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A remote's D-pad: the button's node, and what the arrows do on it.
  final FocusNode? actionFocus;
  final KeyEventResult Function(KeyEvent event)? onActionKeyEvent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final mobile = !mode.isDesktop;
    final textStyle = TextStyle(color: tokens.colors.strongMuted);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: textWidth * metrics.scale),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            mobile ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
        spacing:
            mode == ShellMode.desktopAdvanced
                ? metrics.spacingMd
                : metrics.spacingLg,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingSm,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.typography.headline.merge(textStyle),
              ),
              if (description case final description?)
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: tokens.typography.body.merge(textStyle),
                ),
            ],
          ),
          if (actionLabel case final actionLabel?)
            Center(
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent:
                    onActionKeyEvent == null
                        ? null
                        : (_, event) => onActionKeyEvent!(event),
                child: GlitchButton.primary(
                  label: actionLabel,
                  block: mobile,
                  focusNode: actionFocus,
                  onPressed: onAction,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
