// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/settings/presentation/server_pick_body.dart';

import '../../support/fixtures.dart';
import '../../support/home_harness.dart' show serverActivationKeys;
import '../../support/lazy_list_rows.dart';
import '../../support/panel_host.dart';

const _count = 4000;

List<SavedServer> _servers() => [
  for (var index = 0; index < _count; index++)
    savedServer(index + 1, 's${index.toString().padLeft(4, '0')}'),
];

void main() {
  for (final search in [false, true]) {
    testWidgets(
      'a press just as the Settings picker reorders chooses nothing, search $search',
      (tester) async {
        final groups = StreamController<List<ProviderWithServers>>();
        addTearDown(groups.close);
        void show(int ping) => groups.add([
          ProviderWithServers(
            provider: manualProvider,
            servers: [
              savedServer(1, 'Node 1').copyWith(lastPingMs: Value(ping)),
              savedServer(2, 'Node 2').copyWith(lastPingMs: const Value(60)),
            ],
          ),
        ]);
        show(40);
        final picked = <ServerSelection>[];
        await pumpPanelHost(
          tester,
          overrides: [
            configGroupsProvider.overrideWith((ref) => groups.stream),
          ],
        );
        await showPanelOverHost(
          tester,
          builder:
              (_) => GlitchPanelContent.slivers(
                title: 'Servers',
                focusesField: false,
                slivers: [
                  if (search)
                    ProviderPickBody(
                      current: null,
                      onPicked: picked.add,
                      onOpen: (_) {},
                    )
                  else
                    ServerPickBody(
                      providerId: manualProvider.id,
                      current: null,
                      onPicked: picked.add,
                    ),
                ],
              ),
        );
        if (search) {
          await tester.enterText(find.byType(EditableText), 'node');
          await tester.pump();
        }
        final first = tester.getCenter(find.text('Node 1'));
        show(100);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.getRect(find.byType(ServerChoiceRow).first).contains(first),
          isTrue,
        );
        expect(
          tester.getCenter(find.text('Node 2')).dy,
          lessThan(tester.getCenter(find.text('Node 1')).dy),
        );
        await tester.tapAt(first);
        await tester.pump();
        expect(picked, isEmpty);
        await tester.tapAt(first);
        expect(picked, [const SelectedServer(2)]);
        Focus.of(tester.element(find.text('Node 1'))).requestFocus();
        for (final (index, key) in serverActivationKeys.indexed) {
          await tester.pump();
          picked.clear();
          show(index.isEven ? 40 : 100);
          await tester.pump();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(picked, [const SelectedServer(1)], reason: key.debugName);
        }
      },
    );
  }

  testWidgets(
    'ServerPickBody builds only the rows in view and the keyboard reaches the last',
    (tester) async {
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: _servers()),
      ]);

      await pumpPanelHost(
        tester,
        overrides: [configGroupsProvider.overrideWith((ref) => groups.stream)],
      );

      await showPanelOverHost(
        tester,
        settle: false,
        builder:
            (_) => GlitchPanelContent.slivers(
              title: manualProvider.name,
              focusesField: false,
              slivers: [
                ServerPickBody(
                  providerId: manualProvider.id,
                  current: null,
                  onPicked: (_) {},
                ),
              ],
            ),
      );
      await tester.pump();

      _expectInView(tester);
      expect(find.text('s0000'), findsOneWidget);
      expect(find.text('s3999'), findsNothing);

      final built = _builtNames(tester);
      await _focusRow(tester, find.byType(ServerChoiceRow).last);
      final stepped = await _arrowDown(tester);
      expect(built.contains(stepped), isFalse);

      await _scrollToEnd(tester);
      expect(find.text('s3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 's3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'ProviderPickBody search builds only the matching rows in view',
    (tester) async {
      await pumpPanelHost(
        tester,
        overrides: [
          configGroupsProvider.overrideWith(
            (ref) => Stream.value([
              ProviderWithServers(
                provider: manualProvider,
                servers: _servers(),
              ),
            ]),
          ),
        ],
      );
      await showPanelOverHost(
        tester,
        settle: false,
        builder:
            (_) => GlitchPanelContent.slivers(
              title: 'Choose a provider',
              focusesField: false,
              slivers: [
                ProviderPickBody(
                  current: null,
                  onPicked: (_) {},
                  onOpen: (_) {},
                ),
              ],
            ),
      );
      await tester.pump();

      await tester.enterText(find.byType(EditableText), 's');
      await tester.pump();
      expect(find.text('s0000'), findsOneWidget);
      expect(find.text('s3999'), findsNothing);
      _expectInView(tester);

      await _scrollToEnd(tester);
      expect(find.text('s3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 's3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets('the desktop picker drawer tabs to the first and last row', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 48; index++)
        savedServer(index + 1, 'p${index.toString().padLeft(2, '0')}'),
    ];
    await pumpPanelHost(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: [
        configGroupsProvider.overrideWith(
          (ref) => Stream.value([
            ProviderWithServers(provider: manualProvider, servers: servers),
          ]),
        ),
      ],
    );
    await showPanelOverHost(
      tester,
      settle: false,
      builder:
          (_) => GlitchPanelContent.slivers(
            title: manualProvider.name,
            focusesField: false,
            slivers: [
              ServerPickBody(
                providerId: manualProvider.id,
                current: null,
                onPicked: (_) {},
              ),
            ],
          ),
    );
    await tester.pump();
    expect(find.byType(GlitchDrawer), findsOneWidget);
    expect(find.text('p00'), findsOneWidget);

    await _focusRow(tester, _drawerClose);
    await _shiftTab(tester);
    for (var pump = 0; pump < 40 && _focusedName() != 'p47'; pump++) {
      await tester.pump();
    }
    expect(_focusedName(), 'p47');
  });
}

void _expectInView(WidgetTester tester) {
  expectRowsFitTheViewport(
    tester,
    rows: find.byType(ServerChoiceRow),
    total: _count,
    strideOf:
        (row) =>
            (row.renderObject! as RenderBox).size.height +
            row.tokens.metrics.listGap,
  );
}

Set<String> _builtNames(WidgetTester tester) => {
  for (final element in find.byType(ServerChoiceRow).evaluate())
    (element.widget as ServerChoiceRow).name,
};

ScrollPosition _position(WidgetTester tester) =>
    scrollPositionOf(tester, find.byType(ServerChoiceRow));

Future<void> _scrollToEnd(WidgetTester tester) =>
    jumpUntilVisible(tester, _position(tester), 's3999');

Future<void> _retreatAndReach(WidgetTester tester, String name) async {
  final element = tester.element(find.byType(ServerChoiceRow).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat = cacheSpan(viewport);
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
  expect(find.text(name), findsNothing);

  await _focusRow(tester, find.byType(ServerChoiceRow).last);
  String? focused;
  for (var step = 0; step < 50 && focused != name; step++) {
    focused = await _arrowDown(tester);
  }
  expect(focused, name);
}

Future<void> _focusRow(WidgetTester tester, Finder target) =>
    focusInside(tester, target);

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
  ServerChoiceRow? row;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is ServerChoiceRow) {
      row = widget;
      return false;
    }
    return true;
  });
  return row?.name;
}

Finder get _drawerClose => find.descendant(
  of: find.byType(GlitchDrawer),
  matching: find.bySemanticsLabel('Close'),
);

Future<void> _shiftTab(WidgetTester tester) => shiftTab(tester);
