// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../layout/container_regions.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';

/// K3, «Nothing to connect»: a title, one line of what to do and the one way
/// to add a subscription. The shell mode is handed in; this widget never reads it.
/// Under an open drawer the simple desktop hides the button and keeps its room,
/// so the home does not shift; an open drawer is a fact of the containers'
/// host, not of the shell mode.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    required this.mode,
    super.key,
  });

  static const textWidth = 300.0;

  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback? onAction;
  final ShellMode mode;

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
              Text(
                description,
                textAlign: TextAlign.center,
                style: tokens.typography.body.merge(textStyle),
              ),
            ],
          ),
          _HiddenUnderDrawer(
            hidesUnderDrawer: mode == ShellMode.desktopSimple,
            child: Center(
              child: GlitchButton.primary(
                label: actionLabel,
                block: mobile,
                onPressed: onAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HiddenUnderDrawer extends StatelessWidget {
  const _HiddenUnderDrawer({
    required this.hidesUnderDrawer,
    required this.child,
  });

  final bool hidesUnderDrawer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!hidesUnderDrawer) return child;

    return ContainerOpenBuilder(
      kind: ContainerKind.drawer,
      builder:
          (context, open) => Visibility(
            visible: !open,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: child,
          ),
    );
  }
}
