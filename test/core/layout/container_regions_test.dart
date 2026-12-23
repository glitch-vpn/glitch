// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/container_regions.dart';
import 'package:glitch/core/layout/shell_mode.dart';

const _frameKey = Key('frame');

/// A window with a frame over it, in the region the shell insets the way a
/// container lies over a shell. A null [insets] is a shell that insets none.
Widget _window({EdgeInsets? insets = const EdgeInsets.only(left: 76)}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: ContainerRegions(
        child: Stack(
          children: [
            insets == null
                ? const SizedBox.expand()
                : ContainerRegionInset(
                  region: ContainerRegion.drawer,
                  insets: insets,
                  child: const SizedBox.expand(),
                ),
            const ContainerRegionFrame(
              region: ContainerRegion.drawer,
              child: SizedBox.expand(key: _frameKey),
            ),
          ],
        ),
      ),
    );

ContainerRegionsState _host(WidgetTester tester) =>
    tester.state(find.byType(ContainerRegions));

void _sizeWindow(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  final window = ShellMode.desktopSimple.frame;

  testWidgets('lays a frame out in the inset region', (tester) async {
    _sizeWindow(tester, window);

    await tester.pumpWidget(_window(insets: const EdgeInsets.only(left: 76)));
    await tester.pump();

    expect(
      tester.getRect(find.byKey(_frameKey)),
      Rect.fromLTWH(76, 0, window.width - 76, window.height),
    );
  });

  testWidgets('covers the window where no region is inset', (tester) async {
    _sizeWindow(tester, window);

    await tester.pumpWidget(_window(insets: null));
    await tester.pump();

    expect(tester.getRect(find.byKey(_frameKey)), Offset.zero & window);
  });

  testWidgets('follows a resized window in the same frame', (tester) async {
    _sizeWindow(tester, window);
    await tester.pumpWidget(_window());
    await tester.pump();

    tester.view.physicalSize = Size(window.width + 100, window.height);
    await tester.pump();

    expect(
      tester.getRect(find.byKey(_frameKey)),
      Rect.fromLTWH(76, 0, window.width + 100 - 76, window.height),
    );
  });

  testWidgets('follows an inset that changes', (tester) async {
    _sizeWindow(tester, window);
    await tester.pumpWidget(_window());
    await tester.pump();

    await tester.pumpWidget(_window(insets: const EdgeInsets.only(left: 140)));
    await tester.pump();

    expect(tester.getRect(find.byKey(_frameKey)).left, 140);
  });

  testWidgets('forgets a region whose inset has gone from the tree', (
    tester,
  ) async {
    _sizeWindow(tester, window);
    await tester.pumpWidget(_window());
    await tester.pump();

    await tester.pumpWidget(_window(insets: null));
    await tester.pump();

    expect(tester.getRect(find.byKey(_frameKey)), Offset.zero & window);
  });

  // The app swaps one window's chrome for another, and the new one is built
  // before the old one is disposed.
  testWidgets('keeps the region of an inset that takes over from another', (
    tester,
  ) async {
    _sizeWindow(tester, window);
    Widget shell(Key key, double left) => Directionality(
      textDirection: TextDirection.ltr,
      child: ContainerRegions(
        child: Stack(
          children: [
            ContainerRegionInset(
              key: key,
              region: ContainerRegion.drawer,
              insets: EdgeInsets.only(left: left),
              child: const SizedBox.expand(),
            ),
            const ContainerRegionFrame(
              region: ContainerRegion.drawer,
              child: SizedBox.expand(key: _frameKey),
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(shell(const ValueKey('first'), 76));
    await tester.pump();
    await tester.pumpWidget(shell(const ValueKey('second'), 140));
    await tester.pump();

    expect(tester.getRect(find.byKey(_frameKey)).left, 140);
  });

  testWidgets('counts the dialogs that are open', (tester) async {
    await tester.pumpWidget(_window());
    final host = _host(tester);

    host
      ..opened(ContainerKind.dialog)
      ..opened(ContainerKind.dialog);
    await tester.pump();
    expect(host.isOpen(ContainerKind.dialog).value, isTrue);

    host.closed(ContainerKind.dialog);
    await tester.pump();
    expect(host.isOpen(ContainerKind.dialog).value, isTrue);

    host.closed(ContainerKind.dialog);
    await tester.pump();
    expect(host.isOpen(ContainerKind.dialog).value, isFalse);
  });

  testWidgets('says whether a drawer is open', (tester) async {
    await tester.pumpWidget(_window());
    final host = _host(tester);

    host.opened(ContainerKind.drawer);
    await tester.pump();
    expect(host.isOpen(ContainerKind.drawer).value, isTrue);

    host.closed(ContainerKind.drawer);
    await tester.pump();
    expect(host.isOpen(ContainerKind.drawer).value, isFalse);
    expect(host.isOpen(ContainerKind.dialog).value, isFalse);
  });
}
