// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/fixed_app_picker.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

class _FakeCore extends Mock implements GlitchVpnCore {}

/// Neither app is in a picker's first page: one is a system app, the other
/// sits past it, and only the per-package lookup can reach them.
class _DeviceWithHiddenApps extends InstalledAppsSource {
  _DeviceWithHiddenApps()
    : super(core: _FakeCore(), platform: RoutingPlatform.android);

  static const labels = {
    'com.android.chrome': 'Chrome',
    'com.example.late': 'Late Arrival',
  };

  @override
  Future<Result<List<PickableApp>, InstalledAppsFailure>> list({
    String? query,
    bool hideSystemApps = true,
  }) async => const Ok([]);

  @override
  Future<String?> label(String package) async => labels[package];

  @override
  Future<Map<String, Uint8List>> icons(List<String> keys) async => {
    for (final key in keys)
      if (labels.containsKey(key)) key: _artwork,
  };
}

const _telegram = 'org.telegram.messenger';

final _artwork = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

bool _drawsArtwork(Widget widget) {
  if (widget is! Image) return false;
  // The icon decodes at the size it is laid out at, which wraps the bytes.
  final image = widget.image;
  final source = image is ResizeImage ? image.imageProvider : image;
  return source is MemoryImage && source.bytes == _artwork;
}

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
        installedAppLabelProvider(
          _telegram,
        ).overrideWith((ref) async => 'Telegram'),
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

  testWidgets(
    'a rule for a system app or one past the picker listing shows its label and icon',
    (tester) async {
      final projection = StandardProjection.read(
        mode: CatchAll.proxyAll,
        appKind: RuleKind.app,
        groups: [
          ruleGroupWithRules(
            rules: [
              routingRule(
                1,
                RuleKind.app,
                'com.android.chrome',
                RuleOutcome.direct,
              ),
              routingRule(
                2,
                RuleKind.app,
                'com.example.late',
                RuleOutcome.direct,
              ),
            ],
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
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences()),
          ),
          standardRoutingProvider.overrideWith(
            (ref) => Stream.value(projection),
          ),
          installedAppsSourceProvider.overrideWithValue(
            _DeviceWithHiddenApps(),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      expect(find.text('Chrome'), findsOneWidget);
      expect(find.text('Late Arrival'), findsOneWidget);
      expect(find.text('com.android.chrome'), findsNothing);
      expect(find.byWidgetPredicate(_drawsArtwork), findsNWidgets(2));
    },
  );

  testWidgets("the Add rule picker draws each app's icon", (tester) async {
    final labels = AppLocale.en.buildSync().settings.routing;
    final host = await pumpPanelHost(
      tester,
      overrides: [
        appPickerControllerProvider.overrideWith(
          () => FixedAppPicker(
            const [
              PickableApp(
                value: _telegram,
                label: 'Telegram',
                subtitle: _telegram,
                iconKey: _telegram,
              ),
            ],
            icons: {_telegram: _artwork},
          ),
        ),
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
