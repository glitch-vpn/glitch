// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/baked_svg.dart';
import 'package:glitch/core/ui/glitch/glitch_animator.dart';
import 'package:glitch/core/ui/svg_raster.dart';

/// Finishes SVG rasters registered for the harness and pumps the frame they
/// draw. A load that finished in the previous pump's trailing microtasks has
/// already left [pendingRasterLoads] and still needs that frame.
///
/// [finishedBefore] is [finishedRasterLoads] from before that pump. Returns
/// false when nothing was loading, so a screen with no raster is not pumped
/// again.
Future<bool> awaitPendingRasters(
  WidgetTester tester, {
  required int finishedBefore,

  /// False installs the raster and leaves the frame for the caller to draw.
  /// A pump here would build that frame before the caller's elapsed pump, so
  /// a ticker that starts on the build would take those steps only when the
  /// decode was the one being waited on.
  bool paint = true,
}) async {
  var arrived = false;
  for (var pass = 0; pass < 5; pass++) {
    final pending = pendingRasterLoads.toList();
    if (pending.isNotEmpty) {
      await tester.runAsync(() => Future.wait(pending));
    }
    // A load that finished in the previous frame's trailing microtasks has
    // left the pending set and still needs a frame. So does one this wait
    // just installed.
    final ready =
        pending.isNotEmpty ||
        finishedRasterLoads != finishedBefore ||
        pendingRasterLoads.isNotEmpty;
    if (!ready) return arrived;
    arrived = true;
    if (!paint) {
      if (pendingRasterLoads.isEmpty) return true;
      finishedBefore = finishedRasterLoads;
      continue;
    }
    final finishedAtFrame = finishedRasterLoads;
    await tester.pump();
    // The frame paints what was ready. A raster it requested, or one that
    // finished while it was drawing, is not on that frame yet.
    if (pendingRasterLoads.isEmpty && finishedRasterLoads == finishedAtFrame) {
      return true;
    }
    finishedBefore = finishedAtFrame;
  }
  return arrived;
}

/// A vector that never registers a load still waits to decode. A registered
/// raster is awaited, or pumped if it finished in the pump just run.
Future<void> settleRaster(WidgetTester tester) async {
  final pending = pendingRasterLoads.toList();
  if (pending.isNotEmpty) {
    await tester.runAsync(() => Future.wait(pending));
  } else if (find.byType(GlitchAnimator).evaluate().isEmpty &&
      find.byType(BakedSvg).evaluate().isEmpty) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
  }
  await tester.pump();
}
