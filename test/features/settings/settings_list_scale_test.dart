// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/app_picker_panel.dart';
import 'package:glitch/features/settings/presentation/routing_groups_list.dart';
import 'package:glitch/features/settings/presentation/server_pick_body.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

const _longTitle = 'Work sites and the office network for the whole company';
const _shortTitle = 'Ada';
const _longProvider =
    'Northwind Connectivity Provider With A Very Long Display Name';
const _longScope = '$_longProvider servers, $_shortTitle servers';
const _longServer = 'alpha long endpoint name for the first provider';
const _shortServer = 'alpha';
const _longApp = 'Example Bank Business Payments and Cards';
const _longPackage = 'com.example.bank.business.payments.cards.international';
const _shortApp = 'Map';
const _shortPackage = 'm.app';

const _scales = [1.0, 1.6, 2.0];
const _shells = [
  ShellMode.mobile,
  ShellMode.desktopSimple,
  ShellMode.desktopAdvanced,
];

const _longProviderId = 7;
const _shortProviderId = 8;

// A settings list's second line stays inside its row up to text scale 2, and
// the row stays the height the pages draw at ×1.0. Goldens are drawn at ×1.0,
// so they cannot see the line being cut.
void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'settings lists lay out at text scale 2 without changing the row at 1',
    (tester) async {
      for (final mode in _shells) {
        for (final scale in _scales) {
          final where = '${mode.name} at $scale';

          await _pump(
            tester,
            mode: mode,
            scale: scale,
            width: mode.isDesktopScope ? 256 : 358,
            child: OrderedGroupsList(groups: _groups(), selectedId: 1),
          );
          _expectLaidOut(tester, 'All servers', where);
          _expectLaidOut(tester, _longScope, where);
          if (scale == 1) {
            _expectDesignHeight(
              tester,
              'All servers',
              tall: true,
              where: where,
            );
            _expectDesignHeight(tester, _longScope, tall: true, where: where);
          }

          await _pump(
            tester,
            mode: mode,
            scale: scale,
            width: mode.isDesktopScope ? 504 : 358,
            height: 420,
            child: const ProviderPickBody(
              current: null,
              onPicked: _ignorePick,
              onOpen: _ignoreProvider,
            ),
          );
          _expectLaidOut(tester, '1 server', where);
          _expectLaidOut(tester, '2 servers', where);
          _expectLaidOut(tester, 'Auto', where);
          if (scale == 1) {
            _expectDesignHeight(tester, '1 server', tall: true, where: where);
            _expectDesignHeight(tester, '2 servers', tall: true, where: where);
            _expectDesignHeight(tester, 'Auto', tall: false, where: where);
          }
          await tester.enterText(find.byType(EditableText), 'alpha');
          await pumpFrames(tester, frames: 6);
          _expectLaidOut(tester, _longServer, '$where search');
          _expectLaidOut(tester, _shortServer, '$where search');
          if (scale == 1) {
            _expectDesignHeight(
              tester,
              _longServer,
              tall: true,
              where: '$where search',
            );
            _expectDesignHeight(
              tester,
              _shortServer,
              tall: true,
              where: '$where search',
            );
          }

          await _pump(
            tester,
            mode: mode,
            scale: scale,
            width: mode.isDesktopScope ? 504 : 358,
            height: 420,
            child: const ServerPickBody(
              providerId: _longProviderId,
              current: null,
              onPicked: _ignorePick,
            ),
          );
          _expectLaidOut(tester, _longServer, '$where server pick');
          _expectLaidOut(tester, _shortServer, '$where server pick');
          if (scale == 1) {
            _expectDesignHeight(
              tester,
              _shortServer,
              tall: true,
              where: '$where server pick',
            );
          }

          await _pump(
            tester,
            mode: mode,
            scale: scale,
            width: mode.isDesktopScope ? 504 : 358,
            child: AppPickerBody(onSelected: (_) {}),
          );
          _expectLaidOut(tester, _longPackage, '$where app picker');
          _expectLaidOut(tester, _shortPackage, '$where app picker');
          _expectLaidOut(tester, _longApp, '$where app picker');
          _expectLaidOut(tester, _shortApp, '$where app picker');
          if (scale == 1) {
            _expectDesignHeight(
              tester,
              _longPackage,
              tall: true,
              where: '$where app picker',
            );
            _expectDesignHeight(
              tester,
              _shortPackage,
              tall: true,
              where: '$where app picker',
            );
          }
        }
      }
    },
  );
}

void _ignorePick(Object _) {}

void _ignoreProvider(ConfigProvider _) {}

final _overrides = <Override>[
  configGroupsProvider.overrideWith(
    (ref) => Stream.value([
      ProviderWithServers(
        provider: subscriptionProvider(_longProviderId, _longProvider),
        servers: [
          savedServer(1, _longServer, providerId: _longProviderId),
          savedServer(2, _shortServer, providerId: _longProviderId),
        ],
      ),
      ProviderWithServers(
        provider: subscriptionProvider(_shortProviderId, _shortTitle),
        servers: [savedServer(3, 'alpha spare', providerId: _shortProviderId)],
      ),
    ]),
  ),
  appPickerControllerProvider.overrideWith(_ReadyPicker.new),
];

List<RoutingGroupView> _groups() => [
  RoutingGroupView(
    label: _longTitle,
    serverGroupIds: const {_longProviderId, _shortProviderId},
    rules: const [],
    group: RuleGroup(
      providerContentEdited: false,
      id: 1,
      enabled: true,
      isDefault: false,
      name: _longTitle,
      droppedEntryCount: 0,
      scopedToServerGroups: true,
      position: 0,
    ),
  ),
  RoutingGroupView(
    label: _shortTitle,
    rules: const [],
    group: RuleGroup(
      providerContentEdited: false,
      id: 2,
      enabled: true,
      isDefault: false,
      name: _shortTitle,
      droppedEntryCount: 0,
      scopedToServerGroups: false,
      position: 1,
    ),
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  required ShellMode mode,
  required double scale,
  required double width,
  required Widget child,
  double? height,
}) async {
  await pumpScreen(
    tester,
    Builder(
      builder:
          (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: height,
                child:
                    height == null
                        ? child
                        : CustomScrollView(primary: false, slivers: [child]),
              ),
            ),
          ),
    ),
    mode: mode,
    // The list reads its providers on a frame, and a muted ticker drops that
    // rebuild. Settling would wait on a motion these lists do not finish.
    settle: false,
    tickersEnabled: true,
    overrides: _overrides,
  );
  await pumpFrames(tester, frames: 8);
}

Finder _line(String text) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == text);

void _expectLaidOut(WidgetTester tester, String text, String where) {
  expect(_line(text), findsOneWidget, reason: where);
  expect(tester.takeException(), isNull, reason: where);
}

void _expectDesignHeight(
  WidgetTester tester,
  String text, {
  required bool tall,
  required String where,
}) {
  final metrics = tester.element(_line(text)).tokens.metrics;
  expect(
    _rowHeight(tester, text),
    closeTo(tall ? metrics.listRowTall : metrics.listRow, 0.01),
    reason: where,
  );
}

double _rowHeight(WidgetTester tester, String text) {
  RenderObject? node = tester.renderObject(_line(text));
  while (node != null) {
    if (node is RenderConstrainedBox && node.hasSize) return node.size.height;
    node = node.parent;
  }
  fail('$text is not in a row');
}

class _ReadyPicker extends AppPickerController {
  @override
  AppPickerState build() => const AppPickerReady(
    apps: [
      PickableApp(
        value: _longPackage,
        label: _longApp,
        subtitle: _longPackage,
        iconKey: _longPackage,
      ),
      PickableApp(
        value: _shortPackage,
        label: _shortApp,
        subtitle: _shortPackage,
        iconKey: _shortPackage,
      ),
    ],
    icons: {},
  );
}
