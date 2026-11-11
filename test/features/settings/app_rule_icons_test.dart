// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

const _telegram = 'org.telegram.messenger';

final _artwork = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

class _PickerWithArtwork extends AppPickerController {
  @override
  AppPickerState build() => AppPickerReady(
    apps: const [
      PickableApp(
        value: _telegram,
        label: 'Telegram',
        subtitle: _telegram,
        iconKey: _telegram,
      ),
    ],
    icons: {_telegram: _artwork},
  );
}

bool _drawsArtwork(Widget widget) =>
    widget is Image &&
    widget.image is MemoryImage &&
    (widget.image as MemoryImage).bytes == _artwork;

void main() {
  setUpAll(loadAppFonts);

  testWidgets("an app rule in the rules list draws the app's icon", (
    tester,
  ) async {
    final projection = StandardProjection.read(
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
      groups: [
        ruleGroupWithRules(
          rules: [routingRule(1, RuleKind.app, _telegram, RuleOutcome.direct)],
        ),
      ],
    );
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: StandardRoutingBody(onOpenMode: () {}),
        ),
      ),
      overrides: [
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        standardRoutingProvider.overrideWith((ref) => Stream.value(projection)),
        installedAppLabelsProvider.overrideWith(
          (ref) async => {_telegram: 'Telegram'},
        ),
        installedAppIconProvider(
          _telegram,
        ).overrideWith((ref) async => _artwork),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    expect(find.byWidgetPredicate(_drawsArtwork), findsOneWidget);
  });

  testWidgets("the Add rule picker draws each app's icon", (tester) async {
    final labels = AppLocale.en.buildSync().settings.routing;
    final host = await pumpPanelHost(
      tester,
      overrides: [
        appPickerControllerProvider.overrideWith(_PickerWithArtwork.new),
      ],
    );
    final projection = StandardProjection.read(
      mode: CatchAll.proxyAll,
      appKind: RuleKind.app,
      groups: [ruleGroupWithRules()],
    );

    unawaited(
      showAddRuleWizard(host.context, host.ref, projection: projection),
    );
    await pumpFrames(tester);
    await tester.tap(find.text(labels.entryKind.app).last);
    await pumpFrames(tester);

    expect(find.byWidgetPredicate(_drawsArtwork), findsOneWidget);
  });
}
