// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/hotspot_text.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_segmented.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/core/ui/glitch_segmented_form.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/tv_settings_rows.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch/features/connection_info/presentation/logs_view.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/features/settings/application/process_picker_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/process_picker_parts.dart';
import 'package:glitch/features/settings/presentation/settings_controls.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/inspector_host.dart';
import '../../support/pump_screen.dart';
import '../../support/subscription_details_fixture.dart';

/// Every screen that holds a segmented switch, at the narrowest width it is
/// given, at the two largest text sizes a phone offers, in the two languages
/// whose labels are the longest: no label is cut, nothing overflows (a
/// Flutter overflow fails the test on its own).
void main() {
  setUpAll(loadAppFonts);

  const locales = [AppLocale.ru, AppLocale.de];
  const scales = [1.4, 2.0];

  void forEachSize(
    String name,
    Future<void> Function(WidgetTester tester, AppLocale locale) body,
  ) {
    for (final locale in locales) {
      for (final scale in scales) {
        testWidgets('$name in ${locale.languageCode} at ×$scale', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await body(tester, locale);
        });
      }
    }
  }

  /// Every label of every switch on screen is shown whole.
  void expectSwitchesWhole(WidgetTester tester, String where) {
    final switches = find.byWidgetPredicate(
      (widget) => widget is SegmentedSwitch,
    );
    expect(switches, findsWidgets, reason: where);
    for (final element in switches.evaluate()) {
      final paragraphs = find.descendant(
        of: find.byElementPredicate((candidate) => candidate == element),
        matching: find.byType(RichText),
      );
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        paragraphs,
      )) {
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: '$where: "${paragraph.text.toPlainText()}" is cut',
        );
      }
    }
  }

  Future<void> pumpWide(
    WidgetTester tester,
    Widget child,
    AppLocale locale, {
    required Size size,
    ShellMode mode = ShellMode.mobile,
    List<Override> overrides = const [],
  }) async {
    await pumpScreen(
      tester,
      Align(alignment: Alignment.topLeft, child: child),
      locale: locale,
      mode: mode,
      size: size,
      overrides: overrides,
      settle: false,
      tickersEnabled: true,
      raster: false,
    );
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    forEachSize('the advanced Routing page and its rule form, $mode', (
      tester,
      locale,
    ) async {
      final repository = recordingRuleRepository();
      await pumpScreen(
        tester,
        framed(advancedRoutingPage()),
        mode: mode,
        locale: locale,
        size: mode == ShellMode.mobile ? const Size(360, 2600) : null,
        overrides: [
          ...advancedRoutingOverrides(
            repository: repository,
            state: routeRoutingState(),
            providers: routeProviders(),
          ),
          offerableKindsProvider.overrideWithValue(const [RuleKind.domain]),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester, frames: 12);
      expectSwitchesWhole(tester, 'the page');

      await tester.tap(
        find.text(locale.translations.settings.routing.addRule).first,
      );
      await pumpFrames(tester, frames: 12);
      expectSwitchesWhole(tester, 'the rule form');
    });
  }

  forEachSize('a subscription\'s update interval', (tester, locale) async {
    await pumpWide(
      tester,
      const SingleChildScrollView(
        child: SubscriptionDetailsBody(providerId: 1),
      ),
      locale,
      size: const Size(360, 2400),
      overrides: [
        ...homeOverrides(vpn: FakeVpnService()),
        detailsOverride(spellboxDetails()),
      ],
    );
    expectSwitchesWhole(tester, 'the details');
  });

  forEachSize('the desktop Engine row', (tester, locale) async {
    await pumpWide(
      tester,
      SizedBox(
        width: ShellMode.desktopSimple.frame.width,
        child: Builder(
          builder:
              (context) => GlitchSettingsGroup(
                children: [
                  GlitchSettingsRow(
                    icon: context.tokens.icons.engine,
                    label: context.t.settings.engine.title,
                    control: const EngineControl(mode: EngineMode.auto),
                  ),
                ],
              ),
        ),
      ),
      locale,
      size: ShellMode.desktopSimple.frame,
      mode: ShellMode.desktopSimple,
    );
    expectSwitchesWhole(tester, 'the Engine row');
  });

  for (final width in [360.0, 744.0]) {
    forEachSize('the hotspot band row at $width', (tester, locale) async {
      await pumpWide(
        tester,
        SizedBox(
          width: width,
          child: Builder(
            builder:
                (context) => GlitchSettingsGroup(
                  children: [
                    GlitchSettingsRow(
                      label: context.t.hotspot.band,
                      control: GlitchSegmented<HotspotBandChoice>(
                        plate: true,
                        options: [
                          for (final band in HotspotBandChoice.values)
                            GlitchSegment(
                              value: band,
                              label: context.t.hotspotBand(band),
                            ),
                        ],
                        selected: HotspotBandChoice.auto,
                        onSelected: (_) {},
                      ),
                    ),
                  ],
                ),
          ),
        ),
        locale,
        size: Size(width, 800),
      );
      expectSwitchesWhole(tester, 'the band row');
    });
  }

  forEachSize('the process picker\'s source switch', (tester, locale) async {
    await pumpWide(
      tester,
      SizedBox(
        width: 328,
        child: ProcessSearchLine(
          controller: GlitchSearchController(),
          source: ProcessSource.installed,
          onQuery: (_) {},
          onSource: (_) {},
        ),
      ),
      locale,
      size: const Size(360, 800),
    );
    expectSwitchesWhole(tester, 'the process picker');
  });

  forEachSize('the split-tunnelling header', (tester, locale) async {
    await pumpWide(
      tester,
      SizedBox(
        width: 328,
        child: Builder(
          builder: (context) {
            final labels = context.t.settings.routing;
            return Row(
              spacing: context.tokens.metrics.spacingSm,
              children: [
                Expanded(
                  child: Text(
                    labels.wizard.ruleType,
                    style: context.tokens.typography.rowTitle,
                  ),
                ),
                GlitchOutboundSegmented<RuleOutcome>(
                  height:
                      context.tokens.metrics.segment /
                      context.tokens.metrics.scale,
                  selected: RuleOutcome.direct,
                  onSelected: (_) {},
                  options: [
                    GlitchOutboundOption(
                      value: RuleOutcome.direct,
                      label: labels.ruleOutcome.direct,
                      tone: GlitchOutboundTone.direct,
                    ),
                    GlitchOutboundOption(
                      value: RuleOutcome.proxy,
                      label: labels.ruleOutcome.proxy,
                      tone: GlitchOutboundTone.proxy,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
      locale,
      size: const Size(360, 800),
    );
    expectSwitchesWhole(tester, 'the header');
    expect(tester.takeException(), isNull);
  });

  forEachSize('the television\'s interval row', (tester, locale) async {
    await pumpWide(
      tester,
      SizedBox(
        width: 640,
        child: Builder(
          builder: (context) {
            final labels = context.t.subscriptionDetails;
            return TvList(
              children: [
                TvSettingsRow(
                  label: labels.row.interval,
                  control: IgnorePointer(
                    child: GlitchSegmented<int>(
                      options: [
                        GlitchSegment(value: 0, label: labels.intervalAuto),
                        for (final hours in [1, 4, 12, 24])
                          GlitchSegment(
                            value: hours,
                            label: '$hours ${context.t.duration.hours}',
                          ),
                      ],
                      selected: 0,
                      onSelected: (_) {},
                      itemWidth: 52,
                      height:
                          context.tokens.metrics.control /
                          context.tokens.metrics.scale,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      locale,
      size: ShellMode.television.frame,
      mode: ShellMode.television,
    );
    expectSwitchesWhole(tester, 'the television');
  });

  forEachSize('the tablet\'s Inspector tabs', (tester, locale) async {
    await pumpWide(
      tester,
      const TabletInspectorToolbar(),
      locale,
      size: ShellMode.tabletMinimum,
      mode: ShellMode.tablet,
    );
    expectSwitchesWhole(tester, 'the tablet toolbar');
  });

  testWidgets('the Logs toolbar keeps its one line at the ordinary size in a '
      'body of 749, in Russian', (tester) async {
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 749, child: const LogsToolbar()),
      ),
      locale: AppLocale.ru,
      mode: ShellMode.desktopAdvanced,
      size: const Size(749, 400),
      overrides: inspectorOverrides(FakeVpnService()),
    );

    expect(tester.getSize(find.byType(LogsToolbar)).height, InfoToolbar.height);
    final label = find.text(AppLocale.ru.translations.logs.level);
    final level = find.byType(GlitchSegmented<LogLevelChoice>);
    expect(
      tester.getCenter(label).dy,
      closeTo(tester.getCenter(level).dy, 0.5),
      reason: 'the label and the level share a line',
    );
  });
}
