// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'tv_focus.dart';

/// Why Home does not do what it is for, in the words it draws, and the one way
/// on from there. Whoever knows the cause makes it; how it is drawn is
/// [CauseNotice]'s, or the Home's own.
@immutable
class CauseWords {
  const CauseWords({required this.title, this.action});

  final String title;

  /// Null where nothing the person does here helps, or where Connect does.
  final CauseAction? action;
}

@immutable
class CauseAction {
  const CauseAction({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;
}

/// The cause's headline, whole on as many lines as it takes.
class CauseTitle extends StatelessWidget {
  const CauseTitle(this.title, {this.centred = false, super.key});

  final String title;
  final bool centred;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      title,
      textAlign: centred ? TextAlign.center : TextAlign.start,
      style: tokens.typography.headline.copyWith(color: tokens.colors.fg),
    );
  }
}

/// The cause's one button.
class CauseButton extends StatelessWidget {
  const CauseButton(
    this.action, {
    this.size = GlitchButtonSize.regular,
    this.block = false,
    this.focusNode,
    this.onKeyEvent,
    super.key,
  });

  final CauseAction action;
  final GlitchButtonSize size;
  final bool block;

  /// A remote's D-pad: the button's node, and what the arrows do on it.
  final FocusNode? focusNode;
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) => TvKeyRelay(
    onKeyEvent: onKeyEvent,
    child: GlitchButton.primary(
      label: action.label,
      size: size,
      block: block,
      loading: action.loading,
      focusNode: focusNode,
      onPressed: action.onPressed,
    ),
  );
}

/// A cause, centred under the connection's [state], in the place of the server's
/// name (K9). A screen reader hears the state and the cause as one, once.
class CauseNotice extends StatelessWidget {
  const CauseNotice(this.words, {required this.state, this.gap, super.key});

  final CauseWords words;
  final Widget state;

  /// Between the [state] and the title; `spacing-xs` where left out.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingSm,
      children: [
        CauseAnnouncement(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: gap ?? metrics.spacingXs,
            children: [state, CauseTitle(words.title, centred: true)],
          ),
        ),
        if (words.action case final action?) CauseButton(action),
      ],
    );
  }
}

/// The state and its cause as one thing a screen reader says when it changes.
class CauseAnnouncement extends StatelessWidget {
  const CauseAnnouncement({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MergeSemantics(child: Semantics(liveRegion: true, child: child));
}
