// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show RenderParagraph, SliverMultiBoxAdaptorParentData;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart';

import '../format/notice_markup.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_colors.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_options_menu.dart';
import 'keyboard_focus.dart';
import 'link_address.dart';
import 'overlay_back.dart';
import 'tv_focus.dart';

/// A provider's notice text with the marks it understands drawn: italic in
/// Fira Sans Italic, bold as Fira Sans Medium in `fg`, and links as K30's
/// link, underlined in `accent-blue-fg`. Everything else is literal text.
///
/// A link opens through [onOpenLink], which the caller points at the warning.
/// Before it opens its whole address shows in a bubble (K48): on a touch screen
/// after a long press, with `surface3` behind the link, until the next touch;
/// on the desktop after the pointer rests 500 ms on it; and on the desktop and
/// the television while a link holds the focus, which is a stop of the Tab key
/// or the D-pad of its own, ringed round its lines.
class NoticeText extends StatefulWidget {
  const NoticeText(
    this.text, {
    required this.onOpenLink,
    this.color,
    super.key,
  });

  static const restDelay = Duration(milliseconds: 500);

  /// The link's underline, and under the pointer.
  static const underline = 1.0;
  static const hoverUnderline = 2.0;

  /// About how tall the bubble stands, for deciding whether it fits above a
  /// link; the real height is only known once it is laid out.
  static const bubbleReserve = 96.0;

  final String text;
  final void Function(String address) onOpenLink;

  /// The plain text's colour; null is `strong-muted`, a notice card's.
  final Color? color;

  @override
  State<NoticeText> createState() => _NoticeTextState();
}

enum _Reveal { longPress, rest, focus }

class _Link {
  _Link(this.address, this.start, this.end);

  final String address;
  final int start;
  final int end;
  final tap = TapGestureRecognizer();
  final focusNode = FocusNode(debugLabel: 'notice link');

  void dispose() {
    tap.dispose();
    focusNode.dispose();
  }
}

class _NoticeTextState extends State<NoticeText> {
  final _paragraph = GlobalKey();
  final _target = LayerLink();
  final _bubble = OverlayPortalController();

  var _links = <_Link>[];
  var _spans = <NoticeSpan>[];

  /// The link whose bubble shows, and why.
  int? _shown;
  _Reveal? _reveal;
  int? _hovered;
  Timer? _rest;

  /// The bubble of a long press stands until something takes it away.
  late final _back = OverlayBack(_hide);

  /// A touch that only removed the bubble must not also open the link.
  var _swallowTap = false;

  /// Where each link's lines lie in the paragraph, and the paragraph's own
  /// size and vertical screen position, measured after layout.
  var _boxes = <List<Rect>>[];
  Size? _paragraphSize;
  double? _paragraphTop;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(NoticeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _hide();
      _read();
    }
  }

  void _read() {
    for (final link in _links) {
      link.dispose();
    }
    _spans = parseNoticeMarkup(widget.text);
    _links = [];
    var offset = 0;
    for (final span in _spans) {
      final address = span.link;
      final end = offset + span.text.length;
      if (address != null) {
        if (_links.isNotEmpty &&
            _links.last.end == offset &&
            _links.last.address == address) {
          final last = _links.removeLast();
          _links.add(_Link(address, last.start, end));
          last.dispose();
        } else {
          _links.add(_Link(address, offset, end));
        }
      }
      offset = end;
    }
    for (var i = 0; i < _links.length; i++) {
      final index = i;
      final link = _links[i];
      link.tap.onTap = () => _open(index);
      link.focusNode.addListener(() => _onFocus(index));
    }
    _boxes = [for (final _ in _links) const []];
  }

  @override
  void dispose() {
    _rest?.cancel();
    _back.release();
    _stopWatchingTouches();
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  void _open(int index) {
    if (_swallowTap) {
      _swallowTap = false;
      return;
    }
    _hide();
    widget.onOpenLink(_links[index].address);
  }

  void _onFocus(int index) {
    if (_links[index].focusNode.hasFocus) {
      _show(index, _Reveal.focus);
    } else if (_shown == index && _reveal == _Reveal.focus) {
      _hide();
    }
  }

  void _show(int index, _Reveal reveal) {
    if (!mounted) return;
    _rest?.cancel();
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      _readLayout();
    }
    setState(() {
      _shown = index;
      _reveal = reveal;
    });
    _measure();
    if (!_bubble.isShowing) _bubble.show();
    if (reveal != _Reveal.longPress) return;
    _watchTouches();
    _back.hold(context);
  }

  void _hide({bool keepWatching = false}) {
    _rest?.cancel();
    _back.release();
    if (!keepWatching) _stopWatchingTouches();
    if (_bubble.isShowing) _bubble.hide();
    if (_shown != null && mounted) {
      setState(() {
        _shown = null;
        _reveal = null;
      });
    }
  }

  bool _watching = false;

  void _watchTouches() {
    if (_watching) return;
    _watching = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  void _stopWatchingTouches() {
    if (!_watching) return;
    _watching = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
  }

  /// The touch after a long press only takes the bubble away. The route stays
  /// until that touch ends, so its release clears the swallowed tap: a route
  /// removed at the press would leave the flag set for the next real tap.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _swallowTap = true;
      _hide(keepWatching: true);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      scheduleMicrotask(() {
        _swallowTap = false;
        if (_shown == null) _stopWatchingTouches();
      });
    }
  }

  /// A long press that began on a link's lines. The recogniser belongs to the
  /// paragraph, not to a span: a span's recogniser can only be a tap.
  void _longPress(Offset at) {
    final index = _boxes.indexWhere(
      (lines) => lines.any((line) => line.contains(at)),
    );
    if (index >= 0) _show(index, _Reveal.longPress);
  }

  /// Pointer enter and exit arrive while the mouse tracker updates its devices,
  /// which must not be asked to update again; the state changes after it.
  void _enter(int index) {
    if (!context.shellMode.isDesktopScope) return;
    scheduleMicrotask(() {
      if (!mounted) return;
      setState(() => _hovered = index);
      _rest?.cancel();
      _rest = Timer(NoticeText.restDelay, () => _show(index, _Reveal.rest));
    });
  }

  void _exit(int index) {
    scheduleMicrotask(() {
      if (!mounted) return;
      _rest?.cancel();
      if (_hovered == index) setState(() => _hovered = null);
      if (_shown == index && _reveal == _Reveal.rest) _hide();
    });
  }

  static bool _isLaidOutInViewport(RenderObject box) {
    if (!box.attached) return false;
    for (RenderObject? at = box; at != null; at = at.parent) {
      if (at.parentData case final SliverMultiBoxAdaptorParentData data) {
        if (data.layoutOffset == null) return false;
      }
    }
    return true;
  }

  /// Reads the paragraph's size, vertical screen position, and link boxes from
  /// the laid-out render tree. Returns true when any measured value changed.
  bool _readLayout() {
    final render = _paragraph.currentContext?.findRenderObject();
    if (!mounted ||
        render is! RenderParagraph ||
        !render.hasSize ||
        !_isLaidOutInViewport(render)) {
      return false;
    }
    final size = render.size;
    final top = render.localToGlobal(Offset.zero).dy;
    final measured = [
      for (final link in _links)
        [
          for (final box in render.getBoxesForSelection(
            TextSelection(baseOffset: link.start, extentOffset: link.end),
            boxHeightStyle: BoxHeightStyle.max,
          ))
            box.toRect(),
        ],
    ];
    if (size == _paragraphSize &&
        top == _paragraphTop &&
        _sameBoxes(measured, _boxes)) {
      return false;
    }
    _paragraphSize = size;
    _paragraphTop = top;
    _boxes = measured;
    return true;
  }

  /// Takes the paragraph's size, position, and each link's lines off the
  /// laid-out paragraph, once a frame has.
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_readLayout() && mounted) setState(() {});
    });
  }

  static bool _sameBoxes(List<List<Rect>> a, List<List<Rect>> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].length != b[i].length) return false;
      for (var j = 0; j < a[i].length; j++) {
        if (a[i][j] != b[i][j]) return false;
      }
    }
    return true;
  }

  TextSpan _spanOf(
    NoticeSpan span,
    TextStyle base,
    GlitchColors colors,
    int? linkIndex,
  ) {
    var style = base;
    if (span.bold) {
      style = style.copyWith(fontWeight: FontWeight.w500, color: colors.fg);
    }
    if (span.italic) style = style.copyWith(fontStyle: FontStyle.italic);

    if (linkIndex == null) return TextSpan(text: span.text, style: style);

    final link = _links[linkIndex];
    // K48 offsets the underline by 3; Flutter's TextDecoration has no offset,
    // so it is drawn at the font's own distance.
    final hovered = _hovered == linkIndex;
    return TextSpan(
      text: span.text,
      style: style.copyWith(
        color: colors.accentBlueFg,
        decoration: TextDecoration.underline,
        decorationColor: colors.accentBlueFg,
        decorationThickness:
            hovered ? NoticeText.hoverUnderline : NoticeText.underline,
      ),
      recognizer: link.tap,
      mouseCursor: SystemMouseCursors.click,
      onEnter: (_) => _enter(linkIndex),
      onExit: (_) => _exit(linkIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final mode = context.shellMode;
    final base = tokens.typography.body.copyWith(
      color: widget.color ?? colors.strongMuted,
    );

    var offset = 0;
    final children = <InlineSpan>[];
    for (final span in _spans) {
      final index = span.link == null ? null : _linkAt(offset);
      children.add(_spanOf(span, base, colors, index));
      offset += span.text.length;
    }
    _measure();

    final paragraph = CompositedTransformTarget(
      link: _target,
      child: GestureDetector(
        onLongPressStart: (details) => _longPress(details.localPosition),
        child: RichText(
          key: _paragraph,
          text: TextSpan(style: base, children: children),
          textScaler: MediaQuery.textScalerOf(context),
        ),
      ),
    );

    return OverlayPortal(
      controller: _bubble,
      overlayChildBuilder: _buildBubble,
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          // The press's backing sits under the text, on each line of the link.
          if (_shown != null && _reveal == _Reveal.longPress)
            for (final rect in _boxes[_shown!])
              Positioned.fromRect(
                rect: rect,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface3,
                    borderRadius: BorderRadius.circular(metrics.roundXs),
                  ),
                ),
              ),
          paragraph,
          if (mode.isDesktopScope)
            for (var i = 0; i < _links.length; i++) _focusStop(i, metrics),
        ],
      ),
    );
  }

  int _linkAt(int offset) =>
      _links.indexWhere((link) => offset >= link.start && offset < link.end);

  /// A link's stop for Tab or the D-pad: a node over its lines, with the ring
  /// round each of them while it holds the focus. Enter and OK open the link.
  /// Mounted from the first build so a lazy walk landing on the card sees its
  /// links before the paragraph's lines are measured after the frame.
  Widget _focusStop(int index, GlitchMetrics metrics) {
    final lines = _boxes[index];
    final bounds =
        lines.isEmpty
            ? Rect.zero
            : lines.reduce((a, b) => a.expandToInclude(b));
    final reach = GlitchFocusRing.reach(metrics);

    return Positioned.fromRect(
      rect: bounds,
      child: Focus(
        focusNode: _links[index].focusNode,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (isTvSelect(event) ||
              event.logicalKey == LogicalKeyboardKey.space) {
            _open(index);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Builder(
          builder: (context) {
            final held = Focus.of(context).hasFocus;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (held)
                  for (final line in lines)
                    Positioned.fromRect(
                      rect: line.shift(-bounds.topLeft).inflate(reach),
                      child: IgnorePointer(
                        child: GlitchFocusRing(radius: metrics.roundXs),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBubble(BuildContext context) {
    final index = _shown;
    final size = _paragraphSize;
    final paragraphTop = _paragraphTop;
    if (index == null || size == null || paragraphTop == null) {
      return const SizedBox.shrink();
    }
    final lines = _boxes[index];
    if (lines.isEmpty) return const SizedBox.shrink();

    final gap = context.tokens.metrics.spacingXs;
    // Over the link where a finger does not cover it; under it where there is
    // no room above, near the top of the area, and on the desktop and the
    // television, as a hint stands.
    final above =
        !context.shellMode.isDesktopScope &&
        paragraphTop +
                lines.first.top -
                gap -
                NoticeText.bubbleReserve * context.tokens.metrics.scale >=
            MediaQuery.viewPaddingOf(context).top;
    final first = lines.first;
    final last = lines.last;

    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _target,
        showWhenUnlinked: false,
        targetAnchor: above ? Alignment.topLeft : Alignment.bottomLeft,
        followerAnchor: above ? Alignment.bottomLeft : Alignment.topLeft,
        offset:
            above
                ? Offset(0, first.top - gap)
                : Offset(0, last.bottom - size.height + gap),
        child: IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration:
                MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : GlitchMenuAnchor.appearDuration,
            curve: Curves.easeOut,
            builder:
                (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
            child: Material(
              type: MaterialType.transparency,
              child: SizedBox(
                width: size.width,
                child: LinkAddressBubble(
                  link: LinkAddress.of(_links[index].address),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
