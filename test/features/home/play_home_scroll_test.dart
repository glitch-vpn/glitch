// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/play_home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart' show homeGroups;

// K42's list stays where it was scrolled while the page's own updates arrive.
void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi']);
  });

  Finder pageScrollable() => find.descendant(
    of: find.byType(RefreshIndicator),
    matching: find.byType(Scrollable),
  );

  Future<void> letTimePass(WidgetTester tester, FakeVpnService service) async {
    for (var second = 0; second < 8; second++) {
      service.emitStats(
        VpnStats.now(
          4404019 + second * 1000,
          439398,
          1438000 + second,
          linkUp: true,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('the phone list stays scrolled under a finger', (tester) async {
    final service = await pumpPlayHome(
      tester,
      connected: true,
      groups: homeGroups(long: true),
    );
    final scroll = tester.state<ScrollableState>(pageScrollable().first);
    await tester.drag(pageScrollable().first, const Offset(0, -300));
    await pumpFrames(tester);
    final scrolled = scroll.position.pixels;
    expect(scrolled, greaterThan(0));

    await letTimePass(tester, service);

    expect(scroll.position.pixels, scrolled);
  });

  testWidgets('the desktop list stays scrolled under a wheel', (tester) async {
    final service = await pumpPlayHome(
      tester,
      mode: ShellMode.desktopSimple,
      connected: true,
      groups: homeGroups(long: true),
    );
    final list = find.byType(Scrollable).last;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(list));
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(list),
        scrollDelta: const Offset(0, 300),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final scroll = tester.state<ScrollableState>(list);
    final scrolled = scroll.position.pixels;
    expect(scrolled, greaterThan(0));

    await letTimePass(tester, service);

    expect(scroll.position.pixels, scrolled);
  });
}
