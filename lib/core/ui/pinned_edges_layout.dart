// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'placed_slots.dart';

enum PinnedEdgesSlot { header, body, footer }

/// Builds the body of a [PinnedEdgesLayout]. With [headerScrolls] the header
/// has left its place, and the body opens its own scroll with it.
typedef PinnedEdgesBodyBuilder =
    Widget Function(BuildContext context, {required bool headerScrolls});

/// A body that scrolls between a pinned [header] and a pinned [footer], as tall
/// as the three are together. The header takes its natural height; the footer
/// takes its own up to [footerMaxHeight] and never more than half of what is
/// left, so the body always keeps the other half.
///
/// Where that would leave the body less than [bodyMinHeight], the header is not
/// pinned: [body] is told to scroll it (F6, «A short sheet»).
class PinnedEdgesLayout extends StatefulWidget {
  const PinnedEdgesLayout({
    required this.header,
    required this.body,
    this.footer,
    this.footerMaxHeight = double.infinity,
    this.footerScrollsWithHeader = false,
    this.bodyMinHeight = 0,
    super.key,
  });

  /// The least a body keeps under a pinned header: three rows of 48.
  static const minimumBody = 144.0;

  final Widget header;
  final PinnedEdgesBodyBuilder body;
  final Widget? footer;
  final double footerMaxHeight;

  /// The footer leaves its place with the header, and [body] scrolls it too.
  final bool footerScrollsWithHeader;
  final double bodyMinHeight;

  @override
  State<PinnedEdgesLayout> createState() => _PinnedEdgesLayoutState();
}

class _PinnedEdgesLayoutState extends State<PinnedEdgesLayout> {
  /// What the last layout decided. A header or a footer that is only measured
  /// takes no focus and still follows its providers: its height decides when
  /// it is pinned again.
  bool _headerScrolls = false;

  void _follow(bool headerScrolls) {
    if (headerScrolls == _headerScrolls) return;
    // Told during layout, where a rebuild of this widget is not allowed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && headerScrolls != _headerScrolls) {
        setState(() => _headerScrolls = headerScrolls);
      }
    });
  }

  static Widget _whileShown({required bool shown, required Widget child}) =>
      ExcludeFocus(excluding: !shown, child: child);

  @override
  Widget build(BuildContext context) => _PinnedEdges(
    header: _whileShown(shown: !_headerScrolls, child: widget.header),
    footer: switch (widget.footer) {
      null => null,
      final footer => _whileShown(
        shown: !(_headerScrolls && widget.footerScrollsWithHeader),
        child: footer,
      ),
    },
    footerMaxHeight: widget.footerMaxHeight,
    footerScrollsWithHeader: widget.footerScrollsWithHeader,
    bodyMinHeight: widget.bodyMinHeight,
    body: LayoutBuilder(
      builder: (context, constraints) {
        final headerScrolls =
            (constraints as _PinnedEdgesBodyConstraints).headerScrolls;
        _follow(headerScrolls);
        return widget.body(context, headerScrolls: headerScrolls);
      },
    ),
  );
}

/// Carries the layout's decision to the body, which a change of it rebuilds
/// even where the room stays the same.
class _PinnedEdgesBodyConstraints extends BoxConstraints {
  const _PinnedEdgesBodyConstraints({
    required double width,
    required super.maxHeight,
    required this.headerScrolls,
  }) : super(minWidth: width, maxWidth: width);

  final bool headerScrolls;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _PinnedEdgesBodyConstraints &&
      other.headerScrolls == headerScrolls;

  @override
  int get hashCode => Object.hash(super.hashCode, headerScrolls);
}

class _PinnedEdges
    extends SlottedMultiChildRenderObjectWidget<PinnedEdgesSlot, RenderBox> {
  const _PinnedEdges({
    required this.header,
    required this.body,
    required this.footer,
    required this.footerMaxHeight,
    required this.footerScrollsWithHeader,
    required this.bodyMinHeight,
  });

  final Widget header;
  final Widget body;
  final Widget? footer;
  final double footerMaxHeight;
  final bool footerScrollsWithHeader;
  final double bodyMinHeight;

  @override
  Iterable<PinnedEdgesSlot> get slots => PinnedEdgesSlot.values;

  @override
  Widget? childForSlot(PinnedEdgesSlot slot) => switch (slot) {
    PinnedEdgesSlot.header => header,
    PinnedEdgesSlot.body => body,
    PinnedEdgesSlot.footer => footer,
  };

  @override
  _PinnedEdgesElement createElement() => _PinnedEdgesElement(this);

  @override
  _RenderPinnedEdges createRenderObject(BuildContext context) =>
      _RenderPinnedEdges(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPinnedEdges renderObject,
  ) => renderObject.limits = this;
}

/// Leaves a part that is only measured out of what a finder sees on screen, as
/// `Offstage` does.
class _PinnedEdgesElement
    extends SlottedRenderObjectElement<PinnedEdgesSlot, RenderBox> {
  _PinnedEdgesElement(_PinnedEdges super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final shown = (renderObject as _RenderPinnedEdges).shownChildren.toSet();
    visitChildren((child) {
      if (shown.contains(child.renderObject)) visitor(child);
    });
  }
}

class _RenderPinnedEdges extends RenderBox
    with
        SlottedContainerRenderObjectMixin<PinnedEdgesSlot, RenderBox>,
        PlacedSlots<PinnedEdgesSlot> {
  _RenderPinnedEdges(this._limits);

  _PinnedEdges _limits;
  bool _headerScrolls = false;

  set limits(_PinnedEdges value) {
    final same =
        value.footerMaxHeight == _limits.footerMaxHeight &&
        value.footerScrollsWithHeader == _limits.footerScrollsWithHeader &&
        value.bodyMinHeight == _limits.bodyMinHeight;
    _limits = value;
    if (!same) markNeedsLayout();
  }

  RenderBox get _header => childForSlot(PinnedEdgesSlot.header)!;
  RenderBox get _body => childForSlot(PinnedEdgesSlot.body)!;

  /// The footer while it is pinned.
  RenderBox? get _footer =>
      _headerScrolls && _limits.footerScrollsWithHeader
          ? null
          : childForSlot(PinnedEdgesSlot.footer);

  @override
  Iterable<RenderBox> get shownChildren => [
    if (!_headerScrolls) _header,
    _body,
    if (_footer case final footer?) footer,
  ];

  @override
  void performLayout() {
    final width = constraints.maxWidth;

    double layOut(RenderBox child, BoxConstraints childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size.height;
    }

    double footerIn(double room) => switch (childForSlot(
      PinnedEdgesSlot.footer,
    )) {
      null => 0,
      final footer => layOut(
        footer,
        BoxConstraints(
          minWidth: width,
          maxWidth: width,
          maxHeight: math.min(_limits.footerMaxHeight, room / 2),
        ),
      ),
    };

    final naturalHeader = layOut(
      _header,
      BoxConstraints.tightFor(width: width),
    );
    var room = math.max(0.0, constraints.maxHeight - naturalHeader);
    var footerHeight = footerIn(room);
    _headerScrolls = room - footerHeight < _limits.bodyMinHeight;
    if (_headerScrolls) {
      room = constraints.maxHeight;
      footerHeight = _footer == null ? 0 : footerIn(room);
    }
    final headerHeight = _headerScrolls ? 0.0 : naturalHeader;
    final bodyHeight = layOut(
      _body,
      _PinnedEdgesBodyConstraints(
        width: width,
        maxHeight: room - footerHeight,
        headerScrolls: _headerScrolls,
      ),
    );

    place(_header, Offset.zero);
    place(_body, Offset(0, headerHeight));
    if (_footer case final footer?) {
      place(footer, Offset(0, headerHeight + bodyHeight));
    }
    size = constraints.constrain(
      Size(width, headerHeight + bodyHeight + footerHeight),
    );
  }
}
