// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/row_order_move.dart';
import 'provider_list_place.dart';

/// Where a line of a list stands: from [top], [height] tall, with [covered] of
/// the view's top taken over it by the head of its group.
typedef ListedPlace = ({double top, double height, double covered});

/// The servers listed in a scroll, and where each stands.
abstract interface class ListedRows {
  /// The height the list is drawn at.
  double get drawnExtent;

  /// The offset at which this list shows what [before] showed first at
  /// [offset] of a view [viewport] high, in the same place. Where that is gone
  /// the next line that is not stands for it, or the last one above where none
  /// is left below; where all are gone, [offset] is kept. Where its provider's
  /// servers have a new order ([keepsOrder]), the one that has its place among
  /// them stands for it.
  ///
  /// [headsHold] says that the head of the group in view stays over its rows, so
  /// that a row behind it is not in sight.
  double offsetFrom(
    covariant ListedRows before,
    double offset, {
    required double viewport,
    required bool headsHold,
  });

  /// Whether the lines that are in [before] too stand in the order they have
  /// there.
  bool keepsOrderOf(covariant ListedRows before);

  /// Where the line whose widget has [key] stands, or null where none has.
  ListedPlace? placeOf(Key key, {required bool headsHold});
}

/// The offset that has a row where it was against what covers it. [under] is
/// where the row's start meets the foot of that, and [runBefore] how far it had
/// run past there; the two scales are what the rows' and the heads' heights
/// changed by.
double placeUnderHead(
  double under, {
  required double runBefore,
  required double rowScale,
  required double headScale,
}) => under + runBefore * (runBefore < 0 ? headScale : rowScale);

/// What stays over the servers of Home with Play while they scroll on the
/// phone (K42): the connection's state, and the provider's block, which is its
/// head, its search and the countries.
enum HeldHead {
  stateAndProvider,
  providerAlone,
  nothing;

  bool get holdsState => this == stateAndProvider;
  bool get holdsProvider => this != nothing;
}

/// The page's room, of which [HeldPageHead] chooses what stays.
@immutable
class HeadRoom {
  const HeadRoom({
    required this.underBoth,
    required this.underProvider,
    required this.sizes,
    required this.keyboard,
  });

  const HeadRoom._none()
    : underBoth = 0,
      underProvider = 0,
      sizes = 0,
      keyboard = _noKeyboard;

  static double _noKeyboard() => 0;

  /// The room four servers need under the state and the provider's block, and
  /// three under the block alone, with the countries and the bar.
  final double underBoth;
  final double underProvider;

  /// What the rows are sized by: the text, the interface and the language.
  final Object sizes;

  /// What the keyboard takes of the page now. It is not less room.
  final ValueGetter<double> keyboard;

  HeldHead heldOver(
    double room, {
    required double state,
    required double block,
  }) {
    if (room >= state + block + underBoth) return HeldHead.stateAndProvider;
    return room >= block + underProvider
        ? HeldHead.providerAlone
        : HeldHead.nothing;
  }
}

/// The parts of the head, in the order they are drawn over one another.
enum HeadPart { state, block, strip, auto }

/// The head of the phone's page as the first sliver of its scroll: the state,
/// the provider's block, Auto and the countries, of which some stay over the
/// servers.
///
/// It chooses what stays by the room left for the servers: the state and the
/// block over four or more, the block alone over three, and otherwise nothing.
/// At the top of the list every choice looks the same. Away from it the choice
/// is made again only for another room, size or provider.
///
/// It also keeps the list's place, in the layout that would have moved it: the
/// server first in sight stays through a change of the choice, of what stays
/// and of the servers themselves. The one with the keyboard's focus stays
/// instead where it would leave the window.
class HeldPageHead
    extends SlottedMultiChildRenderObjectWidget<HeadPart, RenderBox> {
  const HeldPageHead({
    required Widget this.state,
    required Widget this.block,
    required Widget this.auto,
    required this.strip,
    required this.room,
    required this.provider,
    required this.query,
    required this.rows,
    required this.foot,
    required this.edge,
    required this.onChanged,
    this.place,
    super.key,
  }) : headsHold = false;

  /// The first sliver of a list whose head is outside its scroll. Nothing of it
  /// is drawn: it keeps the list's place, under the head of the group in view.
  const HeldPageHead.outside({
    required this.provider,
    required this.query,
    required this.rows,
    required this.foot,
    this.onChanged,
    this.place,
    super.key,
  }) : state = null,
       block = null,
       auto = null,
       strip = null,
       room = const HeadRoom._none(),
       edge = BorderSide.none,
       headsHold = true;

  final Widget? state;
  final Widget? block;
  final Widget? auto;

  /// Null where there is one country to list, or a search.
  final Widget? strip;
  final HeadRoom room;

  /// The open provider and the search in it: another one starts its list from
  /// the top.
  final Object provider;
  final String query;

  /// The servers listed under the head, or null where none are.
  final ListedRows? rows;

  /// See [ListedRows.offsetFrom].
  final bool headsHold;

  /// What the page keeps clear under the servers, after [listed] of a scroll
  /// [viewport] high.
  final double Function(double listed, double viewport) foot;

  /// The line along the foot of what stays, once a server has run under it.
  final BorderSide edge;

  /// Told during layout that the head, what of it is in sight or the servers
  /// under it have changed.
  final VoidCallback? onChanged;

  /// Where the list is noted to stand, which one drawn in its place starts from.
  final ProviderListPlace? place;

  @override
  Iterable<HeadPart> get slots => HeadPart.values;

  @override
  Widget? childForSlot(HeadPart slot) => switch (slot) {
    HeadPart.state => state,
    HeadPart.block => block,
    HeadPart.auto => auto,
    HeadPart.strip => strip,
  };

  @override
  RenderHeldPageHead createRenderObject(BuildContext context) =>
      RenderHeldPageHead._(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderHeldPageHead renderObject,
  ) => renderObject._head = this;
}

/// The head as a layout left it.
@immutable
class _Laid {
  const _Laid({
    required this.held,
    required this.leading,
    required this.heldExtent,
    required this.room,
    required this.width,
    required this.viewport,
    required this.head,
  });

  final HeldHead held;
  final double leading;
  final double heldExtent;
  final double room;
  final double width;

  /// The page's height as it is, with a keyboard over it.
  final double viewport;
  final HeldPageHead head;
}

class RenderHeldPageHead extends RenderSliver
    with
        SlottedContainerRenderObjectMixin<HeadPart, RenderBox>,
        RenderSliverHelpers
    implements RowPlaceKeeper {
  RenderHeldPageHead._(this._widget);

  HeldPageHead _widget;
  set _head(HeldPageHead value) {
    _widget = value;
    markNeedsLayout();
  }

  _Laid? _laid;

  /// The parts in sight.
  List<HeadPart> _inSight = const [];

  /// What scrolls away before the first server is under what stays.
  double get leading => _laid?.leading ?? 0;

  /// Where what stays ends while the list is at its top, or 0 where nothing
  /// does.
  double get restingFoot =>
      _laid?.held.holdsProvider ?? false
          ? _extentOf(HeadPart.strip) > 0
              ? _total
              : _extentOf(HeadPart.state) + _extentOf(HeadPart.block)
          : 0;

  double _extentOf(HeadPart part) => childForSlot(part)?.size.height ?? 0;

  double get _total =>
      HeadPart.values.fold(0, (sum, part) => sum + _extentOf(part));

  bool _isHeld(HeadPart part) => switch (part) {
    HeadPart.state => _laid!.held.holdsState,
    HeadPart.block || HeadPart.strip => _laid!.held.holdsProvider,
    HeadPart.auto => false,
  };

  /// Where [part] stands in the scroll.
  double _start(HeadPart part) => switch (part) {
    HeadPart.state => 0,
    HeadPart.block => _extentOf(HeadPart.state),
    HeadPart.auto => _extentOf(HeadPart.state) + _extentOf(HeadPart.block),
    HeadPart.strip =>
      _extentOf(HeadPart.state) +
          _extentOf(HeadPart.block) +
          _extentOf(HeadPart.auto),
  };

  /// Where [part] is drawn, under the page's top.
  double _top(HeadPart part) {
    final top = _start(part) - constraints.scrollOffset;
    if (!_isHeld(part)) return top;
    final state = _laid!.held.holdsState ? _extentOf(HeadPart.state) : 0.0;
    return math.max(top, switch (part) {
      HeadPart.state || HeadPart.auto => 0,
      HeadPart.block => state,
      HeadPart.strip => state + _extentOf(HeadPart.block),
    });
  }

  /// Whether anything of [part] is in sight.
  bool _shows(HeadPart part) {
    if (_isHeld(part)) return true;
    final foot =
        part == HeadPart.auto && _isHeld(HeadPart.block)
            ? _laid!.heldExtent - _extentOf(HeadPart.strip)
            : 0;
    return _top(part) + _extentOf(part) > foot;
  }

  bool isInSight(HeadPart part) => _inSight.contains(part);

  List<HeadPart> get inSight => _inSight;

  /// How much of the page's top stays over the servers.
  double get heldExtent => _laid?.heldExtent ?? 0;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  @override
  void performLayout() {
    for (final child in children) {
      child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    }

    final before = _laid;
    final now = _choose(before);
    _laid = now;
    if (before == null ||
        before.leading != now.leading ||
        before.heldExtent != now.heldExtent ||
        before.held != now.held ||
        // The list's end moves with it, and the list off its end.
        before.viewport != now.viewport ||
        !identical(before.head.rows, now.head.rows)) {
      now.head.onChanged?.call();
    }
    final place =
        before == null
            ? _placeOnOpening(now)
            : _keepFocusInSight(before, now, _place(before, now));
    final correction = place - constraints.scrollOffset;
    if (correction.abs() > precisionErrorTolerance) {
      geometry = SliverGeometry(scrollOffsetCorrection: correction);
      return;
    }
    now.head.place?.show(
      now.head.rows,
      provider: now.head.provider,
      query: now.head.query,
      run: constraints.scrollOffset - now.leading,
    );

    final inSight = [
      for (final part in HeadPart.values)
        if (childForSlot(part) != null && _shows(part)) part,
    ];
    if (!listEquals(inSight, _inSight)) {
      markNeedsSemanticsUpdate();
      now.head.onChanged?.call();
      _inSight = inSight;
    }

    final total = _total;
    final left = math.max(0.0, total - constraints.scrollOffset);
    final painted = math.min(
      math.max(left, now.heldExtent),
      constraints.remainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: total,
      paintExtent: painted,
      layoutExtent: math.min(left, painted),
      maxPaintExtent: total,
      maxScrollObstructionExtent: now.heldExtent,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: total),
      hasVisualOverflow: total > 0,
    );
  }

  _Laid _choose(_Laid? before) {
    final head = _widget;
    final state = _extentOf(HeadPart.state);
    final block = _extentOf(HeadPart.block);
    final strip = _extentOf(HeadPart.strip);
    final width = constraints.crossAxisExtent;
    final room = constraints.viewportMainAxisExtent + head.room.keyboard();
    final roomStays =
        before != null &&
        before.width == width &&
        before.head.room.sizes == head.room.sizes &&
        // The keyboard's inset, taken off and put back, leaves a rounding error.
        (before.room - room).abs() < precisionErrorTolerance;
    final held =
        roomStays &&
                before.head.provider == head.provider &&
                constraints.scrollOffset > 0
            ? before.held
            : head.room.heldOver(room, state: state, block: block);
    final heldExtent =
        (held.holdsState ? state : 0.0) +
        (held.holdsProvider ? block + strip : 0.0);

    return _Laid(
      held: held,
      leading: _total - heldExtent,
      heldExtent: heldExtent,
      room: roomStays ? before.room : room,
      width: width,
      viewport: constraints.viewportMainAxisExtent,
      head: head,
    );
  }

  /// The offset that has the server first in sight where another page listed
  /// these servers.
  double _placeOnOpening(_Laid now) {
    final head = now.head;
    final rows = head.rows;
    final left = head.place?.shownOf(head.provider, head.query);
    if (rows == null || left == null) return constraints.scrollOffset;
    final run = rows.offsetFrom(
      left.rows,
      left.run,
      viewport: now.viewport,
      headsHold: head.headsHold,
    );
    return (now.leading + run).clamp(0.0, _endOf(now));
  }

  /// The offset that keeps the list's place from [before] to [now].
  double _place(_Laid before, _Laid now) {
    final offset = constraints.scrollOffset;
    if (offset <= 0) return offset;
    if (before.head.provider != now.head.provider ||
        before.head.query != now.head.query) {
      return math.min(offset, math.min(_listTop(now), _endOf(now)));
    }

    // How far the servers have run under what stays, or are short of it.
    final run = offset - before.leading;
    final rows = now.head.rows;
    final rowsBefore = before.head.rows;
    final rowsChanged =
        run >= 0 &&
        rows != null &&
        rowsBefore != null &&
        !identical(rows, rowsBefore);
    final kept =
        rowsChanged
            ? rows.offsetFrom(
              rowsBefore,
              run,
              viewport: now.viewport,
              headsHold: now.head.headsHold,
            )
            : run;
    final roomChanged =
        before.room != now.room ||
        before.width != now.width ||
        before.head.room.sizes != now.head.room.sizes;
    var place = now.leading + kept;
    // In the same room a server stays where it is on the screen, and what
    // stays grows over it.
    if (!roomChanged && before.held == now.held) {
      place += now.heldExtent - before.heldExtent;
    }
    if (roomChanged && !now.held.holdsProvider) {
      place = math.min(place, _typingTop ?? double.infinity);
    }
    if ((place - offset).abs() <= precisionErrorTolerance) return offset;
    return place.clamp(0.0, _endOf(now));
  }

  /// [place], or where less of the line with the keyboard's focus would be in
  /// sight there, the offset that leaves the line where it was: Tab and Enter
  /// work on it wherever it is. A line that a new order takes away is followed
  /// by as little as shows it whole.
  double _keepFocusInSight(_Laid before, _Laid now, double place) {
    final rowsBefore = before.head.rows;
    final rows = now.head.rows;
    if (rowsBefore == null ||
        rows == null ||
        identical(rowsBefore, rows) ||
        before.head.provider != now.head.provider ||
        before.head.query != now.head.query ||
        !GlitchFocusVisibility.instance.visible) {
      return place;
    }
    final headsHold = now.head.headsHold;
    final focused = _focusedLine(rows);
    if (focused == null) return place;
    final line = rows.placeOf(focused, headsHold: headsHold)!;
    final lineBefore = rowsBefore.placeOf(focused, headsHold: headsHold);
    if (lineBefore == null) return place;

    double topAt(_Laid laid, ListedPlace line, double offset) =>
        laid.leading + laid.heldExtent + line.top - offset;
    // What is kept clear under a list of nothing is what covers the page's foot.
    double foot(_Laid laid) => laid.viewport - laid.head.foot(0, laid.viewport);
    double shown(_Laid laid, ListedPlace line, double offset) {
      final top = topAt(laid, line, offset);
      return math.max(
        0,
        math.min(top + line.height, foot(laid)) -
            math.max(top, laid.heldExtent + line.covered),
      );
    }

    final shownBefore = shown(before, lineBefore, constraints.scrollOffset);
    if (shownBefore - shown(now, line, place) < precisionErrorTolerance) {
      return place;
    }
    final first = now.heldExtent + line.covered;
    final last = math.max(first, foot(now) - line.height);
    final wanted =
        rows.keepsOrderOf(rowsBefore)
            ? topAt(before, lineBefore, constraints.scrollOffset)
            : topAt(now, line, place);
    final double top = wanted.clamp(first, last);
    return topAt(now, line, top).clamp(0.0, _endOf(now));
  }

  /// The key of the one of [rows] that holds the focus.
  Key? _focusedLine(ListedRows rows) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return null;
    final view = RenderAbstractViewport.maybeOf(this);
    Key? line;
    var isInView = false;
    focused.visitAncestorElements((element) {
      if (element is RenderObjectElement && element.renderObject == view) {
        isInView = true;
        return false;
      }
      if (element.widget.key case final key?
          when rows.placeOf(key, headsHold: false) != null) {
        line = key;
      }
      return true;
    });
    return isInView ? line : null;
  }

  /// The furthest the page scrolls.
  double _endOf(_Laid now) {
    final listed = _total + (now.head.rows?.drawnExtent ?? 0);
    return math.max(
      0,
      listed + now.head.foot(listed, now.viewport) - now.viewport,
    );
  }

  /// The least offset with the servers at their start and the search in sight.
  double _listTop(_Laid now) {
    if (now.held.holdsState) return 0;
    final block = _start(HeadPart.block);
    return now.held.holdsProvider ? block : _typingTop ?? block;
  }

  /// The offset that has the field being typed into at the page's top, or null
  /// while none in the block is.
  double? get _typingTop {
    final block = childForSlot(HeadPart.block)!;
    final field = FocusManager.instance.primaryFocus?.context;
    final focused = field?.findRenderObject();
    if (focused is! RenderBox) return null;
    for (RenderObject? node = focused; node != null; node = node.parent) {
      if (node != block) continue;
      final top = focused.localToGlobal(Offset.zero, ancestor: block).dy;
      return _start(HeadPart.block) + math.max(0, top - _typingGap);
    }
    return null;
  }

  /// What a field being typed into keeps from the page's top.
  static const _typingGap = 16.0;

  @override
  double childMainAxisPosition(RenderBox child) => _top(_partOf(child));

  @override
  double childScrollOffset(RenderObject child) =>
      _start(_partOf(child as RenderBox));

  HeadPart _partOf(RenderBox child) =>
      HeadPart.values.firstWhere((part) => childForSlot(part) == child);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      applyPaintTransformForBoxChild(child, transform);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    for (final part in _inSight.reversed) {
      context.paintChild(childForSlot(part)!, offset + Offset(0, _top(part)));
    }
    final edge = _widget.edge;
    final foot = _laid!.heldExtent;
    if (foot == 0 || !_coversServers) return;
    context.canvas.drawRect(
      Rect.fromLTWH(
        offset.dx,
        offset.dy + foot - edge.width,
        constraints.crossAxisExtent,
        edge.width,
      ),
      edge.toPaint()..style = PaintingStyle.fill,
    );
  }

  bool get _coversServers =>
      constraints.scrollOffset - leading > precisionErrorTolerance;

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) => _inSight.any(
    (part) => hitTestBoxChild(
      BoxHitTestResult.wrap(result),
      childForSlot(part)!,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    ),
  );

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (final part in _inSight) {
      visitor(childForSlot(part)!);
    }
  }
}
