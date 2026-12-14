// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/presentation/app_choice_row.dart';
import 'package:glitch/features/settings/presentation/app_picker_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/panel_host.dart';

/// The goldens show a handful of apps, so they cannot see that a long list
/// builds only the rows inside the fixed box, or that an icon is decoded only
/// for a row that was built.
const _count = 600;

/// A 1×1 PNG, shared by every row. [Image.memory] is what decodes it, so a
/// row that was not built holds no [Image].
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, //
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, //
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
  0x42, 0x60, 0x82,
]);

List<PickableApp> _apps() => [
  for (var index = 0; index < _count; index++)
    PickableApp(
      value: 'app.$index',
      label: 'App ${index.toString().padLeft(3, '0')}',
      subtitle: 'app.$index',
      iconKey: 'app.$index',
    ),
];

class _ListedPicker extends AppPickerController {
  _ListedPicker(this.apps, this.icons);

  List<PickableApp> apps;
  final Map<String, Uint8List> icons;

  @override
  AppPickerState build() => AppPickerReady(apps: apps, icons: icons);

  void renameFirst(String label) {
    final first = apps.first;
    apps = [
      PickableApp(
        value: first.value,
        label: label,
        subtitle: first.subtitle,
        iconKey: first.iconKey,
      ),
      ...apps.skip(1),
    ];
    state = AppPickerReady(apps: apps, icons: icons);
  }
}

void main() {
  testWidgets(
    'the app picker builds the rows in the box and the keyboard reaches the last',
    (tester) async {
      final apps = _apps();
      final picker = _ListedPicker(apps, {
        for (final app in apps) app.iconKey: _png,
      });
      await pumpPanelHost(
        tester,
        overrides: [appPickerControllerProvider.overrideWith(() => picker)],
      );
      await showPanelOverHost(
        tester,
        settle: false,
        builder:
            (context) => GlitchPanelContent(
              title: context.t.settings.routing.chooseApps,
              icon: context.tokens.icons.selectApp,
              body: AppPickerBody(onSelected: (_) {}),
            ),
      );

      final first = _measure(tester);
      final notifier =
          ProviderScope.containerOf(
                tester.element(find.byType(AppPickerBody)),
              ).read(appPickerControllerProvider.notifier)
              as _ListedPicker;
      notifier.renameFirst('Renamed');
      await tester.pump();
      final renamed = _measure(tester);

      expect(find.text('Renamed'), findsOneWidget);
      expect(find.text('App 599'), findsNothing);
      expect(first.rows, lessThan(first.bound));
      expect(first.icons, greaterThan(0));
      expect(first.icons, lessThanOrEqualTo(first.rows));
      expect(renamed.rows, lessThan(renamed.bound));
      expect(renamed.icons, lessThanOrEqualTo(renamed.rows));

      await _scrollToEnd(tester);
      expect(find.text('App 599'), findsOneWidget);
      final atEnd = _measure(tester);
      expect(atEnd.rows, lessThan(atEnd.bound));

      await _retreat(tester);
      expect(find.text('App 599'), findsNothing);
      await _focusRow(tester, find.byType(AppChoiceRow).last);
      String? focused;
      for (var step = 0; step < 80 && focused != 'App 599'; step++) {
        focused = await _tab(tester);
      }
      expect(focused, 'App 599');

      await _scrollToStart(tester);
      await _focusRow(tester, find.byType(AppChoiceRow).first);
      await _shiftTab(tester);
      expect(_focusedApp(), isNull);
      expect(
        _focusHolds(
          tester
              .element(find.byType(AppPickerBody))
              .t
              .settings
              .routing
              .appPicker
              .hideSystemApps,
        ),
        isTrue,
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

({int rows, int icons, int bound}) _measure(WidgetTester tester) {
  final rows = find.byType(AppChoiceRow);
  final count = rows.evaluate().length;
  final icons =
      find
          .descendant(
            of: find.byType(AppPickerBody),
            matching: find.byType(Image),
          )
          .evaluate()
          .length;
  final element = tester.element(rows.first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final tile = tester.renderObject<RenderBox>(rows.first);
  final stride = tile.size.height + element.tokens.metrics.listGap;
  const cacheExtent = RenderAbstractViewport.defaultCacheExtent;
  const rowsOfSlack = 6;
  final bound =
      ((viewport.size.height + cacheExtent * 2) / stride).ceil() + rowsOfSlack;
  return (rows: count, icons: icons, bound: bound);
}

ScrollPosition _position(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byType(AppChoiceRow).first)).position;

Future<void> _scrollToEnd(WidgetTester tester) async {
  final position = _position(tester);
  for (
    var step = 0;
    step < 30 && find.text('App 599').evaluate().isEmpty;
    step++
  ) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
}

Future<void> _scrollToStart(WidgetTester tester) async {
  _position(tester).jumpTo(0);
  await tester.pump();
}

Future<void> _retreat(WidgetTester tester) async {
  final element = tester.element(find.byType(AppChoiceRow).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat =
      viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
}

Future<void> _focusRow(WidgetTester tester, Finder target) async {
  final element = tester.element(target);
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

Future<String?> _tab(WidgetTester tester) async {
  final before = _focusedApp();
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  String? name = before;
  for (var pump = 0; pump < 12 && (name == null || name == before); pump++) {
    await tester.pump();
    name = _focusedApp();
  }
  return name;
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

String? _focusedApp() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  AppChoiceRow? row;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is AppChoiceRow) {
      row = widget;
      return false;
    }
    return true;
  });
  return row?.app.label;
}

bool _focusHolds(String text) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  var found = false;
  void visit(Element element) {
    final widget = element.widget;
    if (widget is Text && widget.data == text) found = true;
    if (!found) element.visitChildren(visit);
  }

  visit(context as Element);
  return found;
}

bool _contains(BuildContext ancestor, BuildContext descendant) {
  if (ancestor == descendant) return true;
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
