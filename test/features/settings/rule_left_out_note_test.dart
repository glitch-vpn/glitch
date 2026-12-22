// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/painting.dart' show Offset, Size;
import 'package:flutter/rendering.dart' show RenderBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/data_providers.dart' show configGroupsProvider;
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart'
    show RoutingRuleView;
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing.entryLeftOut;

  Future<void> pumpRow(
    WidgetTester tester, {
    required ShellMode mode,
    required RuleSupportState support,
    VpnEngine? engine,
    RoutingRuleView? view,
    AppLocale locale = AppLocale.en,
    Size size = const Size(600, 120),
  }) => pumpScreen(
    tester,
    RuleRow(
      view:
          view ??
          ruleView(1, RuleKind.domain, 'example.com', RuleOutcome.reject),
      support: support,
      engine: engine,
      checked: false,
      showCheckbox: mode.isDesktopScope,
      onToggle: () {},
      onLongPress: () {},
      onTap: () {},
      onDelete: () {},
      onEdit: () {},
    ),
    mode: mode,
    size: size,
    locale: locale,
    overrides: [
      configGroupsProvider.overrideWith(
        (ref) => Stream.value(const <ProviderWithServers>[]),
      ),
    ],
  );

  testWidgets('an app rule a proxy leaves out names the mode', (tester) async {
    await pumpRow(
      tester,
      mode: ShellMode.mobile,
      support: RuleSupportState.requiresTunnel,
      view: ruleView(1, RuleKind.app, 'com.example.app', RuleOutcome.direct),
    );
    expect(find.text(labels.proxy), findsOneWidget);
  });

  for (final (engine, name) in [
    (VpnEngine.xray, 'Xray-Core'),
    (VpnEngine.mihomo, 'Mihomo'),
  ]) {
    for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
      testWidgets(
        'a rule $name ignores says so on $mode',
        (tester) async {
          await pumpRow(
            tester,
            mode: mode,
            support: RuleSupportState.notCarried,
            engine: engine,
          );

          expect(find.text(labels.engine(engine: name)), findsOneWidget);
          expect(find.text(labels.android), findsNothing);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );
    }
  }

  testWidgets(
    'a rule the engine carries has no note',
    (tester) async {
      await pumpRow(
        tester,
        mode: ShellMode.desktopAdvanced,
        support: RuleSupportState.supported,
        engine: VpnEngine.xray,
      );

      expect(find.textContaining('Not supported'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('a stored value the form would refuse says so', (tester) async {
    await pumpRow(
      tester,
      mode: ShellMode.mobile,
      support: RuleSupportState.supported,
      view: ruleView(
        1,
        RuleKind.ip,
        '010.0.0.0/8',
        RuleOutcome.reject,
        isMalformed: true,
      ),
    );

    expect(
      find.text(AppLocale.en.translations.settings.routing.invalid.other),
      findsOneWidget,
    );
  });

  testWidgets(
    'Android keeps its own note',
    (tester) async {
      await pumpRow(
        tester,
        mode: ShellMode.mobile,
        support: RuleSupportState.notCarried,
        engine: VpnEngine.xray,
      );

      expect(find.text(labels.android), findsOneWidget);
      expect(find.text(labels.engine(engine: 'Xray-Core')), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  final chainView = ruleView(
    1,
    RuleKind.domain,
    'example.com',
    RuleOutcome.route,
    target: const RouteTarget.chain([
      RouteHop(serverId: 1, label: 'Entry'),
      RouteHop(serverId: 2, label: 'Exit'),
    ]),
  );

  for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    testWidgets(
      'a chain the engine cannot carry names the engine on $mode',
      (tester) async {
        await pumpRow(
          tester,
          mode: mode,
          support: RuleSupportState.notCarried,
          engine: VpnEngine.xray,
          view: chainView,
        );

        expect(
          find.text(labels.chainEngine(engine: 'Xray-Core')),
          findsOneWidget,
        );
        expect(find.text(labels.engine(engine: 'Xray-Core')), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  }

  testWidgets(
    'a chain the engine carries has no note',
    (tester) async {
      await pumpRow(
        tester,
        mode: ShellMode.mobile,
        support: RuleSupportState.supported,
        engine: VpnEngine.xray,
        view: chainView,
      );

      expect(find.textContaining('Chain not supported'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  for (final locale in [AppLocale.es, AppLocale.de]) {
    for (final (mode, size) in [
      (ShellMode.mobile, const Size(360, 160)),
      (ShellMode.desktopAdvanced, const Size(480, 160)),
    ]) {
      testWidgets(
        'the chain note in ${locale.languageCode} wraps whole on $mode',
        (tester) async {
          await pumpRow(
            tester,
            mode: mode,
            support: RuleSupportState.notCarried,
            engine: VpnEngine.xray,
            view: chainView,
            locale: locale,
            size: size,
          );

          final note = locale.translations.settings.routing.entryLeftOut
              .chainEngine(engine: 'Xray-Core');
          expect(find.text(note), findsOneWidget);
          expect(tester.takeException(), isNull);
          final box = tester.renderObject<RenderBox>(find.text(note));
          expect(
            box.localToGlobal(Offset(box.size.width, 0)).dx,
            lessThanOrEqualTo(size.width),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );
    }
  }
}
