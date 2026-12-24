// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'tv_focus.dart';

/// Why Home does not do what it is for, in the words it draws, and the one way
/// on from there. Whoever knows the cause makes it; how it is drawn is
/// [CauseNotice]'s, or the Home's own.
@immutable
class CauseWords {
  const CauseWords({required this.title, this.detail, this.action});

  final String title;

  /// A second, quieter line: what the title is about, never what it means.
  final String? detail;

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

/// A cause, centred. Under the connection's [state] (K9) it takes the place of
/// the server's name; with no [state] it is the whole of what Home has to say
/// (K3), in the empty state's measure. A screen reader hears the state and the
/// cause as one, once.
class CauseNotice extends StatelessWidget {
  const CauseNotice(
    this.words, {
    required this.mode,
    this.state,
    this.gap,
    super.key,
  });

  static const textWidth = 300.0;

  final CauseWords words;
  final ShellMode mode;
  final Widget? state;

  /// Between the [state] and the title; `spacing-xs` where left out.
  final double? gap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final state = this.state;
    final whole = state == null;
    final block = whole && !mode.isWide;
    final notice = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          block ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
      spacing: switch (mode) {
        _ when !whole => metrics.spacingSm,
        ShellMode.desktopAdvanced => metrics.spacingMd,
        _ => metrics.spacingLg,
      },
      children: [
        CauseAnnouncement(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: whole ? metrics.spacingSm : gap ?? metrics.spacingXs,
            children: [
              if (state != null) state,
              CauseTitle(words.title, centred: true),
              if (words.detail case final detail?)
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: (whole
                          ? tokens.typography.body
                          : tokens.typography.bodyS)
                      .copyWith(color: tokens.colors.strongMuted),
                ),
            ],
          ),
        ),
        if (words.action case final action?) CauseButton(action, block: block),
      ],
    );
    if (!whole) return notice;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: textWidth * metrics.scale),
      child: notice,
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
