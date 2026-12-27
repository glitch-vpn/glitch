// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/play_home.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/l10n/country_names.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_segmented_form.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/standard_choice_row.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/updates/app_update.dart';
import 'package:glitch/data/vpn/hotspot_service.dart';
import 'package:glitch/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch/features/connection_info/presentation/inspector_toolbar.dart';
import 'package:glitch/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch/features/connection_info/presentation/logs_view.dart';
import 'package:glitch/features/connection_info/presentation/record_details.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/address_rows.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/country_strip.dart';
import 'package:glitch/features/home/presentation/phone_home_layout.dart';
import 'package:glitch/features/home/presentation/play_home.dart';
import 'package:glitch/features/home/presentation/play_status_head.dart';
import 'package:glitch/features/home/presentation/subscription_summary.dart';
import 'package:glitch/features/home/presentation/supported_formats.dart';
import 'package:glitch/features/home/presentation/tv/tv_subscription_details.dart';
import 'package:glitch/features/hotspot/presentation/hotspot_screen.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/about_tab.dart';
import 'package:glitch/features/settings/presentation/advanced_routing.dart';
import 'package:glitch/features/settings/presentation/app_update_row.dart';
import 'package:glitch/features/settings/presentation/new_group_panel.dart';
import 'package:glitch/features/settings/presentation/routing_groups_list.dart';
import 'package:glitch/features/settings/presentation/settings_controls.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_hotspot_service.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/hotspot_host.dart';
import '../../support/pump_screen.dart';
import '../../support/routing_fixtures.dart';
import '../../support/subscription_details_fixture.dart';

final _now = DateTime(2026, 8, 26, 13, 4);
final _server = savedServer(1, 'Frankfurt', countryCode: 'de');
final _provider = ProviderWithServers(
  provider: subscriptionProvider(1, 'Example'),
  servers: [_server, savedServer(2, 'London', countryCode: 'gb')],
);
final _routing = StandardProjection.read(
  groups: [ruleGroupWithRules(isDefault: true)],
  mode: CatchAll.proxyAll,
  appKind: RuleKind.app,
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a settings control moves only when a word cannot fit', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const title = 'Configuration settings';
    var presses = 0;
    for (final (width, below) in [(360.0, false), (260.0, true)]) {
      await pumpScreen(
        tester,
        Center(
          child: SizedBox(
            width: width,
            child: GlitchSettingsRow(
              label: title,
              control: SizedBox(
                width: 120,
                child: GlitchButton.secondary(
                  label: 'OK',
                  onPressed: () => presses++,
                ),
              ),
            ),
          ),
        ),
      );
      final label = find.text(title);
      final button = find.byType(GlitchButton);
      expect(
        tester.getTopLeft(button).dy >= tester.getBottomLeft(label).dy,
        below,
      );
      final paragraph = tester.renderObject<RenderParagraph>(label);
      _expectWholeWords(paragraph);
      if (!below) {
        expect(
          tester.getSize(label).height,
          greaterThan(tester.getSize(button).height),
        );
      }
      if (below) {
        expect(tester.getTopRight(button).dx, tester.getTopRight(label).dx);
        await tester.tap(button);
        expect(presses, 1);
      }
    }
  });

  for (final locale in [AppLocale.en, AppLocale.ru, AppLocale.de]) {
    for (final scale in [1.4, 2.0]) {
      if (locale != AppLocale.en) {
        testWidgets(
          '${locale.languageCode} text ×$scale keeps button row titles whole',
          (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await _checkSettingsButtons(tester, locale);
          },
        );
      }
      testWidgets('${locale.languageCode} text ×$scale keeps whole lines', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = inMemoryStore();
        final vpn = FakeVpnService();
        final problems = <String>[];
        for (final shell in [ShellMode.mobile, ShellMode.desktopSimple]) {
          await tester.pumpWidget(const SizedBox.shrink());
          await pumpScreen(
            tester,
            _Places(locale),
            mode: shell,
            size: Size(shell.frame.width, 2500),
            locale: locale,
            settle: false,
            tickersEnabled: true,
            raster: false,
            overrides: [
              ...homeOverrides(vpn: vpn, db: database, groups: [_provider]),
              homeControllerProvider.overrideWith(
                () => SelectedHomeController(SelectedServer(_server.id)),
              ),
              standardRoutingProvider.overrideWith(
                (ref) => Stream.value(_routing),
              ),
              routingControllerProvider.overrideWith(
                StaticRoutingController.new,
              ),
            ],
          );
          await pumpFrames(tester);
          await _checkPlaces(tester, problems);
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      });
    }
  }
}

Future<void> _checkSettingsButtons(
  WidgetTester tester,
  AppLocale locale,
) async {
  await tester.runAsync(() => LocaleSettings.setLocale(locale));
  final words = locale.buildSync();
  for (final shell in [ShellMode.mobile, ShellMode.desktopSimple]) {
    final desktop = shell.isDesktopScope;
    final width = desktop ? shell.frame.width : 360.0;
    var diagnostics = 0;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) {
          final metrics = context.tokens.metrics;
          return Padding(
            padding: EdgeInsetsDirectional.only(
              start:
                  desktop
                      ? metrics.rail + metrics.spacingLg
                      : metrics.spacingMd,
              end: desktop ? metrics.spacingLg : metrics.spacingMd,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppUpdateGroup(),
                ProviderScope(
                  overrides: [
                    appUpdateViewProvider.overrideWithValue(
                      const AppUpdateView(
                        waiting: WaitingVersion('2.0.0', security: false),
                      ),
                    ),
                  ],
                  child: const AppUpdateGroup(),
                ),
                SupportGroup(onCollectDiagnostics: () => diagnostics++),
              ],
            ),
          );
        },
      ),
      mode: shell,
      locale: locale,
      size: Size(width, 800),
    );
    final about = words.settings.about;
    _checkButtonRow(
      tester,
      about.update.checkNow,
      words.notification.channelUpdates,
    );
    _checkButtonRow(
      tester,
      about.update.whatsNew,
      words.notification.channelUpdates,
    );
    _checkButtonRow(tester, about.collectDiagnostics, about.support);
    await tester.tap(find.text(about.collectDiagnostics));
    expect(diagnostics, 1);
  }

  final hotspot = FakeHotspotService.supported(
    snapshot: hotspotSnapshot(
      devices: [hotspotTestDevices.first, hotspotTestDevices.last],
    ),
  );
  for (final (width, hasRail) in [
    (360.0, false),
    (ShellMode.desktopSimple.frame.width, true),
  ]) {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpScreen(
      tester,
      Builder(
        builder:
            (context) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: hasRail ? context.tokens.metrics.rail : 0,
              ),
              child: const HotspotScreen(),
            ),
      ),
      mode: ShellMode.desktopSimple,
      locale: locale,
      size: Size(width, 1000),
      hotspot: hotspot,
      overrides: hotspotOverrides(),
      // The hotspot's stored settings arrive on a Riverpod stream.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    _checkButtonRow(tester, words.hotspot.share, words.hotspot.title);
    _checkButtonRow(
      tester,
      words.hotspot.block,
      hotspotTestDevices.first.name!,
    );
    _checkButtonRow(
      tester,
      words.hotspot.unblock,
      hotspotTestDevices.last.name!,
    );
    hotspot.snapshot.value = hotspotSnapshot(
      status: const HotspotStatus(HotspotPhase.failed),
    );
    await pumpFrames(tester);
    _checkButtonRow(tester, words.hotspot.retry, words.hotspot.title);
    hotspot.snapshot.value = hotspotSnapshot(
      devices: [hotspotTestDevices.first, hotspotTestDevices.last],
    );
  }

  await tester.pumpWidget(const SizedBox.shrink());
  await pumpScreen(
    tester,
    const TvSubscriptionDetails(providerId: 1, name: 'Example'),
    mode: ShellMode.television,
    locale: locale,
    overrides: [
      ...homeOverrides(vpn: FakeVpnService(), groups: [_provider]),
      detailsOverride(spellboxDetails()),
    ],
  );
  _checkButtonRow(
    tester,
    words.serverSelection.update,
    words.subscriptionDetails.row.updated,
  );
}

void _checkButtonRow(WidgetTester tester, String button, String title) {
  final control = find.text(button);
  final row = find.ancestor(
    of: control,
    matching: find.byType(GlitchSettingsRow),
  );
  expect(row, findsOneWidget);
  expect(tester.widget<GlitchSettingsRow>(row).control, isNotNull);
  final label = find.descendant(of: row, matching: find.text(title));
  _expectWholeWords(tester.renderObject<RenderParagraph>(label));
}

void _expectWholeWords(RenderParagraph paragraph) {
  final label = paragraph.text.toPlainText();
  for (final word in RegExp(r'[^\s-]+').allMatches(label)) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: word.start, extentOffset: word.end),
    );
    expect(
      boxes.map((box) => box.top).toSet(),
      hasLength(1),
      reason: '"${word.group(0)}" breaks in "$label"',
    );
  }
}

class _Places extends ConsumerWidget {
  const _Places(this.locale);

  final AppLocale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shell = context.shellMode;
    final desktop = shell.isDesktopScope;
    final tokens = context.tokens;
    final translations = context.t;
    final metrics = tokens.metrics;
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
      child: child,
    );
    final toolbarText = Text(
      '${translations.logs.search}\n${translations.logs.search}',
      style: tokens.typography.body,
    );
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConnectionStatus(
            mode: shell,
            status: translations.home.status.notConnected,
            location: _server.name,
          ),
          ConnectionStatus(
            mode: shell,
            status: translations.home.status.notConnected,
            isError: true,
            killSwitchHolds: true,
          ),
          if (desktop)
            const PlayStatusHead.desktop(play: SizedBox.square(dimension: 40))
          else
            const SizedBox(
              height: 630,
              child: PlayHome(layout: PlayHomeLayout.phone),
            ),
          inset(const SupportGroup(onCollectDiagnostics: _noop)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: desktop ? 0 : PhoneHomeLayout.columnInset,
            ),
            child: SubscriptionStatusBar(
              mode: shell,
              status: const SubscriptionStatus(
                providerName: 'Example',
                usage: SubscriptionUsage(used: 10 * gb, total: 20 * gb),
                deadline: DeadlineOnDate(
                  dateLabel: '24.08.2026',
                  kind: DeadlineKind.expiry,
                  tone: DeadlineTone.calm,
                ),
              ),
            ),
          ),
          inset(
            SubscriptionSummary(
              group: const ProviderGroupKey(1),
              subscription: subscriptionWithProvider(
                lastSuccessAt: _now,
                trafficUp: 10 * gb,
                trafficTotal: 20 * gb,
              ),
              serverCount: 12,
              onMeasurePings: _noop,
              refreshing: false,
              onRefresh: _noop,
            ),
          ),
          inset(
            SizedBox(
              height: 200,
              child: CountryServerList(
                isChosen: (_) => false,
                key: const ValueKey('country-heading'),
                layout: CountryListLayout(
                  countries: [
                    CountryServers(
                      code: 'gb',
                      name: countryName('gb', locale.flutterLocale),
                      servers: [_server],
                    ),
                  ],
                  scale: metrics.scale,
                  rowHeight: metrics.listRowTall,
                  headHeight: CountryHead.listHeightIn(context),
                ),
                controller: ScrollController(),
                room: 0,
                rowBuilder: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          GlitchButton.link(
            label: translations.addConfig.formats.toggle,
            onPressed: _noop,
          ),
          const SupportedFormats(open: true, onToggle: _noop),
          TlsFingerprintRow(
            value: null,
            names: const ['chrome'],
            onChanged: (_) {},
          ),
          if (!desktop) const SizedBox(height: 220, child: LogsView()),
          if (desktop) ...[
            const LogsToolbar(),
            const InspectorToolbar(),
            InfoToolbar(children: [toolbarText]),
            TabletInfoToolbar(children: [toolbarText]),
          ] else
            SizedBox(height: 240, child: TouchInspectorBody(onSelect: (_) {})),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width:
                  desktop ? AdvancedRouting.groupsColumn * metrics.scale : null,
              child: UngroupedSettings(preferences: preferences()),
            ),
          ),
          DetailField(
            label: translations.record.component,
            child: Text('Xray', style: tokens.typography.code),
          ),
          const StandardRoutingBody(onOpenMode: _noop),
          TextButton(
            onPressed: () => showScalePanel(context, ref, current: 1),
            child: const Text('Open scale'),
          ),
          TextButton(
            onPressed: () => showNewGroup(context, ref),
            child: const Text('Open group'),
          ),
        ],
      ),
    );
  }
}

void _noop() {}

Future<void> _checkPlaces(WidgetTester tester, List<String> problems) async {
  final context = tester.element(find.byType(_Places));
  final shell = context.shellMode;
  final translations = context.t;
  final desktop = shell.isDesktopScope;
  final routing = translations.settings.routing;
  final support = translations.settings.about;
  Finder inside(Type type, Finder matching) =>
      find.descendant(of: find.byType(type), matching: matching);
  void check(String name, Finder scope, {bool singleLine = false}) =>
      _checkText(scope, '$shell $name', problems, singleLine: singleLine);

  for (final type in [
    ConnectionStatus,
    PlayStatusHead,
    SubscriptionStatusBar,
    SubscriptionSummary,
    TlsFingerprintRow,
    if (desktop) ...[InfoToolbar, TabletInfoToolbar] else CountryStrip,
  ]) {
    check('$type', find.byType(type));
  }
  check('country heading', find.byKey(const ValueKey('country-heading')));
  check('link', find.text(translations.addConfig.formats.toggle));
  check('log level', find.text(translations.logs.level));
  check('log search', find.text(translations.logs.search));
  // No choice of any switch on the page is shortened by an ellipsis.
  for (final switchElement
      in find
          .byWidgetPredicate((widget) => widget is SegmentedSwitch)
          .evaluate()) {
    final paragraphs = find.descendant(
      of: find.byElementPredicate((element) => element == switchElement),
      matching: find.byType(RichText),
    );
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      paragraphs,
    )) {
      if (paragraph.didExceedMaxLines) {
        problems.add(
          '$shell switch choice "${paragraph.text.toPlainText()}" is cut',
        );
      }
    }
  }
  if (!desktop) {
    check('recording button', find.text(translations.inspector.startRecording));
  }
  check('Inspector search', find.text(translations.inspector.search));
  check('record caption', find.text(translations.record.component));
  check('No rules', find.text(routing.noRules));
  check('Catch All', find.text(routing.catchAll.title), singleLine: true);
  check(
    'Catch All choice',
    inside(UngroupedSettings, find.text(routing.ruleOutcome.direct)),
  );
  check('Support label', find.text(support.support), singleLine: true);
  check('Support button', find.text(support.collectDiagnostics));

  await _open(tester, 'Open scale');
  final rows = find.byType(StandardChoiceRow);
  for (final stop in interfaceScaleStops) {
    final label = find.text(interfaceScaleName(stop));
    final value = find.descendant(of: rows, matching: label);
    final row = find.ancestor(of: value, matching: rows);
    final sample = find.descendant(of: row, matching: find.text('Aa'));
    final paragraph = tester.renderObject<RenderParagraph>(sample);
    final glyphs =
        paragraph
            .getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 2),
            )
            .single;
    final sampleRight = paragraph.localToGlobal(Offset(glyphs.right, 0)).dx;
    final gap = tester.getRect(value).left - sampleRight;
    if (gap < 1) {
      problems.add(
        '$shell Interface scale $stop has a gap of ${gap.toStringAsFixed(1)} px',
      );
    }
  }
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await pumpFrames(tester);
  await _open(tester, 'Open group');
  check('copy rules', find.text(routing.newGroup.fromGroup));
}

Future<void> _open(WidgetTester tester, String label) async {
  final opener = find.text(label);
  await tester.ensureVisible(opener);
  await tester.pump();
  await tester.tap(opener);
  await pumpFrames(tester, frames: 12);
}

void _checkText(
  Finder scope,
  String place,
  List<String> problems, {
  bool singleLine = false,
}) {
  final elements = [
    ...scope.evaluate(),
    ...find.descendant(of: scope, matching: find.byType(Text)).evaluate(),
  ];
  final paragraphs =
      elements
          .where((element) => element.widget is Text)
          .map((element) => element.renderObject)
          .whereType<RenderParagraph>()
          .toSet();
  if (paragraphs.isEmpty) problems.add('$place: text was not laid out');
  for (final paragraph in paragraphs) {
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
      maxLines: paragraph.maxLines,
      ellipsis: paragraph.overflow == TextOverflow.ellipsis ? '\u2026' : null,
    )..layout(maxWidth: paragraph.constraints.maxWidth);
    final cut = painter.height - paragraph.size.height;
    final wrapped = singleLine && painter.computeLineMetrics().length > 1;
    painter.dispose();
    final label = paragraph.text.toPlainText();
    if (cut > 0.5) {
      problems.add('$place: "$label" cut ${cut.toStringAsFixed(1)} px');
    }
    if (wrapped) problems.add('$place: "$label" wrapped');
  }
}
