// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/provider_pick_sheet.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';

const _count = 4000;
final _now = DateTime.utc(2026, 8, 26);

List<SavedServer> _servers() => [
  for (var index = 0; index < _count; index++)
    savedServer(index + 1, 'n${index.toString().padLeft(4, '0')}'),
];

void main() {
  testWidgets(
    'K11 builds the rows in view and the keyboard reaches the last',
    (tester) async {
      final servers = _servers();
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: servers),
      ]);

      await pumpPanelHost(
        tester,
        overrides: homeOverrides(
          vpn: FakeVpnService(),
          groupsStream: groups.stream,
        ),
      );

      final first = Stopwatch()..start();
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: manualProvider.name,
          focusesField: false,
          slivers: [
            ServerChoiceBody(
              group: ProviderGroupKey(manualProvider.id),
              now: _now,
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
      );
      var pumps = 0;
      while (find.text('n0000').evaluate().isEmpty && pumps < 40) {
        await tester.pump(const Duration(milliseconds: 100));
        pumps++;
      }
      first.stop();
      final firstTiles = _tileCount();
      // ignore: avoid_print
      print(
        'MEASURE first ms=${first.elapsedMilliseconds} '
        'tiles=$firstTiles '
        'first=${find.text('n0000').evaluate().length} '
        'last=${find.text('n3999').evaluate().length} pumps=$pumps',
      );
      _expectInView(tester);
      expect(find.text('n0000'), findsOneWidget);
      expect(find.text('n3999'), findsNothing);

      final built = _builtNames(tester);
      await _focusTile(tester, find.byType(ServerChoiceTile).last);
      final stepped = await _arrowDown(tester);
      expect(built.contains(stepped), isFalse);

      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');

      final saved = [
        servers.first.copyWith(lastPingMs: const Value(12)),
        ...servers.skip(1),
      ];
      final rebuild = Stopwatch()..start();
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: saved),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      rebuild.stop();
      final rebuildTiles = _tileCount();
      // ignore: avoid_print
      print(
        'MEASURE rebuild ms=${rebuild.elapsedMilliseconds} '
        'tiles=$rebuildTiles',
      );
      _expectInView(tester);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'K10 search builds the matching rows in view',
    (tester) async {
      await _pumpChoice(tester);
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: 'Choose a provider',
          focusesField: false,
          slivers: [
            ProviderChoiceBody(
              now: _now,
              onOpen: (_) {},
              onDetails: (_) {},
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
      );
      await _search(tester);
      _expectInView(tester);
      expect(find.text('n3999'), findsNothing);
      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'K42 search builds the matching rows in view',
    (tester) async {
      await _pumpChoice(tester);
      await _show(
        tester,
        (_) => GlitchPanelContent.slivers(
          title: 'Choose a provider',
          focusesField: false,
          slivers: [ProviderPickBody(onPicked: () {})],
        ),
      );
      await _search(tester);
      _expectInView(tester);
      expect(find.text('n3999'), findsNothing);
      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

Future<void> _pumpChoice(WidgetTester tester) => pumpPanelHost(
  tester,
  overrides: homeOverrides(
    vpn: FakeVpnService(),
    groups: [
      ProviderWithServers(provider: manualProvider, servers: _servers()),
    ],
  ),
);

Future<void> _show(WidgetTester tester, GlitchPanelBuilder builder) async {
  await showPanelOverHost(tester, settle: false, builder: builder);
  await tester.pump();
}

Future<void> _search(WidgetTester tester) async {
  await tester.enterText(find.byType(EditableText), 'n');
  await tester.pump();
  expect(find.text('n0000'), findsOneWidget);
}

int _tileCount() => find.byType(ServerChoiceTile).evaluate().length;

/// The rows a viewport can have built: the visible box, the cache on both
/// sides of it, and a few rows of slack for a head or a partial row.
void _expectInView(WidgetTester tester) {
  final tiles = find.byType(ServerChoiceTile);
  final count = tiles.evaluate().length;
  expect(count, greaterThan(0));
  final element = tester.element(tiles.first);
  final viewport = element.findAncestorRenderObjectOfType<RenderViewportBase>();
  expect(viewport, isNotNull);
  final height = viewport!.size.height;
  expect(height.isFinite, isTrue);
  final tile = tester.renderObject<RenderBox>(tiles.first);
  final stride =
      tile.size.height + tester.element(tiles.first).tokens.metrics.listGap;
  expect(stride, greaterThan(0));
  final cacheExtent = RenderAbstractViewport.defaultCacheExtent;
  // A head, a separator and a row that is only partly in the cache.
  const rowsOfSlack = 6;
  final bound = ((height + cacheExtent * 2) / stride).ceil() + rowsOfSlack;
  expect(bound, lessThan(_count ~/ 10));
  expect(count, lessThan(bound));
}

Set<String> _builtNames(WidgetTester tester) => {
  for (final element in find.byType(ServerChoiceTile).evaluate())
    (element.widget as ServerChoiceTile).server.name,
};

ScrollPosition _position(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byType(ServerChoiceTile).first)).position;

Future<void> _scrollToEnd(WidgetTester tester) async {
  final position = _position(tester);
  for (
    var step = 0;
    step < 30 && find.text('n3999').evaluate().isEmpty;
    step++
  ) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
}

Future<void> _retreatAndReach(WidgetTester tester, String name) async {
  final element = tester.element(find.byType(ServerChoiceTile).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  // Past the cache on both sides of the viewport, so the last row is not built.
  final retreat =
      viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
  expect(find.text(name), findsNothing);

  await _focusTile(tester, find.byType(ServerChoiceTile).last);
  String? focused;
  for (var step = 0; step < 50 && focused != name; step++) {
    focused = await _arrowDown(tester);
  }
  expect(focused, name);
}

Future<void> _focusTile(WidgetTester tester, Finder tile) async {
  final element = tester.element(tile);
  final scope = Focus.maybeOf(element, scopeOk: true)?.nearestScope;
  expect(scope, isNotNull);
  FocusNode? node;
  var top = double.infinity;
  for (final candidate in scope!.traversalDescendants) {
    final context = candidate.context;
    if (context == null ||
        !candidate.canRequestFocus ||
        candidate.skipTraversal) {
      continue;
    }
    if (!_contains(element, context)) continue;
    final dy = candidate.rect.top;
    if (dy < top) {
      top = dy;
      node = candidate;
    }
  }
  expect(node, isNotNull);
  node!.requestFocus();
  await tester.pump();
}

Future<String?> _arrowDown(WidgetTester tester) async {
  final before = _focusedName();
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
  String? name = before;
  for (var pump = 0; pump < 12 && (name == null || name == before); pump++) {
    await tester.pump();
    name = _focusedName();
  }
  return name;
}

String? _focusedName() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  ServerChoiceTile? tile;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is ServerChoiceTile) {
      tile = widget;
      return false;
    }
    return true;
  });
  return tile?.server.name;
}

bool _contains(BuildContext ancestor, BuildContext descendant) {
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
