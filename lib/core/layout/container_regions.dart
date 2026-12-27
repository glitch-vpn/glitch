// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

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
  final _corners = {
    for (final region in ContainerRegion.values)
      region: ValueNotifier<BorderRadius?>(null),
  };
  final _open = {
    for (final kind in ContainerKind.values) kind: ValueNotifier<bool>(false),
  };
  final _openCounts = {for (final kind in ContainerKind.values) kind: 0};

  /// The inset whose numbers each region holds.
  final _insetBy = <ContainerRegion, Object>{};
  final _drawerProgress = ValueNotifier<double>(0);

  /// How far each drawer that is drawn has come. Two are while one opens over
  /// another or in its place.
  final _progressBy = <Object, double>{};
  bool _disposed = false;

  ValueListenable<EdgeInsets?> insetsOf(ContainerRegion region) =>
      _insets[region]!;

  /// The corners the window rounds [region] by, or null where it is square.
  ValueListenable<BorderRadius?> cornersOf(ContainerRegion region) =>
      _corners[region]!;

  /// True while a container of [kind] is open: the top bar, which a dialog
  /// leaves outside its scrim, holds its actions, and the shell lays the body
  /// out beside a drawer.
  ValueListenable<bool> isOpen(ContainerKind kind) => _open[kind]!;

  /// How far the drawer that is farthest in has come, 0 to 1 along its own
  /// motion: the strip the simple desktop lays its body out in follows it.
  ValueListenable<double> get drawerProgress => _drawerProgress;

  void drawerMoved(Object drawer, double progress) {
    _progressBy[drawer] = progress;
    _showFarthest();
  }

  void drawerGone(Object drawer) {
    _progressBy.remove(drawer);
    _afterFrame(_showFarthest);
  }

  void _showFarthest() =>
      _drawerProgress.value = _progressBy.values.fold(0, math.max);

  void opened(ContainerKind kind) => _countOpen(kind, 1);

  void closed(ContainerKind kind) => _countOpen(kind, -1);

  // A route installs and disposes while the tree is building, which a
  // listener's `setState` must not do.
  void _countOpen(ContainerKind kind, int by) {
    final count = _openCounts[kind] = _openCounts[kind]! + by;
    _afterFrame(() => _open[kind]!.value = count > 0);
  }

  void _setRegion(
    ContainerRegion region,
    Object inset,
    EdgeInsets insets,
    BorderRadius? corners,
  ) {
    _insetBy[region] = inset;
    _afterFrame(() {
      _insets[region]!.value = insets;
      _corners[region]!.value = corners;
    });
  }

  /// Forgets [region] unless another inset has taken it over: one that replaces
  /// another is built before the one it replaces is disposed.
  void _releaseRegion(ContainerRegion region, Object inset) {
    if (_insetBy[region] != inset) return;
    _insetBy.remove(region);
    _afterFrame(() {
      if (_insetBy.containsKey(region)) return;
      _insets[region]!.value = null;
      _corners[region]!.value = null;
    });
  }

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
    for (final notifier in _corners.values) {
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

/// Tells [ContainerRegions] how far [region] sits inside the window, and how
/// its corners are rounded, for as long as it is in the tree.
class ContainerRegionInset extends StatefulWidget {
  const ContainerRegionInset({
    required this.region,
    required this.insets,
    required this.child,
    this.corners,
    super.key,
  });

  final ContainerRegion region;
  final EdgeInsets insets;
  final BorderRadius? corners;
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
    _claimRegion();
  }

  void _claimRegion() =>
      _regions?._setRegion(widget.region, this, widget.insets, widget.corners);

  @override
  void didUpdateWidget(ContainerRegionInset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.region != widget.region) {
      _regions?._releaseRegion(oldWidget.region, this);
    }
    if (oldWidget.region != widget.region ||
        oldWidget.insets != widget.insets ||
        oldWidget.corners != widget.corners) {
      _claimRegion();
    }
  }

  @override
  void dispose() {
    _regions?._releaseRegion(widget.region, this);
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
/// where the shell has not inset one, and cuts what slides in from outside it,
/// by the region's corners where it has them.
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
    final regions = ContainerRegions.maybeOf(context);
    if (regions == null) return child;

    return ValueListenableBuilder<EdgeInsets?>(
      valueListenable: regions.insetsOf(region),
      builder:
          (context, insets, _) => _InsetFrame(
            insets: insets ?? EdgeInsets.zero,
            child: ValueListenableBuilder<BorderRadius?>(
              valueListenable: regions.cornersOf(region),
              builder:
                  (context, corners, _) => ClipRRect(
                    // A clipper, unlike a radius alone, cuts hit testing too:
                    // the corner that is cut off takes no press.
                    clipper: corners == null ? null : _RegionCorners(corners),
                    clipBehavior: corners == null ? Clip.none : Clip.antiAlias,
                    child: child,
                  ),
            ),
          ),
    );
  }
}

class _RegionCorners extends CustomClipper<RRect> {
  const _RegionCorners(this.corners);

  final BorderRadius corners;

  @override
  RRect getClip(Size size) => corners.toRRect(Offset.zero & size);

  @override
  bool shouldReclip(_RegionCorners oldClipper) => corners != oldClipper.corners;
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
