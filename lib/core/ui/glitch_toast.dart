// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';

/// F8 colour-codes a toast by its ring and its left edge, in three kinds and no
/// others: a success is `accent-green`, something that needs attention
/// `accent-yellow`, an error `danger`. A copy is no kind: the button that
/// copied says so itself (F1 «copied»).
enum GlitchToastType { success, warning, error }

/// One transient message with an accent stripe eight pixels wide down its left
/// edge and a bar along its bottom that drains as the toast times out.
///
/// On the phone it fills its column: the text in the label role wraps in full up
/// to [maxLines], then ends in «…», with the dense × on its first line and the
/// optional F1 secondary compact action under it. It is at least 48 tall
/// (`--control` + 8), so a short message with no action stays 48 and one with an
/// action is 86. On the desktop it is one line of 40 that hugs its text from
/// [minWidth], the action and the × at the right.
///
/// The text is the [message] where there is one, since it says more than a
/// title does, and the [title] otherwise: two lines of text have no place in
/// one toast.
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
  static const minWidth = 328.0;
  static const accentWidth = 8.0;
  static const progressHeight = 2.0;
  static const duration = Duration(seconds: 3);
  static const actionDuration = Duration(seconds: 5);

  /// Fraction of the card's own width past which a swipe throws the toast out
  /// instead of springing it back, and the speed that does the same regardless
  /// of distance.
  static const swipeThreshold = 0.35;
  static const swipeFling = 700.0;
  static const swipeSettle = Duration(milliseconds: 200);

  /// The phone's text limit, which is 146 tall with no action and 186 with one:
  /// under a quarter of the phone's height (F8, `TOAST_LINES`).
  static const maxLines = 6;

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

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final desktop = metrics.density == GlitchDensity.desktop;

    final accent = switch (type) {
      GlitchToastType.success => colors.accentGreenFg,
      GlitchToastType.warning => colors.warningMark,
      GlitchToastType.error => colors.danger,
    };

    final text = Text(
      message ?? title!,
      maxLines: desktop ? 1 : maxLines,
      softWrap: !desktop,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.label.copyWith(color: colors.fg),
    );
    final action = switch (actionLabel) {
      final label? => GlitchButton.secondary(
        label: label,
        onPressed: onAction,
        size: GlitchButtonSize.compact,
      ),
      null => null,
    };
    final dismiss = GlitchButton.dismiss(
      icon: tokens.icons.close,
      semanticLabel: context.t.accessibility.close,
      onPressed: onDismiss,
    );

    final insetStart = metrics.spacingSm - scale;
    final insetEnd = metrics.spacingXs - scale;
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
    if (desktop) {
      // One line: the text takes what is left and pushes the action and the ×
      // to the right edge. The toast is as wide as its text but never under
      // [minWidth], which `IntrinsicWidth` allows for a row whose text is
      // flexible.
      final row = Row(
        spacing: metrics.spacingXs,
        children: [Expanded(child: text), if (action != null) action, dismiss],
      );
      content = SizedBox(
        height: metrics.toast - 2 * scale,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: insetStart,
                end: insetEnd,
              ),
              child: Align(
                widthFactor: 1,
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth:
                        (minWidth - accentWidth - 1) * scale -
                        insetStart -
                        insetEnd,
                  ),
                  child: IntrinsicWidth(child: row),
                ),
              ),
            ),
            timer,
          ],
        ),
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
      minWidth: desktop ? (minWidth - accentWidth - 1) * scale : 0,
      child: content,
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
    final colors = context.tokens.colors;
    final accent = switch (type) {
      GlitchToastType.success => colors.accentGreenFg,
      GlitchToastType.warning => colors.warningMark,
      GlitchToastType.error => colors.danger,
    };
    return _ToastFrame(accent: accent, minWidth: 0, child: const SizedBox());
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
  const GlitchToastMessenger._(this._host);

  final _ToastHost _host;

  static GlitchToastMessenger? maybeOf(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_ToastScope>();
    return scope == null ? null : GlitchToastMessenger._(scope.host);
  }

  /// [onAction] runs only when the user taps [actionLabel]: a toast that timed
  /// out or was swiped away leaves without it.
  void show({
    required GlitchToastType type,
    String? title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    _host.add(
      _ToastMessage(
        type: type,
        title: title,
        message: message,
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
    required this.actionLabel,
    required this.onAction,
    required this.duration,
  });

  final GlitchToastType type;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
}

class _ToastHost {
  final ValueNotifier<List<_ToastMessage>> messages = ValueNotifier(const []);
  bool _disposed = false;

  /// Trimmed here rather than where the layer draws it: a message the layer
  /// never builds has no card, so nothing counts it down and nothing dismisses
  /// it, and it would surface later with a full fresh countdown.
  void add(_ToastMessage message) {
    if (_disposed) return;
    final queued = [...messages.value, message];
    messages.value =
        queued.length > GlitchToast.stackDepth
            ? queued.sublist(queued.length - GlitchToast.stackDepth)
            : queued;
  }

  /// Removal has three sources — the countdown, the close button and a swipe —
  /// so a message is dropped only while it is still there to drop.
  void dismiss(_ToastMessage message) {
    if (_disposed || !messages.value.contains(message)) return;
    messages.value = [
      for (final entry in messages.value)
        if (entry != message) entry,
    ];
  }

  void dispose() {
    _disposed = true;
    messages.dispose();
  }
}

class _ToastScope extends InheritedWidget {
  const _ToastScope({required this.host, required super.child});

  final _ToastHost host;

  @override
  bool updateShouldNotify(_ToastScope oldWidget) => false;
}

/// The one place toasts are drawn: above the app's `Navigator`, so no route
/// pushed later — a sheet, a drawer, a dialog — can cover one (F9). Wrap what
/// `MaterialApp.builder` hands over in it.
class GlitchToastLayer extends StatefulWidget {
  const GlitchToastLayer({required this.child, super.key});

  final Widget child;

  @override
  State<GlitchToastLayer> createState() => _GlitchToastLayerState();
}

class _GlitchToastLayerState extends State<GlitchToastLayer> {
  final _host = _ToastHost();

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ToastScope(
      host: _host,
      child: Stack(
        fit: StackFit.passthrough,
        children: [widget.child, _ToastLayer(host: _host)],
      ),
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
    final desktop = tokens.metrics.density == GlitchDensity.desktop;

    return ValueListenableBuilder<List<_ToastMessage>>(
      valueListenable: host.messages,
      builder: (context, visible, _) {
        if (visible.isEmpty) return const SizedBox.shrink();

        return Positioned(
          left: 0,
          right: 0,
          // The layer sits above every route and every `SafeArea` in one, so
          // the status bar is only in the window's own view padding — nothing
          // here has consumed it.
          top: MediaQuery.viewPaddingOf(context).top + tokens.metrics.spacingMd,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingMd),
            child: Center(
              child: ConstrainedBox(
                // The phone's toast is the column; the desktop's hugs its text up
                // to a cap.
                constraints:
                    desktop
                        ? BoxConstraints(maxWidth: GlitchToast.maxWidth * scale)
                        : const BoxConstraints(),
                // The stack hangs from the newest toast, whatever its height: the
                // older ones fill the box it makes.
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    for (var index = 0; index < visible.length; index++)
                      _stacked(
                        message: visible[index],
                        depth: visible.length - 1 - index,
                        scale: scale,
                        desktop: desktop,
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
          child: peeking(GlitchToastBehind(type: message.type)),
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

/// The countdown is an animation rather than a timer because the design draws
/// it: the bar and the moment the toast leaves are the same value, and two
/// clocks would eventually disagree about it.
///
/// `Dismissible` would supply the swipe, but it takes its child out of the tree
/// itself, and here the host owns that lifetime — so the throw is driven from
/// this state and removal stays with the host, once.
class _ToastCard extends StatefulWidget {
  const _ToastCard({required this.message, required this.onDismiss});

  /// Only the card in front is a card: those behind it are drawn as bare
  /// shapes, so one cannot expire back there and retire an undo the user was
  /// never able to take.
  final _ToastMessage message;

  final VoidCallback onDismiss;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with TickerProviderStateMixin {
  late final AnimationController _countdown;
  late final AnimationController _release;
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
    _release =
        AnimationController(vsync: this, duration: GlitchToast.swipeSettle)
          ..addListener(() => setState(() => _swipe = _settling.value))
          ..addStatusListener((status) {
            if (status != AnimationStatus.completed) return;
            if (_leaving) {
              _dismiss();
            } else {
              _countdown.forward();
            }
          });
    _countdown.forward();
  }

  @override
  void dispose() {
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
                  message: message.message,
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
