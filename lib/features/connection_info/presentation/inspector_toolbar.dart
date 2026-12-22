// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../data/vpn/record_redaction.dart' show inspectorCapacity;
import '../../../i18n/translations.g.dart';
import '../application/inspector_controller.dart';
import '../application/inspector_recording.dart';
import 'info_toolbar.dart';
import 'inspector_view.dart';
import 'recording_status.dart';

/// F2's compact search needs 200 for its text and 48 for the field; under this
/// the toolbar gives the search a line of its own (K24, «Короткий тулбар
/// desktop»), the design's `INSPECTOR_SEARCH_MINIMUM`.
const _minimumSearch = 248.0;

enum _Slot {
  tabs,
  search,
  record,
  clear,
  share,
  clearProbe,
  runningProbe,
  stoppedProbe;

  /// The probes are only measured, never drawn.
  bool get isProbe =>
      this == clearProbe || this == runningProbe || this == stoppedProbe;
}

/// K24's toolbar of the advanced Info's Routing Inspector (IP3, IP12, IP13),
/// across the whole body over the table and the details column: the outcome
/// tabs, the search, the recording, Clear and Share on one line.
///
/// Where the search would get less than [_minimumSearch], the search takes a
/// second line across the toolbar; where the first line then cannot hold the
/// tabs, Clear drops its word. The choice reads the longest status-and-button
/// pair, so a recording that stops by itself moves nothing. Those widths come
/// from measure-only copies of the pair and of Clear's word form ([_Probe]):
/// each is a composite (the dot, styled spans, a button with its padding) that
/// a text measurement would not size.
class InspectorToolbar extends ConsumerWidget {
  const InspectorToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final notifier = ref.read(inspectorRecordingProvider.notifier);
    final idle = ref.watch(
      inspectorControllerProvider.select((state) => state.isIdle),
    );
    final translations = context.t;
    final box = InfoToolbar.controlHeight * metrics.scale;

    Widget probe(Widget child) => _Probe(
      child: TickerMode(enabled: false, child: ExcludeFocus(child: child)),
    );

    Widget clearWord() => GlitchButton.secondary(
      label: translations.stream.clear,
      icon: tokens.icons.delete,
      onPressed: idle ? null : notifier.clear,
    );

    return _ToolbarLayout(
      padding: metrics.spacingMd,
      gap: metrics.spacingSm,
      line: textRowExtent(
        context: context,
        designHeight: InfoToolbar.height * metrics.scale,
        style: tokens.typography.body,
        lines: 1,
      ),
      controlHeight: box,
      minimumSearch: _minimumSearch * metrics.scale,
      children: {
        _Slot.tabs: const InspectorOutcomeTabs(fill: false),
        _Slot.search: const InspectorSearch(),
        _Slot.record: const InspectorRecordingPair(),
        // The layout hands Clear a box of exactly [box] when the word gives way.
        _Slot.clear: LayoutBuilder(
          builder:
              (context, constraints) =>
                  constraints.maxWidth <= box
                      ? Center(
                        child: GlitchButton.icon(
                          icon: tokens.icons.delete,
                          semanticLabel: translations.stream.clear,
                          onPressed: idle ? null : notifier.clear,
                        ),
                      )
                      : clearWord(),
        ),
        _Slot.share: SizedBox.square(
          dimension: box,
          child: const Center(child: InspectorShareButton()),
        ),
        _Slot.clearProbe: probe(clearWord()),
        _Slot.runningProbe: probe(
          _pair(
            context,
            ref,
            status: const RecordingTimeLeft(left: InspectorRecording.duration),
            running: true,
          ),
        ),
        _Slot.stoppedProbe: probe(
          _pair(
            context,
            ref,
            status: const RecordingCount(count: inspectorCapacity),
            running: false,
          ),
        ),
      },
    );
  }
}

/// K24's `RecordingControl`: the status, then the button.
Widget _pair(
  BuildContext context,
  WidgetRef ref, {
  required Widget status,
  required bool running,
}) {
  final notifier = ref.read(inspectorRecordingProvider.notifier);
  return Row(
    mainAxisSize: MainAxisSize.min,
    spacing: context.tokens.metrics.spacingSm,
    children: [
      status,
      RecordingButton(
        recording: running,
        onPressed: running ? notifier.stop : notifier.start,
      ),
    ],
  );
}

/// The recording's status and button. It follows the phase, the end and, once
/// stopped, the count, so a route arriving while it runs rebuilds nothing.
class InspectorRecordingPair extends ConsumerWidget {
  const InspectorRecordingPair({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(
      inspectorRecordingProvider.select(
        (state) => (
          state.phase,
          state.endsAt,
          state.phase == RecordingPhase.stopped ? state.count : 0,
        ),
      ),
    );
    final recording = ref.read(inspectorRecordingProvider);
    return _pair(
      context,
      ref,
      status: RecordingStatus(recording: recording),
      running: recording.isRecording,
    );
  }
}

/// A widget that is laid out for its size and never drawn, reached or read.
/// It is an [Offstage], so a finder that skips the offstage skips it too.
class _Probe extends Offstage {
  const _Probe({required super.child});

  @override
  RenderOffstage createRenderObject(BuildContext context) => _RenderProbe();
}

class _RenderProbe extends RenderOffstage {
  @override
  bool get sizedByParent => false;

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = child!.size;
  }
}

class _ToolbarLayout
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _ToolbarLayout({
    required this.children,
    required this.padding,
    required this.gap,
    required this.line,
    required this.controlHeight,
    required this.minimumSearch,
  });

  final Map<_Slot, Widget> children;
  final double padding;
  final double gap;
  final double line;
  final double controlHeight;
  final double minimumSearch;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => children[slot];

  @override
  _RenderToolbar createRenderObject(BuildContext context) => _RenderToolbar(
    padding: padding,
    gap: gap,
    line: line,
    controlHeight: controlHeight,
    minimumSearch: minimumSearch,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderToolbar renderObject) {
    renderObject
      ..padding = padding
      ..gap = gap
      ..line = line
      ..controlHeight = controlHeight
      ..minimumSearch = minimumSearch;
  }
}

class _RenderToolbar extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderToolbar({
    required double padding,
    required double gap,
    required double line,
    required double controlHeight,
    required double minimumSearch,
  }) : _padding = padding,
       _gap = gap,
       _line = line,
       _controlHeight = controlHeight,
       _minimumSearch = minimumSearch;

  double _padding;
  double _gap;
  double _line;
  double _controlHeight;
  double _minimumSearch;

  set padding(double value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  set line(double value) {
    if (value == _line) return;
    _line = value;
    markNeedsLayout();
  }

  set controlHeight(double value) {
    if (value == _controlHeight) return;
    _controlHeight = value;
    markNeedsLayout();
  }

  set minimumSearch(double value) {
    if (value == _minimumSearch) return;
    _minimumSearch = value;
    markNeedsLayout();
  }

  List<RenderBox> get _drawn => [
    for (final slot in _Slot.values)
      if (!slot.isProbe)
        if (childForSlot(slot) case final child?) child,
  ];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  double _naturalWidth(RenderBox? child) {
    if (child == null) return 0;
    child.layout(BoxConstraints(maxHeight: _line), parentUsesSize: true);
    return child.size.width;
  }

  void _place(RenderBox? child, double x, [double y = 0]) {
    if (child == null) return;
    (child.parentData! as BoxParentData).offset = Offset(
      x,
      y + (_line - child.size.height) / 2,
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final inner = width - 2 * _padding;
    final tabs = childForSlot(_Slot.tabs);
    final search = childForSlot(_Slot.search);
    final record = childForSlot(_Slot.record);
    final clear = childForSlot(_Slot.clear);

    final tabsWidth = _naturalWidth(tabs);
    final shareWidth = _naturalWidth(childForSlot(_Slot.share));
    final wordClearWidth = _naturalWidth(childForSlot(_Slot.clearProbe));
    final widestPair = math.max(
      _naturalWidth(childForSlot(_Slot.runningProbe)),
      _naturalWidth(childForSlot(_Slot.stoppedProbe)),
    );
    final recordWidth = _naturalWidth(record);

    // The tabs stand on a line of their own where they cannot share one with
    // the actions even when Clear is an icon; then they take the whole width
    // and become rows or a column (K14, «Segments that do not fit»).
    final stacked =
        inner - widestPair - _controlHeight - shareWidth - 3 * _gap < tabsWidth;
    final searchRoom =
        inner - tabsWidth - widestPair - wordClearWidth - shareWidth - 4 * _gap;
    final oneLine = !stacked && searchRoom >= _minimumSearch;
    final actionsAloneRoom =
        inner - widestPair - wordClearWidth - shareWidth - 3 * _gap;
    final searchBesideActions = stacked && actionsAloneRoom >= _minimumSearch;
    final clearAsIcon =
        stacked
            ? !searchBesideActions &&
                inner - widestPair - wordClearWidth - shareWidth - 2 * _gap < 0
            : !oneLine &&
                inner - widestPair - wordClearWidth - shareWidth - 3 * _gap <
                    tabsWidth;

    // Clear is laid out once, so its form follows the constraint it is given.
    clear?.layout(
      clearAsIcon
          ? BoxConstraints.tight(Size.square(_controlHeight))
          : BoxConstraints(maxHeight: _line),
      parentUsesSize: true,
    );
    final clearWidth = clear?.size.width ?? 0;

    var tabsBlock = _line;
    if (stacked && tabs != null) {
      tabs.layout(BoxConstraints(maxWidth: inner), parentUsesSize: true);
      tabsBlock = math.max(_line, tabs.size.height + (_line - _controlHeight));
    }
    final actionsY = stacked ? tabsBlock : 0.0;

    final right = width - _padding;
    final shareX = right - shareWidth;
    final clearX = shareX - _gap - clearWidth;
    final recordX = clearX - _gap - recordWidth;
    (tabs?.parentData as BoxParentData?)?.offset = Offset(
      _padding,
      (tabsBlock - (tabs?.size.height ?? 0)) / 2,
    );
    _place(childForSlot(_Slot.share), shareX, actionsY);
    _place(clear, clearX, actionsY);
    _place(record, recordX, actionsY);

    final searchOnActionsLine = stacked ? searchBesideActions : oneLine;
    if (search != null) {
      final searchLeft = oneLine ? _padding + tabsWidth + _gap : _padding;
      final searchRight = searchOnActionsLine ? recordX - _gap : right;
      search.layout(
        BoxConstraints.tightFor(
          width: math.max(0, searchRight - searchLeft),
        ).copyWith(maxHeight: _line),
        parentUsesSize: true,
      );
      (search.parentData! as BoxParentData).offset = Offset(
        searchLeft,
        actionsY +
            (searchOnActionsLine ? 0 : _line) +
            (_line - search.size.height) / 2,
      );
    }

    final lines = searchOnActionsLine ? 1 : 2;
    size = constraints.constrain(
      Size(width, (stacked ? tabsBlock : 0) + lines * _line),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _drawn) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _drawn.reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest:
            (result, transformed) =>
                child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _drawn.forEach(visitor);
}
