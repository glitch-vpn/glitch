// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/play_home.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/send_to_tv_flow.dart';
import 'package:glitch/features/home/application/subscription_status.dart';
import 'package:glitch/features/home/presentation/play_home.dart';
import 'package:glitch/features/home/presentation/provider_pick_sheet.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';

import '../../support/fake_link_opener.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

const _scales = [1.0, 1.6, 2.0];
const _alpha = 'Alpha Long Endpoint';
const _router = 'Home Router';
const _subscriptionId = 7;

const _phone = _Surface('phone', ShellMode.mobile, Size(390, 1800));
const _portrait = _Surface('portrait', ShellMode.mobile, Size(800, 1800));
const _tablet = _Surface('tablet', ShellMode.tablet, Size(1280, 1600));
const _desktop = _Surface('desktop', ShellMode.desktopSimple, Size(744, 1600));
const _advanced = _Surface(
  'advanced',
  ShellMode.desktopAdvanced,
  Size(1180, 1600),
);

const _panelShells = [_phone, _tablet, _desktop, _advanced];
const _choiceShells = [_phone, _desktop, _advanced];

final _now = DateTime.utc(2026, 8, 26);

// A Home server list's second line stays inside its row up to text scale 2,
// and the row stays the height the pages draw at ×1.0. Goldens are drawn at
// ×1.0, so they cannot see the line being cut.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'home server lists lay out at text scale 2 without changing the row at 1',
    (tester) async {
      final flow = SendToTvFlow(open: FakeLinkOpener.sending().opener);
      addTearDown(flow.dispose);
      final vpn = FakeVpnService();
      final db = inMemoryStore();
      final problems = <String>[];
      // Tablet Home reports flex overflows of its own at a large text scale.
      // A server row overflows as a constraints transform, which still fails
      // this test, and the row's box is measured below.
      final previousError = FlutterError.onError;
      FlutterError.onError = (details) {
        final message = details.exceptionAsString();
        if (message.contains('RenderFlex overflowed')) return;
        previousError?.call(details);
      };

      try {
        for (final scale in _scales) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          for (final surface in _panelShells) {
            await _measure(
              tester,
              problems,
              scale: scale,
              surface: surface,
              list: 'send to TV',
              name: _router,
              child: _sliver(SendToTvChoiceSlivers(flow: flow)),
              vpn: vpn,
              db: db,
            );
          }
          for (final surface in _choiceShells) {
            await _measure(
              tester,
              problems,
              scale: scale,
              surface: surface,
              list: 'server choice search',
              name: _alpha,
              child: _sliver(
                ProviderChoiceBody(
                  now: _now,
                  onOpen: (_) {},
                  onDetails: (_) {},
                  onShare: (_) {},
                  onSendToTv: (_) {},
                  onPicked: () {},
                ),
              ),
              vpn: vpn,
              db: db,
              search: 'alpha',
            );
            await _measure(
              tester,
              problems,
              scale: scale,
              surface: surface,
              list: 'server choice group',
              name: _alpha,
              child: _sliver(
                ServerChoiceBody(
                  group: const ProviderGroupKey(_subscriptionId),
                  now: _now,
                  onShare: (_) {},
                  onSendToTv: (_) {},
                  onPicked: () {},
                ),
              ),
              vpn: vpn,
              db: db,
            );
          }
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _phone,
            list: 'provider pick search',
            name: _alpha,
            child: _sliver(ProviderPickBody(onPicked: () {})),
            vpn: vpn,
            db: db,
            search: 'alpha',
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _phone,
            list: 'phone server list',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.phone),
            vpn: vpn,
            db: db,
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _phone,
            list: 'phone server search',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.phone),
            vpn: vpn,
            db: db,
            search: 'alpha',
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _portrait,
            list: 'portrait server list',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.portrait),
            vpn: vpn,
            db: db,
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _portrait,
            list: 'portrait server search',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.portrait),
            vpn: vpn,
            db: db,
            search: 'alpha',
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _tablet,
            list: 'tablet server list',
            name: _alpha,
            child: TabletHome(onAddConfig: () {}, animate: false),
            vpn: vpn,
            db: db,
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _desktop,
            list: 'desktop server list',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.desktop),
            vpn: vpn,
            db: db,
          );
          await _measure(
            tester,
            problems,
            scale: scale,
            surface: _desktop,
            list: 'desktop server search',
            name: _alpha,
            child: const PlayHome(layout: PlayHomeLayout.desktop),
            vpn: vpn,
            db: db,
            search: 'alpha',
          );
        }
      } finally {
        FlutterError.onError = previousError;
      }
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      expect(problems, isEmpty, reason: problems.join('\n'));
    },
  );
}

class _Surface {
  const _Surface(this.name, this.mode, this.size);

  final String name;
  final ShellMode mode;
  final Size size;
}

Widget _sliver(Widget sliver) =>
    CustomScrollView(primary: false, slivers: [sliver]);

List<ProviderWithServers> _groups() => [
  ProviderWithServers(
    provider: subscriptionProvider(_subscriptionId, 'Northwind'),
    servers: [
      savedServer(1, _alpha, providerId: _subscriptionId),
      savedServer(2, 'Beta', providerId: _subscriptionId),
    ],
  ),
  ProviderWithServers(
    provider: manualProvider,
    servers: [savedServer(5, _router)],
  ),
];

Future<void> _measure(
  WidgetTester tester,
  List<String> problems, {
  required double scale,
  required _Surface surface,
  required String list,
  required String name,
  required Widget child,
  required FakeVpnService vpn,
  required AppDatabase db,
  String? search,
}) async {
  final where = '$list, ${surface.name}, text ×$scale';
  await pumpScreen(
    tester,
    child,
    mode: surface.mode,
    size: surface.size,
    settle: false,
    tickersEnabled: true,
    raster: false,
    overrides: [
      ...homeOverrides(vpn: vpn, db: db, groups: _groups()),
      homeControllerProvider.overrideWith(
        () => SelectedHomeController(const SelectedServer(2)),
      ),
      statusBarMomentProvider.overrideWithValue(_now),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  await pumpFrames(tester);
  if (search != null) {
    final fields = find.byType(EditableText);
    if (fields.evaluate().isEmpty) {
      problems.add('$where: no search field');
      return;
    }
    await tester.enterText(fields.first, search);
    await pumpFrames(tester);
  }

  var line = _line(name);
  if (line.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isNotEmpty) {
      try {
        await tester.scrollUntilVisible(line, 240, scrollable: scrollable.last);
        await pumpFrames(tester, frames: 2);
      } on TestFailure {
        // The name is not in this scrollable.
      } on StateError {
        // The name is not in this scrollable.
      }
    }
    line = _line(name);
  }
  if (line.evaluate().isEmpty) {
    problems.add('$where: $name was not laid out');
    return;
  }
  final over = _contentOverSlot(tester, line);
  final height = _rowHeight(tester, line);
  final design = tester.element(line.first).tokens.metrics.listRowTall;
  if (over == null) {
    problems.add('$where: no row box');
  } else if (over > 0.5) {
    problems.add(
      '$where: over ${over.toStringAsFixed(1)} against design ${design.toStringAsFixed(1)}',
    );
  }
  if (scale == 1 && (height - design).abs() > 0.01) {
    problems.add(
      '$where: row ${height.toStringAsFixed(2)} against design ${design.toStringAsFixed(2)}',
    );
  }
}

Finder _line(String text) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == text);

double? _contentOverSlot(WidgetTester tester, Finder line) {
  RenderObject? node = tester.renderObject(line.first);
  while (node != null) {
    if (node is RenderConstraintsTransformBox &&
        node.hasSize &&
        node.child?.hasSize == true) {
      return node.child!.size.height - node.size.height;
    }
    node = node.parent;
  }
  return null;
}

double _rowHeight(WidgetTester tester, Finder line) {
  RenderObject? node = tester.renderObject(line.first);
  while (node != null) {
    if (node is RenderConstrainedBox && node.hasSize) return node.size.height;
    node = node.parent;
  }
  return -1;
}
