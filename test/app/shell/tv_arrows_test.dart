// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_tab_strip.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';
import '../../support/tv_harness.dart';

const _arrows = [
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
];

typedef _Path = List<LogicalKeyboardKey>;

/// What the page of the route on top offers the D-pad: the controls Tab stops
/// on, a control being a node with none under it, and not the navigation.
List<FocusNode> _controls() {
  final scope = FocusManager.instance.primaryFocus!.nearestScope!;
  return [
    for (final node in scope.traversalDescendants)
      if (node is! FocusScopeNode &&
          node.traversalDescendants.isEmpty &&
          node.context != null &&
          !node.rect.isEmpty &&
          !(node.debugLabel ?? '').startsWith('pill'))
        node,
  ];
}

/// Puts the page back as it stood when a replay of arrows began. Flutter keeps
/// the way the arrows came by group, so that the opposite arrow retraces it; a
/// jump of the focus by code leaves that way stale, which a remote's thumb
/// never does. A path also ends elsewhere once the page has scrolled.
void _restartReplay(WidgetTester tester) {
  for (final element in find.byType(Scrollable).evaluate()) {
    ((element as StatefulElement).state as ScrollableState).position.jumpTo(0);
  }
  final scope = FocusManager.instance.primaryFocus!.nearestScope!;
  for (final element in find.byType(FocusTraversalGroup).evaluate()) {
    (element.widget as FocusTraversalGroup).policy.invalidateScopeData(scope);
  }
}

/// Every control an arrow path from [start] leads to, each by the shortest
/// path found. A path is replayed from [start] each time, so what is reached is
/// what a thumb on the remote reaches, and the focus's own memory of where it
/// came from never leads a press back.
Future<Map<FocusNode, _Path>> _reachByArrows(
  WidgetTester tester,
  FocusNode start,
) async {
  Future<FocusNode> follow(_Path path) async {
    start.requestFocus();
    await pumpFrames(tester, frames: 2);
    _restartReplay(tester);
    await pressKeys(tester, path);
    return FocusManager.instance.primaryFocus!;
  }

  // A press leads from where the focus stands and from how it got there, so a
  // control is expanded along every one of the first few paths that reach it.
  final reached = <FocusNode, _Path>{start: const []};
  final pathsTaken = <FocusNode, int>{start: 1};
  final pending = <(FocusNode, _Path)>[(start, const [])];
  while (pending.isNotEmpty) {
    final (from, fromPath) = pending.removeAt(0);
    for (final arrow in _arrows) {
      final path = [...fromPath, arrow];
      final node = await follow(path);
      if (node.context == null) continue;
      final taken = pathsTaken[node] ?? 0;
      if (taken >= 3) continue;
      pathsTaken[node] = taken + 1;
      reached.putIfAbsent(node, () => path);
      pending.add((node, path));
    }
  }
  return reached;
}

late void Function() _openAddConfig;

Future<void> _pumpShell(WidgetTester tester) async {
  await pumpHome(
    tester,
    root: Consumer(
      builder: (context, ref, _) {
        _openAddConfig = () => showAddConfig(context, ref);
        return const HomeShell();
      },
    ),
    mode: ShellMode.television,
    overrides: homeOverrides(
      db: inMemoryStore(),
      vpn: FakeVpnService(),
      groups: tvGroups(),
      subscriptions: tvSubscriptions(),
    ),
  );
}

Future<void> _goTo(WidgetTester tester, ShellDestination target) async {
  final steps = ShellDestination.of(ShellMode.television).indexOf(target);
  await pressKeys(tester, [
    LogicalKeyboardKey.arrowUp,
    for (var step = 0; step < steps; step++) LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.select,
  ]);
  await pumpFrames(tester);
  // OK enters the page; a replay of arrows starts from the navigation.
  FocusManager.instance.rootScope.descendants
      .firstWhere((node) => node.debugLabel == 'pill $target')
      .requestFocus();
  await pumpFrames(tester, frames: 2);
}

bool _inTabStrip(FocusNode node) =>
    TabStop(node, node.rect).elementOf<GlitchTabStrip>() != null;

void _expectAllReached(
  Iterable<FocusNode> controls,
  Map<FocusNode, _Path> reached,
) {
  expect(
    [
      for (final node in controls)
        if (!reached.containsKey(node)) '${node.rect}',
    ],
    isEmpty,
    reason: 'controls no arrow leads to',
  );
}

/// Walks a page of tabs: the first is reached by arrows and chosen with OK,
/// the others are chosen the same way from where the focus stands, and every
/// control of what each shows is reached by arrows from the navigation.
Future<void> _expectEveryTabReached(WidgetTester tester) async {
  final entry = FocusManager.instance.primaryFocus!;
  final tabs =
      (await _reachByArrows(
          tester,
          entry,
        )).entries.where((reach) => _inTabStrip(reach.key)).toList()
        ..sort((a, b) => a.key.rect.left.compareTo(b.key.rect.left));
  expect(tabs, hasLength(greaterThan(1)));

  entry.requestFocus();
  await pumpFrames(tester, frames: 2);
  _restartReplay(tester);
  await pressKeys(tester, tabs.first.value);
  expect(_inTabStrip(FocusManager.instance.primaryFocus!), isTrue);

  final pages = <String>[];
  for (var index = 0; index < tabs.length; index++) {
    if (index > 0) {
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    }
    await pressKeys(tester, [LogicalKeyboardKey.select]);
    await pumpFrames(tester, frames: 12);

    final tab = FocusManager.instance.primaryFocus!;
    final shown = _controls().where((node) => !_inTabStrip(node)).toList();
    _expectAllReached(shown, await _reachByArrows(tester, entry));
    pages.add([for (final node in shown) node.rect].toString());

    // The tab chosen has moved the page under the focus, so the strip is
    // entered again by code to choose the next tab by an arrow.
    final strip =
        _controls().where(_inTabStrip).toList()
          ..sort((a, b) => a.rect.left.compareTo(b.rect.left));
    strip[index].requestFocus();
    await pumpFrames(tester, frames: 2);
    expect(tab.context, isNotNull);
  }
  expect(pages.toSet(), hasLength(greaterThan(1)), reason: 'OK chose no tab');
}

void _tvTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) => underAndroid(() => body(tester)));
}

void main() {
  setUpAll(loadAppFonts);

  _tvTest('arrows reach every tab and control of Info', (tester) async {
    // The desktop toolbar is wider than the television's column.
    await OverflowCollector().collecting(() async {
      await _pumpShell(tester);
      await _goTo(tester, ShellDestination.info);

      await _expectEveryTabReached(tester);
    });
  });

  _tvTest('arrows reach every control of the add-config drawer', (
    tester,
  ) async {
    await _pumpShell(tester);
    _openAddConfig();
    await pumpFrames(tester, frames: 12);

    final entry = FocusManager.instance.primaryFocus!;
    final reached = await _reachByArrows(tester, entry);
    _expectAllReached(_controls(), reached);
  });
}
