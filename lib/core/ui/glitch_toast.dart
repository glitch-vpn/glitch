// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;

import '../../i18n/translations.g.dart';
import '../format/notice_markup.dart';
import '../layout/shell_mode.dart';
import '../layout/tv_layout.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'external_input_hold.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';
import 'toast_in_front.dart';
import 'tv_focus.dart';

/// F8 colour-codes a toast by its ring and its left edge, in four kinds and no
/// others: a success is `accent-green`, news that asks for nothing
/// `accent-blue`, something that needs attention `accent-yellow`, an error
/// `danger-fg`. A copy is no kind: the button that copied says so itself (F1
/// «copied»).
enum GlitchToastType {
  success,
  info,
  warning,
  error;

  Color _accent(GlitchColors colors) => switch (this) {
    success => colors.accentGreenFg,
    info => colors.accentBlueFg,
    warning => colors.warningMark,
    error => colors.dangerFg,
  };
}

/// One transient message with an accent stripe eight pixels wide down its left
/// edge and a bar along its bottom that drains as the toast times out.
///
/// On the phone it fills its column: the text in the label role wraps in full up
/// to [maxLines], then ends in «…», with the dense × on its first line and the
/// optional F1 secondary compact action under it. It is at least 48 tall
/// (`--control` + 8), so a short message with no action stays 48 and one with an
/// action is 86. On the desktop it hugs its text from [minWidth] to
/// [desktopMaxWidth] and past that wraps by words up to [maxLines]: 40 for one
/// line and 20 more for each further one, the action and the × at the right on
/// the text block's centre line.
///
/// The text is the [message] where there is one, since it says more than a
/// title does, and the [title] otherwise: two lines of text have no place in
/// one toast.
///
/// [GlitchToast.remote] is F8's toast on a television: the desktop's toast up to
/// [televisionMaxWidth] with no ×. One with an action holds the D-pad and has
/// no timer bar, since it leaves only when OK presses the action or Back
/// dismisses it; one without runs the timer. [actionFocusNode] is the node the
/// ring follows. [textKey] marks the text, so its laid-out lines can be counted.
class GlitchToast extends StatelessWidget {
  const GlitchToast({
    required this.type,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.progress = 1,
    this.onDismiss,
    this.textKey,
    super.key,
  }) : remote = false,
       actionFocusNode = null,
       body = null,
       onTap = null,
       icon = null,
       iconColor = null,
       assert(
         title != null || message != null,
         'a toast with neither a title nor a message has nothing to say',
       ),
       assert(
         onAction == null || actionLabel != null,
         'an action with no label is unreachable',
       );

  const GlitchToast.remote({
    required this.type,
    this.actionLabel,
    this.onAction,
    this.actionFocusNode,
    this.title,
    this.message,
    this.progress = 1,
    this.textKey,
    super.key,
  }) : onDismiss = null,
       body = null,
       onTap = null,
       icon = null,
       iconColor = null,
       remote = true,
       assert(
         title != null || message != null,
         'a toast with neither a title nor a message has nothing to say',
       ),
       assert(
         onAction == null || actionLabel != null,
         'an action with no label is unreachable',
       ),
       assert(
         onAction == null || actionFocusNode != null,
         'a remote toast that takes an action needs its focus node',
       );

  /// K46's push toast for a notice that arrives while the app is on screen: the
  /// [title] in `label` over the provider's [body], read for its marks
  /// (bold and italic stay, a link is its text; empty, no line) and ending in an ellipsis after
  /// [pushedMessageLines]. Pressing it runs [onTap]. [icon] is the kind's glyph
  /// where the notice is the app's own; an announcement has none, and
  /// [iconColor] is `muted-fg` unless the kind says otherwise. [remote] is the
  /// television's: no close button, no tap and no action. [actionLabel] is the
  /// notice's action (Renew), a compact secondary under the text.
  const GlitchToast.pushed({
    required this.type,
    required String this.title,
    required List<NoticeSpan> this.body,
    this.icon,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.progress = 1,
    this.onDismiss,
    this.onTap,
    this.textKey,
    this.remote = false,
    super.key,
  }) : message = null,
       actionFocusNode = null,
       assert(
         !remote || (onDismiss == null && onTap == null && onAction == null),
         'a remote toast is reached by no pointer, close button or action',
       ),
       assert(
         onAction == null || actionLabel != null,
         'an action with no label is unreachable',
       );

  /// The lines a laid-out text takes, as the toast counts them for its timeout.
  @visibleForTesting
  static int laidOutLines(RenderParagraph paragraph) {
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
      locale: paragraph.locale,
      strutStyle: paragraph.strutStyle,
    )..layout(maxWidth: paragraph.size.width);
    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines.clamp(1, maxLines);
  }

  static const minWidth = 328.0;

  /// The widest a toast hugs its text before it wraps, on the desktop (F8,
  /// `TOAST_MAX_WIDTH.desktop`).
  static const desktopMaxWidth = 512.0;

  /// The same cap on the television (F8, `TOAST_MAX_WIDTH.tv`).
  static const televisionMaxWidth = 420.0;

  /// How wide the phone's toast is on a tablet, centred (K36).
  static const tabletWidth = 358.0;
  static const accentWidth = 8.0;
  static const progressHeight = 2.0;
  static const duration = Duration(seconds: 3);
  static const actionDuration = Duration(seconds: 5);

  /// What each line after the first adds to a toast's time on the desktop and
  /// the television; the phone keeps [duration] and [actionDuration].
  static const lineDuration = Duration(seconds: 2);

  static Duration timeout({required bool staysLonger, required int lines}) =>
      (staysLonger ? actionDuration : duration) + lineDuration * (lines - 1);

  /// Fraction of the card's own width past which a swipe throws the toast out
  /// instead of springing it back, and the speed that does the same regardless
  /// of distance.
  static const swipeThreshold = 0.35;
  static const swipeFling = 700.0;
  static const swipeSettle = Duration(milliseconds: 200);

  /// The phone's text limit, which is 146 tall with no action and 186 with one:
  /// under a quarter of the phone's height (F8, `TOAST_LINES`).
  static const maxLines = 6;

  /// Where the app's own toasts start, down from the window's top: under the
  /// window header on the desktop (F8). On a phone the layer sits above every
  /// route, so the [statusBar] is only in the window's own view padding, and
  /// the toast stands under that.
  static double _topIn(BuildContext context, {required double statusBar}) {
    final metrics = context.tokens.metrics;
    return (metrics.isDesktopScope ? metrics.windowHeader : statusBar) +
        metrics.spacingMd;
  }

  /// How far down the window a press can meet a toast: one of [maxLines] with
  /// an action, which stands under the text on the phone. The older cards that
  /// peek out under it take no press.
  static double lowestFoot(BuildContext context) {
    final tokens = context.tokens;
    final label = tokens.typography.label;
    final line =
        MediaQuery.textScalerOf(context).scale(label.fontSize!) * label.height!;
    final statusBar = MediaQueryData.fromView(View.of(context)).viewPadding.top;
    return _topIn(context, statusBar: statusBar) +
        maxLines * line +
        2 * tokens.metrics.spacingSm +
        2 * tokens.metrics.scale +
        (tokens.metrics.isDesktopScope
            ? 0
            : tokens.metrics.spacingXs +
                heightHoldingLine(
                  context,
                  tokens.typography.labelS,
                  minimum: tokens.metrics.controlCompact,
                  clearance: tokens.metrics.spacing2xs,
                ));
  }

  /// The widest a push toast hugs its text on the desktop (K46's
  /// `PUSH_TOAST_MAX`).
  static const pushedMaxWidth = 400.0;
  static const pushedGlyph = 16.0;

  /// The lines of a push toast's message before the ellipsis.
  static const pushedMessageLines = 2;

  /// Older toasts stay on screen behind the newest one, each a step smaller and
  /// peeking below the one in front (F8's phone stack, which draws exactly
  /// three).
  static const stackDepth = 3;
  static const stackScales = [1.0, 0.95, 0.9];
  static const stackPeek = 8.0;

  final GlitchToastType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double progress;
  final VoidCallback? onDismiss;
  final bool remote;
  final FocusNode? actionFocusNode;
  final GlobalKey? textKey;

  /// Runs when the toast's body is pressed: the close button keeps its own.
  final VoidCallback? onTap;

  /// What a push toast says, with the provider's marks; null on any other.
  final List<NoticeSpan>? body;
  final IconData? icon;
  final Color? iconColor;

  bool get pushed => body != null;

  /// The notice's text as spans: bold in `fg`, italic slanted, a link as its
  /// text alone, since the toast cannot warn before it opens.
  static List<InlineSpan> _markedSpans(
    GlitchColors colors,
    List<NoticeSpan> spans,
  ) {
    return [
      for (final span in spans)
        TextSpan(
          text: span.text,
          style: TextStyle(
            fontWeight: span.bold ? FontWeight.w500 : null,
            color: span.bold ? colors.fg : null,
            fontStyle: span.italic ? FontStyle.italic : null,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final desktopScope = metrics.isDesktopScope || remote;
    final remotePush = remote && pushed;

    final accent = type._accent(colors);

    final actionButton = switch (actionLabel) {
      final label? => GlitchButton.secondary(
        label: label,
        onPressed: onAction,
        size: GlitchButtonSize.compact,
        focusNode: actionFocusNode,
      ),
      null => null,
    };
    final text =
        pushed
            ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: remotePush ? metrics.spacingXs : 0,
              children: [
                Row(
                  spacing: metrics.spacingXs,
                  children: [
                    if (icon != null)
                      GlyphSlot(
                        icon: icon!,
                        size: pushedGlyph,
                        color: iconColor ?? colors.mutedFg,
                      ),
                    Expanded(
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.label.copyWith(
                          color: colors.fg,
                        ),
                      ),
                    ),
                  ],
                ),
                if (body!.isNotEmpty)
                  Text.rich(
                    key: textKey,
                    TextSpan(children: _markedSpans(colors, body!)),
                    maxLines: pushedMessageLines,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.strongMuted,
                    ),
                  ),
                if (actionButton != null)
                  Padding(
                    padding: EdgeInsets.only(top: metrics.spacingXs),
                    child: actionButton,
                  ),
              ],
            )
            : Text(
              key: textKey,
              message ?? title!,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.label.copyWith(color: colors.fg),
            );
    // A push toast keeps its action under its text; the others at the end.
    final action = pushed ? null : actionButton;
    final dismiss = GlitchButton.dismiss(
      icon: tokens.icons.close,
      semanticLabel: context.t.accessibility.close,
      onPressed: onDismiss,
    );

    final insetStart =
        remotePush ? metrics.spacingSm : metrics.spacingSm - scale;
    // A remote toast has no ×, so its padding is the same at both ends.
    final insetEnd =
        remotePush
            ? metrics.spacingSm
            : (remote ? metrics.spacingSm : metrics.spacingXs) - scale;
    final timer = PositionedDirectional(
      start: 0,
      end: 0,
      bottom: 0,
      height: progressHeight * scale,
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: progress.clamp(0, 1),
        child: ColoredBox(color: colors.divider),
      ),
    );

    final Widget content;
    if (desktopScope) {
      // The text takes what is left of the row and wraps past the cap, which
      // `IntrinsicWidth` allows for a row whose text is flexible. The action
      // and the × stand on the text block's centre line and add no height.
      final row = Row(
        spacing: metrics.spacingXs,
        children: [
          Expanded(
            child: Padding(
              padding:
                  remotePush
                      ? EdgeInsets.only(
                        top: metrics.spacingSm,
                        bottom: metrics.spacingSm + progressHeight * scale,
                      )
                      : EdgeInsets.symmetric(vertical: metrics.spacingXs),
              child: text,
            ),
          ),
          if (action != null) action,
          if (!remote) dismiss,
        ],
      );
      final frameWidth = (accentWidth + 1) * scale;
      final maxOuter = switch ((remote, pushed)) {
        (true, true) => pushedMaxWidth,
        (true, false) => televisionMaxWidth,
        _ => desktopMaxWidth,
      };
      content = Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(insetStart, 0, insetEnd, 0),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: metrics.toast - 2 * scale,
                  minWidth:
                      minWidth * scale - frameWidth - insetStart - insetEnd,
                  maxWidth:
                      maxOuter * scale - frameWidth - insetStart - insetEnd,
                ),
                child: IntrinsicWidth(child: row),
              ),
            ),
          ),
          // A toast on the television that holds the D-pad leaves by OK or
          // Back, so it has no bar.
          if (!remote || onAction == null) timer,
        ],
      );
    } else {
      // The text wraps in full up to [maxLines], the action stands under it, and
      // the × sits on the first line, in the 32 slot of an icon-btn centred on
      // it. A one-line toast with no action keeps the control's 48.
      content = Stack(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: metrics.toast - 2 * scale),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                insetStart,
                metrics.spacingSm,
                insetEnd + metrics.iconButtonDense + metrics.spacingXs,
                metrics.spacingSm,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spacingXs,
                  children: [text, if (action != null) action],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: metrics.spacingSm - (metrics.iconButton - 20 * scale) / 2,
            end: insetEnd - (metrics.iconButton - metrics.iconButtonDense) / 2,
            child: dismiss,
          ),
          timer,
        ],
      );
    }

    return _ToastFrame(
      accent: accent,
      minWidth: desktopScope ? (minWidth - accentWidth - 1) * scale : 0,
      child:
          onTap == null
              ? remotePush
                  ? Semantics(liveRegion: true, child: content)
                  : content
              : MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: content,
                ),
              ),
    );
  }
}

/// A toast behind the newest: its shape and its colour, cut to the height of the
/// one in front, with its content hidden.
class GlitchToastBehind extends StatelessWidget {
  const GlitchToastBehind({required this.type, super.key});

  final GlitchToastType type;

  @override
  Widget build(BuildContext context) {
    return _ToastFrame(
      accent: type._accent(context.tokens.colors),
      minWidth: 0,
      child: const SizedBox(),
    );
  }
}

class _ToastFrame extends StatelessWidget {
  const _ToastFrame({
    required this.accent,
    required this.minWidth,
    required this.child,
  });

  final Color accent;
  final double minWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    // F8 rounds the toast like a control, not like a card.
    final radius = metrics.roundControl;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [tokens.effects.toast],
      ),
      // Flutter refuses a rounded border whose sides differ, so the accent is
      // the box the surface sits inside rather than a border on it.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: accent,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              GlitchToast.accentWidth * scale,
              scale,
              scale,
              scale,
            ),
            child: Material(
              color: tokens.colors.surface,
              borderRadius: BorderRadius.circular(radius - scale),
              clipBehavior: Clip.antiAlias,
              // The stripe and the ring are outside this box.
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: minWidth),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reaches the toast layer above the app's `Navigator` rather than the nearest
/// `Scaffold`, so a dialog, a sheet or a widget with no scaffold above it can
/// all report the same way, and a toast stays above a container pushed after
/// it.
class GlitchToastMessenger {
  const GlitchToastMessenger._(this._host, {required this.onTelevision});

  final _ToastHost _host;

  /// On a television every toast is F8's `remote`, at the foot of the safe
  /// area; one with an action takes the D-pad and stays until OK or Back.
  final bool onTelevision;

  static GlitchToastMessenger? maybeOf(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_ToastScope>();
    if (scope == null) return null;
    return GlitchToastMessenger._(
      scope.host,
      onTelevision: context.tokens.metrics.density == GlitchDensity.television,
    );
  }

  /// An action toast calls [onAction] when pressed and [onDiscard] if it
  /// leaves the stack without a press. On a television a toast
  /// with no action waits for the D-pad and any update reports ahead of it.
  /// One with an action has no timeout. A null
  /// [duration] is [GlitchToast.timeout] of the toast's laid-out lines on the
  /// desktop and the television, and the phone's 3 s or 5 s. [topic] names what
  /// the toast is about, for [dismissTopic].
  ///
  /// [fromOutside] is for a question another app or a page can raise at any
  /// moment. Its action takes no press until one meant for what stood there has
  /// passed. Of one [topic] a single one stands: raised again with the same words
  /// while it is in front, it keeps its place and starts its time over, with the
  /// new [onAction].
  void show({
    required GlitchToastType type,
    String? title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onDiscard,
    Duration? duration,
    String? topic,
    bool fromOutside = false,
  }) {
    _host.add(
      _ToastMessage(
        actionHold: fromOutside ? ExternalInputHold(() {}) : null,
        content: ToastContent(
          type: type,
          title: title,
          message: message,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        onDiscard: onDiscard,
        remote: onTelevision,
        duration: duration,
        topic: topic,
      ),
    );
  }

  /// Takes away every toast raised with [topic], those behind the newest too.
  void dismissTopic(String topic) => _host.dismissTopic(topic);

  /// A report keeps its place and countdown when a topic leaves it.
  void showReport<T>(
    Iterable<T> items, {
    required String? Function(T) topicOf,
    required ToastContent Function(List<T>) describe,
  }) {
    final remaining = items.toList();
    if (remaining.isEmpty) return;
    final topics = remaining.map(topicOf).nonNulls.toSet();
    for (final topic in topics) {
      dismissTopic(topic);
    }
    _host.add(
      _ToastMessage(
        content: describe(remaining),
        remote: onTelevision,
        topics: topics,
        without: (topic) {
          remaining.removeWhere((item) => topicOf(item) == topic);
          return remaining.isEmpty ? null : describe(remaining);
        },
      ),
    );
  }
}

class ToastContent {
  const ToastContent({
    required this.type,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.body,
    this.icon,
    this.iconColor,
  });

  final GlitchToastType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;
  final List<NoticeSpan>? body;
  final IconData? icon;
  final Color? iconColor;

  void show(BuildContext context) {
    final messenger = GlitchToastMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger._host.add(
      _ToastMessage(content: this, remote: messenger.onTelevision),
    );
  }
}

class _ToastMessage {
  _ToastMessage({
    required this.content,
    required this.remote,
    this.duration,
    this.onDiscard,
    this.topic,
    this.topics = const {},
    this.without,
    this.actionHold,
  });

  ToastContent content;
  final String? topic;
  final Set<String> topics;
  final ToastContent? Function(String)? without;
  final bool remote;
  final Duration? duration;
  VoidCallback? onDiscard;

  /// Keeps the action from a press meant for what stood where the toast came.
  final ExternalInputHold? actionHold;

  /// Set by the card that counts the toast down.
  VoidCallback? startOver;

  bool get takesAction => !(actionHold?.held ?? false);

  /// Whether [next] asks the same question again.
  bool isAskedAgainBy(_ToastMessage next) =>
      actionHold != null &&
      next.actionHold != null &&
      next.topic == topic &&
      next.content.message == content.message;

  void discard() {
    actionHold?.dispose();
    onDiscard?.call();
  }

  VoidCallback takeAction() {
    onDiscard = null;
    return content.onAction!;
  }

  /// Fraction of the countdown already spent. The card writes it when a newer
  /// toast replaces it with the shape behind, and the next card starts there.
  double spent = 0;

  bool get pushed => content.body != null;

  /// An action toast and a push toast stay as long as an action toast does.
  bool get staysLonger => holdsDPad || pushed;

  /// An action toast on the television holds the D-pad until it is answered.
  bool get holdsDPad => content.onAction != null && !pushed;
}

class _ToastHost {
  final ValueNotifier<List<_ToastMessage>> messages = ValueNotifier(const []);
  bool _disposed = false;

  final _waiting = <_ToastMessage>[];

  void add(_ToastMessage message) {
    if (_disposed) return message.discard();
    final front = messages.value.lastOrNull;
    if (front != null && front.isAskedAgainBy(message)) {
      message.discard();
      front.content = message.content;
      front.startOver?.call();
      return;
    }
    if (message.actionHold case final hold?) {
      if (message.topic case final topic?) dismissTopic(topic);
      hold
        ..start()
        ..transitionEnded();
    }
    final showing = remote;
    if (message.remote && showing != null) {
      // Keep each update report until it has had the television's one slot.
      if (message.holdsDPad) {
        if (showing.topics.isNotEmpty) _waiting.insert(0, showing);
        _waiting.removeWhere((entry) => entry.topics.isEmpty);
      } else if (showing.holdsDPad || showing.topics.isNotEmpty) {
        if (message.topics.isEmpty) {
          _waiting.removeWhere((entry) => entry.topics.isEmpty);
        }
        _waiting.add(message);
        return;
      }
    }
    _show(message);
  }

  /// Trimmed here rather than where the layer draws it: a message the layer
  /// never builds has no card, so nothing counts it down and nothing dismisses
  /// it, and it would surface later with a full fresh countdown.
  void _show(_ToastMessage message) {
    final previous = messages.value;
    final queued = [
      for (final entry in messages.value)
        // One remote toast stands at a time: the next replaces it.
        if (!(message.remote && entry.remote)) entry,
      message,
    ];
    messages.value =
        queued.length > GlitchToast.stackDepth
            ? queued.sublist(queued.length - GlitchToast.stackDepth)
            : queued;
    for (final entry in previous) {
      if (!messages.value.contains(entry)) entry.discard();
    }
  }

  _ToastMessage? get remote =>
      messages.value.where((entry) => entry.remote).firstOrNull;

  /// Removal has three sources — the countdown, the close button and a swipe —
  /// so a message is dropped only while it is still there to drop.
  void dismiss(_ToastMessage message) {
    if (_disposed || !messages.value.contains(message)) return;
    messages.value = [
      for (final entry in messages.value)
        if (entry != message) entry,
    ];
    message.discard();
    if (message.remote && _waiting.isNotEmpty) _show(_waiting.removeAt(0));
  }

  void dismissTopic(String topic) {
    for (final message in [...messages.value, ..._waiting]) {
      if (message.topics.contains(topic)) {
        message.topics.remove(topic);
        final remaining = message.without!(topic);
        if (remaining != null) {
          message.content = remaining;
          if (messages.value.contains(message)) {
            messages.value = [...messages.value];
          }
          continue;
        }
      } else if (message.topic != topic) {
        continue;
      }
      if (!_waiting.remove(message)) dismiss(message);
    }
  }

  void dispose() {
    _disposed = true;
    for (final message in messages.value) {
      message.actionHold?.dispose();
      if (message.onDiscard case final release?) scheduleMicrotask(release);
    }
    messages.dispose();
  }
}

class _ToastScope extends InheritedWidget {
  const _ToastScope({required this.host, required super.child});

  final _ToastHost host;

  @override
  bool updateShouldNotify(_ToastScope oldWidget) => false;
}

/// Owns the toasts and answers the remote's Back for them. It stands above
/// `MaterialApp`, so it is asked before the app's navigator when Back is
/// pressed: a TV toast that holds the D-pad, one with an action, closes before
/// the route under it can pop. A toast with no action leaves by itself and Back
/// pops the route.
class GlitchToastHost extends StatefulWidget {
  const GlitchToastHost({required this.child, super.key});

  final Widget child;

  @override
  State<GlitchToastHost> createState() => _GlitchToastHostState();
}

class _GlitchToastHostState extends State<GlitchToastHost>
    with WidgetsBindingObserver {
  final _host = _ToastHost();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _host.dispose();
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    final holding = _host.remote;
    if (holding == null || !holding.holdsDPad) return false;
    _host.dismiss(holding);
    return true;
  }

  @override
  Widget build(BuildContext context) =>
      _ToastScope(host: _host, child: widget.child);
}

/// The one place toasts are drawn: above the app's `Navigator`, so no route
/// pushed later — a sheet, a drawer, a dialog — can cover one (F9). Wrap what
/// `MaterialApp.builder` hands over in it, under a [GlitchToastHost].
class GlitchToastLayer extends StatelessWidget {
  const GlitchToastLayer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_ToastScope>();
    assert(scope != null, 'a GlitchToastHost is above the toast layer');

    return Stack(
      fit: StackFit.passthrough,
      children: [child, _ToastLayer(host: scope!.host)],
    );
  }
}

class _ToastLayer extends StatelessWidget {
  const _ToastLayer({required this.host});

  final _ToastHost host;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final desktopScope = tokens.metrics.isDesktopScope;

    return ValueListenableBuilder<List<_ToastMessage>>(
      valueListenable: host.messages,
      builder: (context, messages, _) {
        if (messages.isEmpty) return const SizedBox.shrink();
        // On the desktop a push toast stands under the bell, not where the
        // app's toasts do.
        final pushed = [
          for (final message in messages)
            if (!message.remote && message.pushed && desktopScope) message,
        ];
        final visible = [
          for (final message in messages)
            if (!message.remote && !pushed.contains(message)) message,
        ];
        final remote = host.remote;

        return Positioned.fill(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (visible.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: GlitchToast._topIn(
                    context,
                    statusBar: MediaQuery.viewPaddingOf(context).top,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.metrics.spacingMd,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        // The phone's toast is the column, which the tablet's
                        // keeps as wide; the desktop's hugs its text up to a cap.
                        constraints:
                            desktopScope
                                ? BoxConstraints(
                                  maxWidth: GlitchToast.desktopMaxWidth * scale,
                                )
                                : context.shellMode == ShellMode.tablet
                                ? BoxConstraints(
                                  maxWidth: GlitchToast.tabletWidth * scale,
                                )
                                : const BoxConstraints(),
                        // The stack hangs from the newest toast, whatever its
                        // height: the older ones fill the box it makes.
                        child: Stack(
                          alignment: Alignment.topCenter,
                          clipBehavior: Clip.none,
                          children: [
                            for (var index = 0; index < visible.length; index++)
                              _stacked(
                                message: visible[index],
                                depth: visible.length - 1 - index,
                                scale: scale,
                                desktop: desktopScope,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (pushed.isNotEmpty)
                PositionedDirectional(
                  top: tokens.metrics.windowHeader + tokens.metrics.spacingMd,
                  end: tokens.metrics.spacingMd,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: GlitchToast.pushedMaxWidth * scale,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: tokens.metrics.spacingXs,
                      children: [
                        for (final message in pushed)
                          _ToastCard(
                            key: ObjectKey(message),
                            message: message,
                            onDismiss: () => host.dismiss(message),
                          ),
                      ],
                    ),
                  ),
                ),
              if (remote != null)
                // K32's grid: at the foot of the title-safe area, on the main
                // column's start edge, under the rows that raised it.
                PositionedDirectional(
                  start: TvLayout.safeHorizontal + TvLayout.mainStart * scale,
                  end: TvLayout.safeHorizontal,
                  bottom: TvLayout.safeVertical,
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: switch (remote.holdsDPad) {
                      true => _RemoteToastCard(
                        key: ObjectKey(remote),
                        message: remote,
                        onDismiss: () => host.dismiss(remote),
                      ),
                      false => _ToastCard(
                        key: ObjectKey(remote),
                        message: remote,
                        onDismiss: () => host.dismiss(remote),
                      ),
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _stacked({
    required _ToastMessage message,
    required int depth,
    required double scale,
    required bool desktop,
  }) {
    // The stack has no keys of its own, so its children reconcile by position.
    // A key on the card alone is not enough: when a toast leaves, the widget
    // occupying a slot changes and everything under it is rebuilt from
    // scratch, which restarts the countdown of a card that was already halfway
    // through. The key belongs here.
    final key = ObjectKey(message);
    // Scaling about the edge the stack grows towards keeps the peek equal to
    // the offset whatever height the newest card happens to be.
    Widget peeking(Widget child) => Transform.translate(
      offset: Offset(0, GlitchToast.stackPeek * depth * scale),
      child: Transform.scale(
        scale: GlitchToast.stackScales[depth],
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    );

    if (depth != 0) {
      return Positioned.fill(
        key: key,
        child: IgnorePointer(
          child: peeking(GlitchToastBehind(type: message.content.type)),
        ),
      );
    }
    return SizedBox(
      key: key,
      width: desktop ? null : double.infinity,
      child: _ToastCard(
        message: message,
        onDismiss: () => host.dismiss(message),
      ),
    );
  }
}

/// F8's `remote` toast: its action takes the D-pad as soon as it is drawn, the
/// arrows stay inside it, and it leaves only through OK on the action or
/// through the host, which closes it on Back. When it goes, its node goes with
/// it and the focus falls back to what held it before.
class _RemoteToastCard extends StatefulWidget {
  const _RemoteToastCard({
    required this.message,
    required this.onDismiss,
    super.key,
  });

  final _ToastMessage message;
  final VoidCallback onDismiss;

  @override
  State<_RemoteToastCard> createState() => _RemoteToastCardState();
}

class _RemoteToastCardState extends State<_RemoteToastCard> {
  final _action = FocusNode(debugLabel: 'toast action');
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    // Not `autofocus`: a scope that already holds focus, the page under the
    // toast, would keep it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _action.requestFocus();
    });
  }

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  void _runAction() {
    if (_dismissed || !widget.message.takesAction) return;
    _dismissed = true;
    final action = widget.message.takeAction();
    widget.onDismiss();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message.content;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent:
          (_, event) =>
              tvDirectionOf(event) == null
                  ? KeyEventResult.ignored
                  : KeyEventResult.handled,
      child: GlitchToast.remote(
        type: message.type,
        title: message.title,
        message: message.message,
        actionLabel: message.actionLabel!,
        onAction: _runAction,
        actionFocusNode: _action,
      ),
    );
  }
}

/// The countdown is an animation rather than a timer because the design draws
/// it: the bar and the moment the toast leaves are the same value, and two
/// clocks would eventually disagree about it.
///
/// `Dismissible` would supply the swipe, but it takes its child out of the tree
/// itself, and here the host owns that lifetime — so the throw is driven from
/// this state and removal stays with the host, once.
class _ToastCard extends StatefulWidget {
  const _ToastCard({required this.message, required this.onDismiss, super.key});

  /// Only the card in front is a card: those behind it are drawn as bare
  /// shapes, so one cannot expire back there and retire an undo the user was
  /// never able to take.
  final _ToastMessage message;

  final VoidCallback onDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with TickerProviderStateMixin {
  final _textKey = GlobalKey();
  late final AnimationController _countdown;
  late final AnimationController _release;
  Animation<double> _settling = const AlwaysStoppedAnimation(0);
  double _swipe = 0;
  bool _leaving = false;
  bool _dismissed = false;

  /// A drag, or the pointer resting on a push toast, holds the countdown
  /// wherever the window is.
  bool _gestureHoldsClock = false;
  ValueListenable<bool>? _windowInFront;

  @override
  void initState() {
    super.initState();
    final message = widget.message;
    message.startOver = _startOver;
    _countdown =
        AnimationController(
            vsync: this,
            // A timer, not motion: reduced motion must not cut the time it shows.
            animationBehavior: AnimationBehavior.preserve,
            duration:
                message.duration ??
                GlitchToast.timeout(staysLonger: message.staysLonger, lines: 1),
          )
          ..value = message.spent
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _dismiss();
          });
    _release =
        AnimationController(vsync: this, duration: GlitchToast.swipeSettle)
          ..addListener(() => setState(() => _swipe = _settling.value))
          ..addStatusListener((status) {
            if (status != AnimationStatus.completed) return;
            _gestureHoldsClock = false;
            if (_leaving) {
              _dismiss();
            } else {
              _runCountdown();
            }
          });
    if (message.duration == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _stretchToLines());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final front = ToastInFront.listenableOf(context);
    if (!identical(front, _windowInFront)) {
      _windowInFront?.removeListener(_onFront);
      _windowInFront = front;
      front.addListener(_onFront);
    }
    _runCountdown();
  }

  /// The notifier fires in the same turn the window leaves the front, before
  /// a frame, so the countdown stops with its value where it is.
  void _onFront() {
    if (!mounted) return;
    _runCountdown();
  }

  void _startOver() {
    _countdown
      ..stop()
      ..value = 0;
    _runCountdown();
  }

  /// The bar moves only while [ToastInFront] says the window is in front.
  /// Stopping keeps the value, and the next run continues for the time still
  /// left.
  void _runCountdown() {
    final inFront = _windowInFront!.value;
    if (!inFront) {
      if (_countdown.isAnimating) _countdown.stop();
      return;
    }
    if (_dismissed ||
        _leaving ||
        _gestureHoldsClock ||
        _countdown.isCompleted) {
      return;
    }
    if (!_countdown.isAnimating) _countdown.forward();
  }

  /// On the desktop and the television the time grows with the lines the text
  /// laid out in, which only the first frame knows. A card that has not spent
  /// any of its time starts from a full bar; one that has keeps that fraction.
  /// The phone keeps its own time.
  void _stretchToLines() {
    if (!mounted || _dismissed) return;
    if (!(context.tokens.metrics.isDesktopScope || widget.message.remote)) {
      return;
    }
    final lines = _laidOutLines();
    if (lines == null) return;
    // A running simulation keeps the duration it started with. Stopping and
    // running again builds the time still left from the lines just measured.
    _countdown
      ..stop()
      ..duration = GlitchToast.timeout(
        staysLonger: widget.message.staysLonger,
        lines:
            widget.message.remote && widget.message.pushed
                ? lines.clamp(1, GlitchToast.pushedMessageLines)
                : lines,
      );
    // A card rebuilt behind a newer toast already holds the time it spent.
    if (widget.message.spent == 0) _countdown.value = 0;
    _runCountdown();
  }

  int? _laidOutLines() {
    RenderParagraph? find(RenderObject? node) {
      if (node is RenderParagraph) return node;
      RenderParagraph? found;
      node?.visitChildren((child) => found ??= find(child));
      return found;
    }

    final paragraph = find(_textKey.currentContext?.findRenderObject());
    if (paragraph == null || !paragraph.hasSize) return null;
    return GlitchToast.laidOutLines(paragraph);
  }

  @override
  void dispose() {
    widget.message
      ..spent = _countdown.value
      ..startOver = null;
    _windowInFront?.removeListener(_onFront);
    _release.dispose();
    _countdown.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    widget.onDismiss();
  }

  void _runAction() {
    if (_dismissed || !widget.message.takesAction) return;
    final action = widget.message.takeAction();
    _dismiss();
    action();
  }

  void _resume() {
    _gestureHoldsClock = false;
    _runCountdown();
  }

  void _runTap() {
    if (_dismissed) return;
    final tap = widget.message.content.onTap!;
    _dismiss();
    tap();
  }

  void _onDragStart(DragStartDetails details) {
    _gestureHoldsClock = true;
    _countdown.stop();
    _release.stop();
    _leaving = false;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final width = context.size?.width ?? 0;
    if (width <= 0) return;
    setState(() {
      _swipe = (_swipe + details.delta.dx / width).clamp(-1.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final flung =
        velocity.abs() > GlitchToast.swipeFling && velocity.sign == _swipe.sign;
    _leaving = flung || _swipe.abs() > GlitchToast.swipeThreshold;

    _settling = _release.drive(
      Tween<double>(
        begin: _swipe,
        end: _leaving ? _swipe.sign : 0,
      ).chain(CurveTween(curve: Curves.easeOut)),
    );
    _release.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message.content;
    final remote = widget.message.remote;

    return FractionalTranslation(
      translation: Offset(_swipe, 0),
      child: Opacity(
        opacity: (1 - _swipe.abs()).clamp(0.0, 1.0),
        child: MouseRegion(
          // The timer of a push toast stands while the pointer is on it.
          onEnter:
              message.body != null
                  ? (_) {
                    _gestureHoldsClock = true;
                    _countdown.stop();
                  }
                  : null,
          onExit: message.body != null ? (_) => _resume() : null,
          child: GestureDetector(
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            child: AnimatedBuilder(
              animation: _countdown,
              builder: (context, _) {
                final progress = 1 - _countdown.value;
                if (message.body != null) {
                  return GlitchToast.pushed(
                    type: message.type,
                    title: message.title!,
                    body: message.body!,
                    icon: message.icon,
                    iconColor: message.iconColor,
                    actionLabel: remote ? null : message.actionLabel,
                    onAction:
                        remote || message.onAction == null ? null : _runAction,
                    progress: progress,
                    remote: remote,
                    onDismiss: remote ? null : _dismiss,
                    onTap: remote ? null : _runTap,
                    textKey: _textKey,
                  );
                }
                if (remote) {
                  return GlitchToast.remote(
                    type: message.type,
                    title: message.title,
                    message: message.message,
                    progress: progress,
                    textKey: _textKey,
                  );
                }
                return GlitchToast(
                  type: message.type,
                  title: message.title,
                  message: message.message,
                  actionLabel: message.actionLabel,
                  onAction: message.onAction == null ? null : _runAction,
                  progress: progress,
                  onDismiss: _dismiss,
                  textKey: _textKey,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
