// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_effects.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_header.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_segmented.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/measure_line_width.dart';
import 'package:glitch/core/ui/pinned_edges_layout.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/geo/geo_downloads.dart';
import 'package:glitch/data/net/no_servers.dart';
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
import '../../support/geo_downloads.dart';
import '../../support/no_servers_store.dart';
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
      ...NoServersStore().overrides,
    ],
  );
  final fetching = Completer<Result<FirstFetch, RepositoryFailure>>();
  final flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) =>
            fail('no link is replaced'),
    addSubscription: (_, {onCreated, cancelled, letThrough}) => fetching.future,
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
  await pumpFrames(tester);
  await tester.tap(add);
  await pumpFrames(tester);
  fetching.complete(
    const Ok(
      FirstFetchFailed(
        1,
        NoServers(
          NoServersReason.providerDown,
          failure: FetchFailure(
            FetchFailureKind.serverUnavailable,
            status: 503,
          ),
        ),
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

/// Every text of [container] stands whole on lines of its own height.
void _expectWholeLines(WidgetTester tester, Type container) {
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.descendant(
      of: find.byType(container),
      matching: find.byType(RichText),
    ),
  )) {
    expect(
      text.size.height,
      // An icon's box is not a whole number of pixels.
      greaterThan(text.getMinIntrinsicHeight(text.size.width) - 1),
      reason: text.text.toPlainText(),
    );
  }
}

Future<void> _pumpMimic(
  WidgetTester tester,
  AppLocale locale, {
  bool readable = true,
  double scale = 1,
}) async {
  useSmallPhone(tester);
  await pumpScreen(
    tester,
    Material(
      child: SafeArea(
        child: SingleChildScrollView(
          // The phone page's own inset.
          padding: EdgeInsets.symmetric(horizontal: 16 * scale),
          child: GlitchSettingsGroup(
            children: [
              SettingsMimic(
                key: ValueKey(scale),
                readIdentity:
                    () async =>
                        readable
                            ? LauncherIdentity.glitch
                            : throw PlatformException(code: 'unavailable'),
                selectIdentity: (identity) async => identity,
              ),
            ],
          ),
        ),
      ),
    ),
    size: smallPhoneSize,
    scale: scale,
    locale: locale,
    // The row reads the app in use before it rings a tile.
    tickersEnabled: true,
  );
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

    testWidgets('the keyboard takes the header of Add configuration away and '
        'leaves the field, Paste and a way down to Add, $name', (tester) async {
      await _openAddConfig(tester, locale);
      await raiseKeyboard(tester);

      final editor = tester.widget<EditableText>(find.byType(EditableText));
      expect(editor.focusNode.hasFocus, isTrue, reason: 'the caret stays');
      final sheet = tester.getRect(find.byType(GlitchSheet));
      final field = tester.getRect(find.byType(GlitchField));
      final context = tester.element(find.byType(GlitchField));
      final metrics = context.tokens.metrics;
      expect(
        field.top - sheet.top,
        closeTo(
          metrics.spacingXs +
              GlitchSheet.handleHeight * metrics.scale +
              metrics.spacingSm,
          0.5,
        ),
      );
      expect(
        field.height,
        GlitchField.minimumCodeLines *
                lineHeightOf(context, context.tokens.typography.code) +
            2 * GlitchField.textVerticalPadding * metrics.scale,
      );
      final labels = locale.translations.addConfig;
      final paste = find.widgetWithText(
        GlitchButton,
        locale.translations.accessibility.paste,
      );
      expect(paste.hitTestable(), findsOneWidget);

      await expectInReach(tester, _buttonsIn(GlitchSheet));
      await expectInReach(
        tester,
        find.widgetWithText(GlitchButton, labels.submit),
      );
      await expectInReach(tester, find.text(labels.title));
    });

    testWidgets(
      'no servers opens on why and keeps its buttons in reach, $name',
      (tester) async {
        await _openAddConfig(tester, locale, fetchFails: true);
        final why = find.text(
          locale.translations.addConfig.failure.serverUnavailable(status: 503),
        );
        expect(why.hitTestable(), findsOneWidget);
        await expectInReach(tester, _buttonsIn(GlitchSheet));
      },
    );

    testWidgets('a routing profile keeps its name and Add in reach and its '
        'lines apart, $name', (tester) async {
      await _openRoutingImport(tester, locale);
      _expectWholeLines(tester, RoutingImportBody);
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
          groups: [
            ruleGroupWithRules(
              geoipUrl: typedGeoipUrl,
              rules: [
                routingRule(
                  1,
                  RuleKind.geoip,
                  'ru',
                  RuleOutcome.direct,
                  geoFileHeld: false,
                ),
              ],
            ),
          ],
          geoipTransfer: const GeoTransfer(
            received: 12 * 1024 * 1024,
            total: 32 * 1024 * 1024,
          ),
        ),
        // Riverpod rebuilds the async rows on a ticker, and the page's loader
        // never settles.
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

      expect(
        tester.testTextInput.isVisible,
        isFalse,
        reason: 'the dialog takes the caret, and the keyboard goes with it',
      );
      await expectInReach(tester, _buttonsIn(GlitchDialog));
      expect(
        PrimaryScrollController.of(
          tester.element(find.byType(GlitchDialog)),
        ).hasClients,
        isFalse,
        reason: 'two routes would hold one controller',
      );
    });

    testWidgets('a failed read of the disguise fits its page, $name', (
      tester,
    ) async {
      for (final scale in [1.0, 1.5]) {
        await _pumpMimic(tester, locale, readable: false, scale: scale);
        expectNothingCut(tester, find.byType(GlitchButton));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Mimic keeps its apps and the question in reach, $name', (
      tester,
    ) async {
      await _pumpMimic(tester, locale);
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

  group('a sheet as the keyboard goes', () {
    const size = Size(390, 640);
    const keyboard = 440.0;

    Future<void> openForm(WidgetTester tester) async {
      final input = TextEditingController();
      addTearDown(input.dispose);
      await pumpPanelHost(tester, size: size);
      await showPanelOverHost(
        tester,
        builder:
            (_) => GlitchPanelContent(
              title: 'Form',
              body: Column(
                children: [
                  GlitchField(
                    type: GlitchFieldType.appInput,
                    controller: input,
                  ),
                  const SizedBox(height: 900),
                ],
              ),
            ),
      );
    }

    Future<void> setKeyboard(WidgetTester tester, double height) async {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      await tester.pumpAndSettle();
    }

    testWidgets('keeps the field first in view under the returned header', (
      tester,
    ) async {
      await openForm(tester);
      await setKeyboard(tester, keyboard);
      expect(find.text('Form').hitTestable(), findsNothing);

      await setKeyboard(tester, 0);
      final header = tester.getRect(find.byType(GlitchContainerHeader));
      final field = tester.getRect(find.byType(GlitchField));
      final metrics = tester.element(find.byType(GlitchField)).tokens.metrics;
      expect(field.top - header.bottom, closeTo(metrics.spacingSm, 0.5));
    });

    testWidgets('stays where the person scrolled it while still short', (
      tester,
    ) async {
      await openForm(tester);
      await setKeyboard(tester, keyboard);
      // A touch outside the field would take the caret from it.
      await tester.drag(find.byType(GlitchField), const Offset(0, -150));
      await tester.pumpAndSettle();
      final position =
          tester
              .state<ScrollableState>(
                find
                    .descendant(
                      of: find.byType(CustomScrollView),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              )
              .position;
      final scrolled = position.pixels;

      await setKeyboard(tester, keyboard - 20);
      expect(find.text('Form').hitTestable(), findsNothing);
      expect(position.pixels, scrolled);
    });
  });

  testWidgets('a footer that scrolls leaves a hovered primary whole', (
    tester,
  ) async {
    useSmallPhone(tester);
    await pumpPanelHost(tester, size: smallPhoneSize);
    await showPanelOverHost(
      tester,
      builder:
          (_) => GlitchPanelContent(
            title: 'Title',
            body: const Text('Body'),
            footer: Column(
              children: [
                for (var index = 0; index < 5; index++)
                  GlitchButton.primary(
                    label: 'Action $index',
                    block: true,
                    onPressed: () {},
                  ),
              ],
            ),
          ),
    );
    final viewport = tester.getRect(find.byType(SingleChildScrollView).last);
    final first = tester.getRect(_buttonsIn(GlitchSheet).first);
    final reach = GlitchEffects.buttonPrimaryHoveredReach;
    expect(first.left - viewport.left, greaterThanOrEqualTo(reach));
    expect(first.top - viewport.top, greaterThanOrEqualTo(reach));
    expect(viewport.right - first.right, greaterThanOrEqualTo(reach));

    await tester.ensureVisible(_buttonsIn(GlitchSheet).last);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    final last = tester.getRect(_buttonsIn(GlitchSheet).last);
    expect(viewport.bottom - last.bottom, greaterThanOrEqualTo(reach));
  });

  testWidgets('a header that scrolled is pinned again once it is shorter', (
    tester,
  ) async {
    final headerHeight = StateProvider<double>((ref) => 100);
    await tester.pumpWidget(
      ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              height: 200,
              child: PinnedEdgesLayout(
                bodyMinHeight: PinnedEdgesLayout.minimumBody,
                header: Consumer(
                  builder:
                      (context, ref, _) =>
                          SizedBox(height: ref.watch(headerHeight)),
                ),
                body:
                    (context, {required headerScrolls}) =>
                        Text(headerScrolls ? 'scrolls' : 'pinned'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('scrolls'), findsOneWidget);

    ProviderScope.containerOf(tester.element(find.byType(PinnedEdgesLayout)))
        .read(headerHeight.notifier)
        .state = 40;
    await tester.pumpAndSettle();
    expect(find.text('pinned'), findsOneWidget);
  });
}
