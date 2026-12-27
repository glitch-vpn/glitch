// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The built rows a viewport may hold: the visible box, the cache on both
/// sides, and [rowsOfSlack] for a head or a row only partly in the cache.
void expectRowsFitTheViewport(
  WidgetTester tester, {
  required Finder rows,
  required int total,
  required double Function(Element row) strideOf,
  int rowsOfSlack = 6,
}) {
  final count = rows.evaluate().length;
  expect(count, greaterThan(0));
  final element = tester.element(rows.first);
  final viewport = element.findAncestorRenderObjectOfType<RenderViewportBase>();
  expect(viewport, isNotNull);
  final height = viewport!.size.height;
  expect(height.isFinite, isTrue);
  final stride = strideOf(element);
  expect(stride, greaterThan(0));
  final bound =
      ((height + RenderAbstractViewport.defaultCacheExtent * 2) / stride)
          .ceil() +
      rowsOfSlack;
  expect(bound, lessThan(total ~/ 10));
  expect(count, lessThan(bound));
}

ScrollPosition scrollPositionOf(WidgetTester tester, Finder rows) =>
    Scrollable.of(tester.element(rows.first)).position;

/// Jumps to the end, or the start, until [name] is built, or thirty times.
Future<void> jumpUntilVisible(
  WidgetTester tester,
  ScrollPosition position,
  String name, {
  bool toEnd = true,
}) async {
  for (var step = 0; step < 30 && find.text(name).evaluate().isEmpty; step++) {
    position.jumpTo(
      toEnd ? position.maxScrollExtent : position.minScrollExtent,
    );
    await tester.pump();
  }
}

/// Jumps back from the end by the viewport and its cache, so the last of
/// [rows] is no longer built.
Future<void> retreatPastCache(WidgetTester tester, Finder rows) async {
  final element = tester.element(rows.first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = Scrollable.of(element).position;
  position.jumpTo(
    (position.maxScrollExtent - cacheSpan(viewport)).clamp(
      0.0,
      position.maxScrollExtent,
    ),
  );
  await tester.pump();
}

/// How far past the viewport the cache reaches, on both sides.
double cacheSpan(RenderViewportBase viewport) =>
    viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;

/// The focus node inside [target]. The topmost, or the deepest when the row
/// wraps the control the finder hit.
Future<void> focusInside(
  WidgetTester tester,
  Finder target, {
  bool deepest = false,
}) async {
  final element = tester.element(target);
  final scope = Focus.maybeOf(element, scopeOk: true)?.nearestScope;
  expect(scope, isNotNull);
  FocusNode? node;
  var bestDepth = -1;
  var bestTop = double.infinity;
  for (final candidate in scope!.traversalDescendants) {
    final context = candidate.context;
    if (context == null ||
        !candidate.canRequestFocus ||
        candidate.skipTraversal) {
      continue;
    }
    final inside = containsContext(element, context);
    final around = deepest && containsContext(context, element);
    if (!inside && !around) continue;
    if (deepest) {
      final depth = ancestorDepth(context);
      if (depth > bestDepth) {
        bestDepth = depth;
        node = candidate;
      }
    } else {
      final top = candidate.rect.top;
      if (top < bestTop) {
        bestTop = top;
        node = candidate;
      }
    }
  }
  expect(node, isNotNull);
  node!.requestFocus();
  await tester.pump();
}

int ancestorDepth(BuildContext context) {
  var depth = 0;
  context.visitAncestorElements((_) {
    depth++;
    return true;
  });
  return depth;
}

bool containsContext(BuildContext ancestor, BuildContext descendant) {
  if (identical(ancestor, descendant)) return true;
  var found = false;
  descendant.visitAncestorElements((element) {
    if (element == ancestor) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

Future<void> shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

Future<void> tabKey(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
}

/// Pulls the list up under [at], lets it go, and expects what [held] measures
/// to stay as it was in every frame.
Future<void> expectHeldWhilePulledUp(
  WidgetTester tester, {
  required Offset at,
  required Object? Function() held,
}) async {
  final before = held();
  final finger = await tester.startGesture(at);
  for (var frame = 0; frame < 30; frame++) {
    if (frame < 6) await finger.moveBy(const Offset(0, -40));
    if (frame == 6) await finger.up();
    await tester.pump(const Duration(milliseconds: 16));
    expect(held(), before, reason: 'frame $frame');
  }
}

/// Flings the list by [offset] from [at], a finger lifted at speed, and expects
/// what [held] measures to stay as it was in every frame after it.
Future<void> expectHeldWhileFlung(
  WidgetTester tester, {
  required Offset at,
  required Offset offset,
  required Object? Function() held,
}) async {
  final before = held();
  await tester.flingFrom(at, offset, 4000);
  for (var frame = 0; frame < 60; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(held(), before, reason: 'frame $frame');
  }
}
