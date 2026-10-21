// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// The design colour-codes a toast by its left edge alone: `info` is drawn in
/// Figma, the other two follow the semantic accents.
enum GlitchToastType { info, warning, danger }

/// A message that names how much of the countdown is left, so the words and the
/// draining bar say the same thing.
typedef GlitchToastCountdown = String Function(int secondsRemaining);

/// One transient message. The design gives it a title, a message or both, an
/// accent stripe eight pixels wide down its left edge, a bar that drains as the
/// toast times out, and — in the `with-action` variant — a single text button
/// trailing that bar.
class GlitchToast extends StatelessWidget {
  const GlitchToast({
    required this.type,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.progress = 1,
    this.onDismiss,
    super.key,
  }) : assert(
         title != null || message != null,
         'a toast with neither a title nor a message has nothing to say',
       ),
       assert(
         onAction == null || actionLabel != null,
         'an action with no label is unreachable',
       );

  static const maxWidth = 380.0;
  static const accentWidth = 8.0;
  static const titleGap = 10.0;
  static const dismissBox = 12.0;
  static const dismissGlyph = 8.0;
  static const progressHeight = 2.0;
  static const actionPadding = 4.0;
  static const duration = Duration(seconds: 3);
  static const actionDuration = Duration(seconds: 5);

  /// Server names reach the toast straight from a subscription and carry no
  /// length limit of their own, so the card is bounded here or it grows over
  /// the whole window — it is an entry in the root overlay with no bottom.
  static const leadLines = 2;
  static const leadLinesAlone = 4;
  static const messageLines = 4;

  /// Fraction of the card's own width past which a swipe throws the toast out
  /// instead of springing it back, and the speed that does the same regardless
  /// of distance.
  static const swipeThreshold = 0.35;
  static const swipeFling = 700.0;
  static const swipeSettle = Duration(milliseconds: 200);

  /// Older toasts stay on screen behind the newest one, each a step smaller and
  /// peeking below the one in front. The ladder is measured from the design's
  /// `stack` variant, which draws exactly three.
  static const stackDepth = 3;
  static const stackScales = [1.0, 0.955, 0.9025];
  static const stackPeek = 11.0;

  final GlitchToastType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double progress;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = tokens.metrics.roundControl;

    final accent = switch (type) {
      GlitchToastType.info => colors.accentBlue,
      GlitchToastType.warning => colors.accentYellow,
      GlitchToastType.danger => colors.danger,
    };

    final lead = title ?? message!;
    final leadStyle =
        title != null
            ? tokens.typography.header5.copyWith(
              fontWeight: FontWeight.w400,
              color: colors.fg,
            )
            : tokens.typography.plainSmall.copyWith(color: colors.strongMuted);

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
              accentWidth * scale,
              scale,
              scale,
              scale,
            ),
            child: Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(radius - scale),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.all(tokens.metrics.spacingMd),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            lead,
                            maxLines:
                                message == null ? leadLinesAlone : leadLines,
                            overflow: TextOverflow.ellipsis,
                            style: leadStyle,
                          ),
                        ),
                        SizedBox(width: titleGap * scale),
                        _Dismiss(onTap: onDismiss),
                      ],
                    ),
                    if (title != null && message != null) ...[
                      SizedBox(height: tokens.metrics.spacingSm),
                      Text(
                        message!,
                        maxLines: messageLines,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.plainSmall.copyWith(
                          color: colors.strongMuted,
                        ),
                      ),
                    ],
                    SizedBox(height: tokens.metrics.spacingSm),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: progressHeight * scale,
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: progress.clamp(0, 1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.divider,
                                  borderRadius: BorderRadius.circular(radius),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (actionLabel != null) ...[
                          SizedBox(width: tokens.metrics.spacingLg),
                          _Action(label: actionLabel!, onTap: onAction),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dismiss extends StatelessWidget {
  const _Dismiss({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return SizedBox(
      width: GlitchToast.dismissBox * scale,
      height: GlitchToast.dismissBox * scale,
      child: InkResponse(
        onTap: onTap,
        radius: GlitchToast.dismissBox * scale,
        child: Icon(
          tokens.icons.close,
          size: tokens.metrics.icon(GlitchToast.dismissGlyph),
          color: tokens.colors.fg,
        ),
      ),
    );
  }
}

/// Figma binds this label to `brand-pink`, which is theme-invariant and turns
/// unreadable on the three light surfaces; `accent-pink` is the same colour in
/// dark and the legible one everywhere else.
class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = tokens.colors.accentPink;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: GlitchToast.actionPadding * tokens.metrics.scale,
        ),
        child: Text(
          label,
          softWrap: false,
          style: tokens.typography.plainSmall.copyWith(
            color: color,
            decoration: TextDecoration.underline,
            decorationColor: color,
          ),
        ),
      ),
    );
  }
}

/// Reaches the root overlay rather than the nearest `Scaffold`, so a dialog, a
/// sheet or a widget with no scaffold above it can all report the same way.
class GlitchToastMessenger {
  const GlitchToastMessenger._(this._host);

  final _ToastHost _host;

  static GlitchToastMessenger? maybeOf(BuildContext context) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return null;
    return GlitchToastMessenger._(_ToastHost.of(overlay));
  }

  /// [onAction] runs only when the user taps [actionLabel]: a toast that timed
  /// out or was swiped away leaves without it.
  ///
  /// [countdown] replaces [message] with one that follows the seconds left.
  void show({
    required GlitchToastType type,
    String? title,
    String? message,
    GlitchToastCountdown? countdown,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    assert(
      message == null || countdown == null,
      'a toast body is either fixed or counted down, not both',
    );

    _host.add(
      _ToastMessage(
        type: type,
        title: title,
        message: message,
        countdown: countdown,
        actionLabel: actionLabel,
        onAction: onAction,
        duration:
            duration ??
            (onAction == null
                ? GlitchToast.duration
                : GlitchToast.actionDuration),
      ),
    );
  }
}

class _ToastMessage {
  const _ToastMessage({
    required this.type,
    required this.title,
    required this.message,
    required this.countdown,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
  });

  final GlitchToastType type;
  final String? title;
  final String? message;
  final GlitchToastCountdown? countdown;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
}

final _hosts = Expando<_ToastHost>('glitch toasts');

class _ToastHost {
  _ToastHost._(this._overlay);

  static _ToastHost of(OverlayState overlay) =>
      _hosts[overlay] ??= _ToastHost._(overlay);

  final OverlayState _overlay;
  final ValueNotifier<List<_ToastMessage>> messages = ValueNotifier(const []);
  OverlayEntry? _entry;

  /// Trimmed here rather than where the layer draws it: a message the layer
  /// never builds has no card, so nothing counts it down and nothing dismisses
  /// it, and it would surface later with a full fresh countdown.
  void add(_ToastMessage message) {
    if (!_overlay.mounted) return;
    final queued = [...messages.value, message];
    messages.value =
        queued.length > GlitchToast.stackDepth
            ? queued.sublist(queued.length - GlitchToast.stackDepth)
            : queued;
    if (_entry != null) return;

    final entry = OverlayEntry(builder: (context) => _ToastLayer(host: this));
    _entry = entry;
    _overlay.insert(entry);
  }

  /// Removal has three sources — the countdown, the close button and a swipe —
  /// and `OverlayEntry` throws on the second `remove`, so both the message and
  /// the entry are dropped only while they are still there to drop.
  void dismiss(_ToastMessage message) {
    if (!messages.value.contains(message)) return;
    messages.value = [
      for (final entry in messages.value)
        if (entry != message) entry,
    ];
    if (messages.value.isNotEmpty) return;

    _entry
      ?..remove()
      ..dispose();
    _entry = null;
  }
}

class _ToastLayer extends StatelessWidget {
  const _ToastLayer({required this.host});

  final _ToastHost host;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return ValueListenableBuilder<List<_ToastMessage>>(
      valueListenable: host.messages,
      builder: (context, visible, _) {
        return Positioned(
          left: 0,
          right: 0,
          // The layer is an entry in the root overlay, above every route and
          // every `SafeArea` in one, so the status bar is only in the window's
          // own view padding — nothing here has consumed it.
          top: MediaQuery.viewPaddingOf(context).top + tokens.metrics.spacingMd,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingMd),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: GlitchToast.maxWidth * scale,
                ),
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    for (var index = 0; index < visible.length; index++)
                      _stacked(
                        message: visible[index],
                        depth: visible.length - 1 - index,
                        scale: scale,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stacked({
    required _ToastMessage message,
    required int depth,
    required double scale,
  }) {
    // The stack has no keys of its own, so its children reconcile by position.
    // A key on the card alone is not enough: when a toast leaves, the widget
    // occupying a slot changes and everything under it is rebuilt from
    // scratch, which restarts the countdown of a card that was already halfway
    // through. The key and a shape that does not vary with depth belong here.
    return IgnorePointer(
      key: ObjectKey(message),
      ignoring: depth != 0,
      child: Transform.translate(
        offset: Offset(0, GlitchToast.stackPeek * depth * scale),
        // Scaling about the edge the stack grows towards keeps the peek equal
        // to the offset whatever the card behind happens to be tall.
        child: Transform.scale(
          scale: GlitchToast.stackScales[depth],
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: double.infinity,
            child: _ToastCard(
              message: message,
              front: depth == 0,
              onDismiss: () => host.dismiss(message),
            ),
          ),
        ),
      ),
    );
  }
}

/// The countdown is an animation rather than a timer because the design draws
/// it: the bar and the moment the toast leaves are the same value, and two
/// clocks would eventually disagree about it.
///
/// `Dismissible` would supply the swipe, but it takes its child out of the tree
/// itself, and here the entry in the overlay owns that lifetime — so the throw
/// is driven from this state and removal stays with the host, once.
class _ToastCard extends StatefulWidget {
  const _ToastCard({
    required this.message,
    required this.front,
    required this.onDismiss,
  });

  final _ToastMessage message;

  /// Only the card in front counts down. A card behind it cannot be reached —
  /// the stack ignores pointers below the top — so letting it expire back there
  /// would retire an undo the user was never able to take.
  final bool front;

  final VoidCallback onDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with TickerProviderStateMixin {
  late final AnimationController _countdown;
  late final AnimationController _release;
  late final ValueNotifier<int> _remaining;
  Animation<double> _settling = const AlwaysStoppedAnimation(0);
  double _swipe = 0;
  bool _leaving = false;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _countdown = AnimationController(
      vsync: this,
      duration: widget.message.duration,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _dismiss();
    });
    _remaining = ValueNotifier(_secondsLeft);
    _countdown.addListener(() => _remaining.value = _secondsLeft);
    _release =
        AnimationController(vsync: this, duration: GlitchToast.swipeSettle)
          ..addListener(() => setState(() => _swipe = _settling.value))
          ..addStatusListener((status) {
            if (status != AnimationStatus.completed) return;
            if (_leaving) {
              _dismiss();
            } else if (widget.front) {
              _countdown.forward();
            }
          });
    if (widget.front) _countdown.forward();
  }

  @override
  void didUpdateWidget(covariant _ToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.front == oldWidget.front) return;
    if (widget.front) {
      _countdown.forward();
    } else {
      _countdown.stop();
    }
  }

  @override
  void dispose() {
    _release.dispose();
    _countdown.dispose();
    _remaining.dispose();
    super.dispose();
  }

  /// The final tick lands on zero one frame before the toast leaves, and "in 0
  /// seconds" is not what the user should be left reading.
  int get _secondsLeft {
    final left =
        widget.message.duration.inMicroseconds * (1 - _countdown.value);
    final seconds = (left / Duration.microsecondsPerSecond).ceil();
    return seconds < 1 ? 1 : seconds;
  }

  void _dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    widget.onDismiss();
  }

  void _runAction() {
    if (_dismissed) return;
    final action = widget.message.onAction!;
    _dismiss();
    action();
  }

  void _onDragStart(DragStartDetails details) {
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
    final countdown = widget.message.countdown;
    if (countdown == null) return _card(widget.message.message);

    return ValueListenableBuilder<int>(
      valueListenable: _remaining,
      builder: (context, remaining, _) => _card(countdown(remaining)),
    );
  }

  /// The bar drains a frame at a time while the words follow whole seconds, so
  /// the body is resolved outside the builder that runs per frame.
  Widget _card(String? body) {
    final message = widget.message;

    return FractionalTranslation(
      translation: Offset(_swipe, 0),
      child: Opacity(
        opacity: (1 - _swipe.abs()).clamp(0.0, 1.0),
        child: GestureDetector(
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: AnimatedBuilder(
            animation: _countdown,
            builder:
                (context, _) => GlitchToast(
                  type: message.type,
                  title: message.title,
                  message: body,
                  actionLabel: message.actionLabel,
                  onAction: message.onAction == null ? null : _runAction,
                  progress: 1 - _countdown.value,
                  onDismiss: _dismiss,
                ),
          ),
        ),
      ),
    );
  }
}
