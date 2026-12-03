// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_motion.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../../support/pump_screen.dart';

/// The comet is one arc with one head, so the lit part of its band is one run
/// at every angle. These paint the orbit and the connecting lap with the head
/// at angles across twelve o'clock and count the runs.
void main() {
  setUpAll(loadAppFonts);

  const ratio = 3.0;
  final boundaryKey = GlobalKey();

  // The degrees, clockwise from twelve, that are lit on a circle just inside
  // the disc's edge: outside the narrowed contour and the track, inside the
  // comet's band.
  Future<List<int>> ringBrightness(WidgetTester tester) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final disc =
        tester
            .getSize(
              find.byWidgetPredicate(
                (widget) =>
                    widget is CustomPaint &&
                    '${widget.painter.runtimeType}' == '_PowerCometPainter',
              ),
            )
            .shortestSide;
    final (Uint8List rgba, int width) =
        (await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: ratio);
          final data = await image.toByteData();
          final result = (data!.buffer.asUint8List(), image.width);
          image.dispose();
          return result;
        }))!;
    final height = rgba.length ~/ 4 ~/ width;
    final center = Offset(width / 2, height / 2);
    final radius = (disc / 2 - 0.5) * ratio;
    return [
      for (var degree = 0; degree < 360; degree++)
        () {
          final angle = (degree - 90) * math.pi / 180;
          final at = center + Offset(math.cos(angle), math.sin(angle)) * radius;
          final pixel = (at.dy.round() * width + at.dx.round()) * 4;
          return math.max(
            rgba[pixel],
            math.max(rgba[pixel + 1], rgba[pixel + 2]),
          );
        }(),
    ];
  }

  int runs(List<bool> lit) {
    var count = 0;
    for (var i = 0; i < lit.length; i++) {
      if (lit[i] && !lit[(i + lit.length - 1) % lit.length]) count++;
    }
    return count;
  }

  /// One tail starts faint at its far end and brightens towards the head, so
  /// walking the lit run from its far end never gets dimmer by more than
  /// rounding; a solid stretch is a second tail. The head's round cap, the
  /// last degrees, is not part of the fade.
  bool fadesInTowardsHead(List<int> brightness) {
    final length = brightness.length;
    final start =
        [
          for (var i = 0; i < length; i++)
            if (brightness[i] > 24 &&
                brightness[(i + length - 1) % length] <= 24)
              i,
        ].first;
    final run = <int>[];
    for (var step = 0; step < length; step++) {
      final value = brightness[(start + step) % length];
      if (value <= 24) break;
      run.add(value);
    }
    final fade = run.sublist(0, run.length - 6);
    if (fade.first > 64) return false;
    // Pixels on the circle are sampled at whole pixels: average a few degrees.
    const window = 9;
    final smooth = [
      for (var i = 0; i + window <= fade.length; i++)
        fade.sublist(i, i + window).reduce((a, b) => a + b) / window,
    ];
    for (var i = 1; i < smooth.length; i++) {
      if (smooth[i] < smooth[i - 1] - 16) return false;
    }
    return true;
  }

  String litList(List<bool> lit) => [
    for (var i = 0; i < lit.length; i++)
      if (lit[i]) i,
  ].join(',');

  Future<void> pumpAt(
    WidgetTester tester,
    ConnectionPhase phase,
    double milliseconds,
  ) async {
    await pumpScreen(
      tester,
      Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: ColoredBox(
            color: Colors.black,
            child: ConnectButton(
              look: const PowerCometLook(),
              slotWidth: 217,
              phase: phase,
              seed: 2,
            ),
          ),
        ),
      ),
      settle: false,
      tickersEnabled: true,
    );
    var elapsed = 0.0;
    while (elapsed < milliseconds) {
      final step = math.min(33.0, milliseconds - elapsed);
      await tester.pump(Duration(microseconds: (step * 1000).round()));
      elapsed += step;
    }
  }

  final orbitLap = GlitchMotion.orbitLap.inMilliseconds.toDouble();
  final contourIn = GlitchMotion.orbitContourIn.inMilliseconds.toDouble();
  final connectingLap = GlitchMotion.cometLap.inMilliseconds.toDouble();

  group('the connected orbit', () {
    for (final head in [0, 10, 30, 120, 270, 300, 330, 350]) {
      testWidgets('draws one tail with the head at $head degrees', (
        tester,
      ) async {
        await pumpAt(
          tester,
          ConnectionPhase.connected,
          orbitLap + contourIn + head * orbitLap / 360,
        );
        final brightness = await ringBrightness(tester);
        final lit = [for (final value in brightness) value > 24];
        expect(runs(lit), 1, reason: 'lit: ${litList(lit)}');
        expect(fadesInTowardsHead(brightness), isTrue, reason: '$brightness');
      });
    }
  });

  group('the connecting lap', () {
    for (final head in [10, 30, 150, 300, 330, 350]) {
      testWidgets('draws one tail with the head at $head degrees', (
        tester,
      ) async {
        await pumpAt(
          tester,
          ConnectionPhase.connecting,
          connectingLap + head * connectingLap / 360,
        );
        final brightness = await ringBrightness(tester);
        final lit = [for (final value in brightness) value > 24];
        expect(runs(lit), 1, reason: 'lit: ${litList(lit)}');
        expect(fadesInTowardsHead(brightness), isTrue, reason: '$brightness');
      });
    }
  });
}
