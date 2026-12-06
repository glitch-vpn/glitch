// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/subscription_details_fixture.dart';

final _labels = AppLocale.en.translations.addConfig;

final _summary = AddedSubscription(
  providerId: 1,
  name: 'Spellbox VPN',
  serverCount: 15,
  trafficTotal: 100 * 1024 * 1024 * 1024,
  refillAt: DateTime(2026, 9, 12),
  expiresAt: DateTime(2026, 9, 28),
);

/// Opens the desktop drawer on the stepper's `added` step, as a pasted
/// subscription link lands it.
Future<void> _openAddedStep(WidgetTester tester) async {
  await pumpPanelHost(
    tester,
    mode: ShellMode.desktopSimple,
    overrides: [detailsOverride(spellboxDetails())],
  );
  final flow = AddConfigFlow(
    addSubscription:
        (_, {onCreated, cancelled}) async => Ok(FirstFetchLanded(_summary)),
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
    deleteSubscription: (_) async => const Ok(null),
    readLink: (text) async => ImportedSubscription(text.trim()),
  );
  final host = tester.element(find.byKey(const Key('panel-host-body')));
  unawaited(showAddConfigPanel(host, flow: flow));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byType(TextField),
    'https://spellbox.io/sub/8f3ac91e2b7d',
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(_labels.submit));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Finder get _done => find.ancestor(
  of: find.text(_labels.done),
  matching: find.byType(GlitchButton),
);

/// The colour the Done button's box paints.
Color? _doneFill(WidgetTester tester) =>
    surfaceFillAround(tester, find.text(_labels.done));

final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// The colour the frame holds at [at], in logical pixels.
Future<Color> _paintedAt(WidgetTester tester, Offset at) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & const Size(900, 730));
    final bytes = (await image.toByteData())!;
    final index = (at.dy.round() * image.width + at.dx.round()) * 4;
    return Color.fromARGB(
      bytes.getUint8(index + 3),
      bytes.getUint8(index),
      bytes.getUint8(index + 1),
      bytes.getUint8(index + 2),
    );
  }))!;
}

void main() {
  setUpAll(loadAppFonts);

  group('the added step in the desktop drawer', () {
    testWidgets('Done paints the kit\'s secondary in each state', (
      tester,
    ) async {
      await _openAddedStep(tester);
      final colors = tester.element(_done).tokens.colors;
      expect(_doneFill(tester)?.a, 0, reason: 'at rest: no fill');

      final pointer = await hoverOver(tester, _done);
      expect(_doneFill(tester), colors.surface, reason: 'hover');
      await pointer.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      final press = await tester.startGesture(tester.getCenter(_done));
      await tester.pumpAndSettle();
      expect(_doneFill(tester), colors.surface2, reason: 'pressed');
      await press.cancel();
      await tester.pumpAndSettle();
    }, variant: _windows);

    testWidgets('Done tints nothing while its hover outline fades in', (
      tester,
    ) async {
      await _openAddedStep(tester);
      final colors = tester.element(_done).tokens.colors;
      final left = tester.getTopLeft(_done);
      final probe = Offset(left.dx + 24, tester.getCenter(_done).dy);

      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(tester.getCenter(_done));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      // Read off the painted frame: the fill is a colour mid-fade, and the
      // outline's shadows once showed through it as a pink wash.
      final painted = await _paintedAt(tester, probe);
      for (final (channel, ceiling) in [
        (painted.r, colors.surface2.r),
        (painted.g, colors.surface2.g),
        (painted.b, colors.surface2.b),
      ]) {
        expect(channel, lessThanOrEqualTo(ceiling + 0.03));
      }
    }, variant: _windows);

    testWidgets('the drawer is the one scroller with one scrollbar', (
      tester,
    ) async {
      await _openAddedStep(tester);

      final scrollables = find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.byType(Scrollable),
      );
      final scrollbars = find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.byType(Scrollbar),
      );
      expect(scrollables, findsOneWidget);
      expect(scrollbars, findsOneWidget);
    }, variant: _windows);
  });
}
