// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_header.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_segmented.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_result.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/settings/application/add_rule_flow.dart';
import 'package:glitch/features/settings/application/geo_settings_controller.dart';
import 'package:glitch/features/settings/application/routing_import_flow.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/routing_import_panel.dart';
import 'package:glitch/features/settings/presentation/settings_mimic.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/diagnostics_run.dart';
import '../../support/fake_link_opener.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/small_phone.dart';
import '../../support/standard_routing_host.dart';

const _link = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';

Finder _buttonsIn(Type container) => find.descendant(
  of: find.byType(container),
  matching: find.byType(GlitchButton),
);

/// Opens K7's sheet with a link pasted, and with [fetchFails] presses Add and
/// answers the first fetch with a failure.
Future<void> _openAddConfig(
  WidgetTester tester,
  AppLocale locale, {
  bool fetchFails = false,
}) async {
  useSmallPhone(tester);
  final host = await pumpPanelHost(
    tester,
    size: smallPhoneSize,
    locale: locale,
    overrides: [
      configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
    ],
  );
  final fetching = Completer<Result<FirstFetch, RepositoryFailure>>();
  final flow = AddConfigFlow(
    addSubscription: (_, {onCreated, cancelled}) => fetching.future,
    deleteSubscription: (_) async => const Ok(null),
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
    readLink: (text) async => ImportedSubscription(text.trim()),
    openSender: FakeLinkOpener.sending(const Err(LinkPeerNotReached())).opener,
    scanner: FakeQrScanner([const ScannerReady()]),
    scanHost: QrScanHost(),
  );
  unawaited(showAddConfigPanel(host.context, flow: flow));
  await pumpFrames(tester);
  await tester.enterText(find.byType(TextField), _link);
  await pumpFrames(tester);
  if (!fetchFails) return;

  final add = find.widgetWithText(
    GlitchButton,
    locale.translations.addConfig.submit,
  );
  await tester.ensureVisible(add);
  await tester.tap(add);
  await pumpFrames(tester);
  fetching.complete(
    const Ok(
      FirstFetchFailed(
        1,
        FetchFailure(FetchFailureKind.serverUnavailable, status: 503),
      ),
    ),
  );
  await pumpFrames(tester);
}

Future<void> _openAddRule(WidgetTester tester, AppLocale locale) async {
  useSmallPhone(tester);
  final host = await pumpPanelHost(
    tester,
    size: smallPhoneSize,
    locale: locale,
  );
  final projection = StandardProjection.read(
    mode: CatchAll.proxyAll,
    appKind: RuleKind.app,
    groups: [ruleGroupWithRules()],
  );
  unawaited(showAddRuleWizard(host.context, host.ref, projection: projection));
  await pumpFrames(tester);
  await tester.tap(
    find.text(locale.translations.settings.routing.entryKind.site).last,
  );
  await pumpFrames(tester);
}

Future<void> _openMimic(WidgetTester tester, AppLocale locale) async {
  useSmallPhone(tester);
  await pumpScreen(
    tester,
    Material(
      child: SafeArea(
        child: SingleChildScrollView(
          child: GlitchSettingsGroup(
            children: [
              SettingsMimic(
                readIdentity: () async => LauncherIdentity.glitch,
                selectIdentity: (identity) async => identity,
              ),
            ],
          ),
        ),
      ),
    ),
    size: smallPhoneSize,
    locale: locale,
    tickersEnabled: true,
  );
  await tester.tap(find.text(locale.translations.settings.mimic.title));
  await tester.pumpAndSettle();
}

Future<void> _openRoutingImport(WidgetTester tester, AppLocale locale) async {
  useSmallPhone(tester);
  final host = await pumpPanelHost(
    tester,
    size: smallPhoneSize,
    locale: locale,
  );
  unawaited(
    showRoutingImportPanel(
      host.context,
      flow: RoutingImportFlow(
        link: const RoutingLinkImport(
          profileName: 'Spellbox routing',
          rules: [
            RuleSpec(
              kind: RuleKind.geoip,
              value: 'ru',
              outcome: RuleOutcome.direct,
            ),
          ],
          geoipUrl: 'https://cdn.example.com/geo/geoip.dat',
          geositeUrl: 'https://cdn.example.com/geo/geosite.dat',
          dnsServers: [],
          dnsDirectServers: [],
          domainStrategy: null,
        ),
        create: (_, _) async => const Ok(1),
      ),
      onAdded: () {},
    ),
  );
  await pumpFrames(tester);
}

// A golden draws a frame-sized container with no bars and no keyboard, and
// cannot tell whether a button under them could be scrolled out.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in smallPhoneLocales) {
    final name = locale.languageCode;

    testWidgets('Add rule keeps its choice and Add in reach, $name', (
      tester,
    ) async {
      await _openAddRule(tester, locale);
      final choices = find.descendant(
        of: find.byType(GlitchSegmented<AddRuleAction>),
        matching: find.byType(Text),
      );
      expect(choices, findsNWidgets(2));
      Future<void> expectAllInReach() async {
        for (final part in [
          find.byType(TextField),
          choices,
          _buttonsIn(GlitchSheet),
        ]) {
          await expectInReach(tester, part);
        }
      }

      await expectAllInReach();
      await raiseKeyboard(tester);
      await expectAllInReach();
    });

    testWidgets('a failed fetch keeps Delete and Keep in reach, $name', (
      tester,
    ) async {
      await _openAddConfig(tester, locale, fetchFails: true);
      await expectInReach(tester, _buttonsIn(GlitchSheet));
    });

    testWidgets('a routing profile keeps its name and Add in reach, $name', (
      tester,
    ) async {
      await _openRoutingImport(tester, locale);
      await expectInReach(tester, find.byType(TextField));
      await expectInReach(tester, _buttonsIn(GlitchSheet));
    });

    testWidgets('the counts of a diagnostics run fit the screen, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpScreen(
        tester,
        SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DiagnosticsSummary(
                run: sampleRun(
                  failures: {
                    for (final (index, kind)
                        in DiagnosticFailureKind.values.indexed)
                      index: kind,
                  },
                ),
              ),
            ),
          ),
        ),
        size: smallPhoneSize,
        locale: locale,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a geo file\'s bar and size go under its words, $name', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpScreen(
        tester,
        Material(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StandardRoutingBody(onOpenMode: () {}),
            ),
          ),
        ),
        size: smallPhoneSize,
        locale: locale,
        overrides: standardRoutingOverrides(
          projection: StandardProjection.read(
            mode: CatchAll.proxyAll,
            appKind: RuleKind.app,
            groups: [
              ruleGroupWithRules(
                rules: [
                  routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct),
                ],
              ),
            ],
          ),
          geoipDownload: const GeoDownload(
            received: 12 * 1024 * 1024,
            total: 32 * 1024 * 1024,
          ),
        ),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      final labels = locale.translations.settings.routing;
      final words = tester.getRect(find.text(labels.geo.downloading));
      final size = tester.getRect(
        find.text(labels.entryStatus.progress(done: 12, total: 32)),
      );
      final bar = tester.getRect(find.byType(LinearProgressIndicator));
      expect(bar.top, greaterThanOrEqualTo(words.bottom));
      expect(bar.left, words.left);
      expect(bar.width, greaterThanOrEqualTo(24));
      expect(size.center.dy, closeTo(bar.center.dy, 0.5));
    });

    testWidgets('a dialog over the keyboard keeps its answers in reach, '
        '$name', (tester) async {
      await _openAddConfig(tester, locale);
      await raiseKeyboard(tester);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      await expectInReach(tester, _buttonsIn(GlitchDialog));
      expect(
        PrimaryScrollController.of(
          tester.element(find.byType(GlitchDialog)),
        ).hasClients,
        isFalse,
        reason: 'two routes would hold one controller',
      );
    });

    testWidgets('Mimic keeps its apps and the question in reach, $name', (
      tester,
    ) async {
      await _openMimic(tester, locale);
      expectNothingCut(tester, find.byType(ThumbnailTile));
      final app = find.text(locale.translations.settings.mimic.camera);
      await expectInReach(tester, app);
      await tester.tap(app);
      await tester.pumpAndSettle();
      await expectInReach(tester, _buttonsIn(GlitchDialog));
      expectNothingCut(tester, find.byType(GlitchContainerTitle));
      final confirm = locale.translations.settings.mimic.confirm.action;
      final cancel = locale.translations.common.cancel;
      expect(
        tester.getRect(find.widgetWithText(GlitchButton, confirm)).bottom,
        lessThan(tester.getRect(find.widgetWithText(GlitchButton, cancel)).top),
      );
    });
  }
}
