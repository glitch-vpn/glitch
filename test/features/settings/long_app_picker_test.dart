// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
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

import '../../support/lazy_list_rows.dart';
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

      final first = _expectFitAndCount(tester);
      final notifier =
          ProviderScope.containerOf(
                tester.element(find.byType(AppPickerBody)),
              ).read(appPickerControllerProvider.notifier)
              as _ListedPicker;
      notifier.renameFirst('Renamed');
      await tester.pump();
      final renamed = _expectFitAndCount(tester);

      expect(find.text('Renamed'), findsOneWidget);
      expect(find.text('App 599'), findsNothing);
      expect(first.icons, greaterThan(0));
      expect(first.icons, lessThanOrEqualTo(first.rows));
      expect(renamed.icons, lessThanOrEqualTo(renamed.rows));

      await jumpUntilVisible(tester, _position(tester), 'App 599');
      expect(find.text('App 599'), findsOneWidget);
      _expectFitAndCount(tester);

      await retreatPastCache(tester, find.byType(AppChoiceRow));
      expect(find.text('App 599'), findsNothing);
      await focusInside(tester, find.byType(AppChoiceRow).last);
      String? focused;
      for (var step = 0; step < 80 && focused != 'App 599'; step++) {
        focused = await _tab(tester);
      }
      expect(focused, 'App 599');

      await _scrollToStart(tester);
      await focusInside(tester, find.byType(AppChoiceRow).first);
      await shiftTab(tester);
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

/// The rows built and the icons decoded, once the rows are seen to fit the
/// viewport and its cache.
({int rows, int icons}) _expectFitAndCount(WidgetTester tester) {
  final rows = find.byType(AppChoiceRow);
  expectRowsFitTheViewport(
    tester,
    rows: rows,
    total: _count,
    strideOf:
        (row) =>
            (row.renderObject! as RenderBox).size.height +
            row.tokens.metrics.listGap,
  );
  final icons =
      find
          .descendant(
            of: find.byType(AppPickerBody),
            matching: find.byType(Image),
          )
          .evaluate()
          .length;
  return (rows: rows.evaluate().length, icons: icons);
}

ScrollPosition _position(WidgetTester tester) =>
    scrollPositionOf(tester, find.byType(AppChoiceRow));

Future<void> _scrollToStart(WidgetTester tester) async {
  _position(tester).jumpTo(0);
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
