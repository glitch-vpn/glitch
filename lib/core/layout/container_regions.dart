// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The two parts of a desktop window a container covers with its scrim.
enum ContainerRegion {
  /// What is right of the rail and under the top bar: a drawer's scrim stops at
  /// the rail and the top bar, which stay live.
  drawer,

  /// Everything under the top bar: a dialog dims the rail and the body too.
  dialog,
}

/// The containers whose being open the window's chrome and body follow.
enum ContainerKind { dialog, drawer }

/// How far each region of the desktop window sits inside the window, and
/// whether a dialog or a drawer is open.
///
/// A container is a route on the root navigator, which is a sibling of the
/// shell and not a child of it, so the shell cannot hand it a size through the
/// tree. It says how far its regions are inset with [ContainerRegionInset], and
/// a container lays itself out in what is left with [ContainerRegionFrame].
/// The insets are the shell's own numbers, never measured off a box, so a
/// resized window changes the region in the frame it changes the window.
/// Without a host above (the phone, a widget test with no shell) a container
/// covers the whole window.
class ContainerRegions extends StatefulWidget {
  const ContainerRegions({required this.child, super.key});

  final Widget child;

  static ContainerRegionsState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_RegionsScope>()?.state;

  @override
  State<ContainerRegions> createState() => ContainerRegionsState();
}

class ContainerRegionsState extends State<ContainerRegions> {
  final _insets = {
    for (final region in ContainerRegion.values)
      region: ValueNotifier<EdgeInsets?>(null),
  };
  final _open = {
    for (final kind in ContainerKind.values) kind: ValueNotifier<bool>(false),
  };
  final _openCounts = {for (final kind in ContainerKind.values) kind: 0};
  final _drawerProgress = ValueNotifier<double>(0);
  bool _disposed = false;

  ValueListenable<EdgeInsets?> insetsOf(ContainerRegion region) =>
      _insets[region]!;

  /// True while a container of [kind] is open: the top bar, which a dialog
  /// leaves outside its scrim, holds its actions, and the shell lays the body
  /// out beside a drawer.
  ValueListenable<bool> isOpen(ContainerKind kind) => _open[kind]!;

  /// How far the open drawer has come, 0 to 1 along its own motion: the strip
  /// the simple desktop lays its body out in follows it.
  ValueListenable<double> get drawerProgress => _drawerProgress;

  /// The drawer's route reports its progress here as it moves.
  void drawerMoved(double progress) => _drawerProgress.value = progress;

  /// The drawer's route is gone, wherever its motion stopped.
  void drawerGone() => _afterFrame(() => _drawerProgress.value = 0);

  void opened(ContainerKind kind) => _countOpen(kind, 1);

  void closed(ContainerKind kind) => _countOpen(kind, -1);

  // A route installs and disposes while the tree is building, which a
  // listener's `setState` must not do.
  void _countOpen(ContainerKind kind, int by) {
    final count = _openCounts[kind] = _openCounts[kind]! + by;
    _afterFrame(() => _open[kind]!.value = count > 0);
  }

  void _setInsets(ContainerRegion region, EdgeInsets? insets) =>
      _afterFrame(() => _insets[region]!.value = insets);

  void _afterFrame(VoidCallback apply) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!_disposed) apply();
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final notifier in _insets.values) {
      notifier.dispose();
    }
    for (final notifier in _open.values) {
      notifier.dispose();
    }
    _drawerProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _RegionsScope(state: this, child: widget.child);
}

class _RegionsScope extends InheritedWidget {
  const _RegionsScope({required this.state, required super.child});

  final ContainerRegionsState state;

  @override
  bool updateShouldNotify(_RegionsScope oldWidget) => false;
}

/// Tells [ContainerRegions] how far [region] sits inside the window, for as
/// long as it is in the tree.
class ContainerRegionInset extends StatefulWidget {
  const ContainerRegionInset({
    required this.region,
    required this.insets,
    required this.child,
    super.key,
  });

  final ContainerRegion region;
  final EdgeInsets insets;
  final Widget child;

  @override
  State<ContainerRegionInset> createState() => _ContainerRegionInsetState();
}

class _ContainerRegionInsetState extends State<ContainerRegionInset> {
  ContainerRegionsState? _regions;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _regions = ContainerRegions.maybeOf(context);
    _regions?._setInsets(widget.region, widget.insets);
  }

  @override
  void didUpdateWidget(ContainerRegionInset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.region != widget.region) {
      _regions?._setInsets(oldWidget.region, null);
    }
    if (oldWidget.region != widget.region ||
        oldWidget.insets != widget.insets) {
      _regions?._setInsets(widget.region, widget.insets);
    }
  }

  @override
  void dispose() {
    _regions?._setInsets(widget.region, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Builds from whether a container of [kind] is open, and from false where no
/// [ContainerRegions] is above.
class ContainerOpenBuilder extends StatelessWidget {
  const ContainerOpenBuilder({
    required this.kind,
    required this.builder,
    super.key,
  });

  final ContainerKind kind;
  final Widget Function(BuildContext context, bool open) builder;

  @override
  Widget build(BuildContext context) {
    final open = ContainerRegions.maybeOf(context)?.isOpen(kind);
    if (open == null) return builder(context, false);

    return ValueListenableBuilder<bool>(
      valueListenable: open,
      builder: (context, value, _) => builder(context, value),
    );
  }
}

/// Lays its child out in a region of the window, or over the whole window
/// where the shell has not inset one, and cuts what slides in from outside it.
class ContainerRegionFrame extends StatelessWidget {
  const ContainerRegionFrame({
    required this.region,
    required this.child,
    super.key,
  });

  final ContainerRegion region;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final insets = ContainerRegions.maybeOf(context)?.insetsOf(region);
    if (insets == null) return child;

    return ValueListenableBuilder<EdgeInsets?>(
      valueListenable: insets,
      builder:
          (context, value, _) =>
              _InsetFrame(insets: value ?? EdgeInsets.zero, child: child),
    );
  }
}

class _InsetFrame extends SingleChildRenderObjectWidget {
  const _InsetFrame({required this.insets, required super.child});

  final EdgeInsets insets;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderInsetFrame(insets);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderInsetFrame).insets = insets;
  }
}

class _RenderInsetFrame extends RenderShiftedBox {
  _RenderInsetFrame(this._insets) : super(null);

  EdgeInsets _insets;

  set insets(EdgeInsets value) {
    if (value == _insets) return;
    _insets = value;
    markNeedsLayout();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  Rect get _area => _insets.deflateRect(Offset.zero & size);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) return;
    final area = _area;
    child.layout(BoxConstraints.tight(area.size));
    (child.parentData! as BoxParentData).offset = area.topLeft;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    context.pushClipRect(needsCompositing, offset, _area, super.paint);
  }
}
