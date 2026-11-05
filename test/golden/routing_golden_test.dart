// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_defaults.dart';
import 'package:glitch_vpn/data/geo/geo_rule_validation.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/application/rule_draft_controller.dart';
import 'package:glitch_vpn/features/settings/application/rule_view_mode_controller.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/routing_card_host.dart';
import '../support/routing_fixtures.dart';

/// Forces a group into the text view so the golden captures the three outcome
/// boxes instead of the row list the toggler defaults to.
class _StaticViewMode extends RuleViewModeController {
  _StaticViewMode(this._mode);

  final RuleViewMode _mode;

  @override
  RuleViewMode build(int groupId) => _mode;
}

/// A fixed already-local last-fetch time: `toLocal()` on a non-UTC value is the
/// identity, so the geo card renders the same string on every machine.
final _fetchedAt = DateTime(2026, 8, 2, 14, 1);

/// A fixed stored size and a fixed in-flight download, so the loaded card's
/// `32 MB` and the downloading card's `12 MB / 32 MB` render without a clock or
/// a real transfer.
const _bytes = 32 * 1024 * 1024;
const _download = GeoDownload(
  received: 12 * 1024 * 1024,
  total: 32 * 1024 * 1024,
);

GeoSourceView _loaded(String url) => GeoSourceView(
  url: url,
  fetchedAt: _fetchedAt,
  bytes: _bytes,
  refusedTooLarge: false,
  download: null,
);

/// Both cards loaded, with a deterministic timestamp and size.
GeoSettingsState _loadedState(String? geoipUrl, String? geositeUrl) =>
    GeoSettingsState(
      geoip: _loaded(geoipUrl ?? defaultGeoipUrl),
      geosite: _loaded(geositeUrl ?? defaultGeositeUrl),
    );

/// The geoip card mid-download at a fixed fraction — the geosite card loaded
/// beside it — so the golden captures the progress bar and the `X / Y` tally.
GeoSettingsState _downloadingState(String? geoipUrl, String? geositeUrl) =>
    GeoSettingsState(
      geoip: GeoSourceView(
        url: geoipUrl ?? defaultGeoipUrl,
        fetchedAt: null,
        bytes: null,
        refusedTooLarge: false,
        download: _download,
      ),
      geosite: _loaded(geositeUrl ?? defaultGeositeUrl),
    );

RoutingRuleView _rule(
  int id,
  RuleKind kind,
  String value,
  RuleOutcome outcome, {
  int groupId = 1,
  GeoRuleStatus? geoStatus,
}) => RoutingRuleView(
  rule: RoutingRule(
    id: id,
    groupId: groupId,
    kind: kind,
    value: value,
    outcome: outcome,
    sortIndex: id,
    fromAppList: false,
  ),
  geoStatus: geoStatus,
);

RoutingGroupView _group({
  required int id,
  required List<RoutingRuleView> rules,
  int? providerId,
  String? label,
  bool enabled = true,
  bool imported = false,
}) => RoutingGroupView(
  group: RuleGroup(
    droppedEntryCount: 0,
    appliesToAllServers: false,
    position: 0,
    id: id,
    providerId: providerId,
    isDefault: providerId == null && !imported,
    enabled: enabled,
  ),
  label: label,
  rules: rules,
);

/// A user group holding a calm domain rule, a calm app rule, an invalid geosite
/// rule (its tag is absent from the fetched inventory) and a resolved geoip
/// rule, alongside a read-only provider group.
final _state = RoutingState(
  groups: [
    _group(
      id: 1,
      rules: [
        _rule(1, RuleKind.domain, '.ru', RuleOutcome.direct),
        _rule(2, RuleKind.app, 'org.telegram.messenger', RuleOutcome.proxy),
        _rule(
          3,
          RuleKind.geosite,
          'category-tr',
          RuleOutcome.reject,
          geoStatus: GeoRuleStatus.tagMissing,
        ),
        _rule(
          4,
          RuleKind.geoip,
          'ru',
          RuleOutcome.proxy,
          geoStatus: GeoRuleStatus.ok,
        ),
      ],
    ),
    _group(
      id: 3,
      imported: true,
      label: 'Spellbox routing',
      rules: [
        _rule(7, RuleKind.domain, 'spellbox.io', RuleOutcome.proxy, groupId: 3),
        _rule(8, RuleKind.geoip, 'ru', RuleOutcome.direct, groupId: 3),
      ],
    ),
    _group(
      id: 2,
      providerId: 42,
      label: 'glitch-vpn-rules',
      rules: [
        _rule(5, RuleKind.domain, 'example.com', RuleOutcome.proxy, groupId: 2),
        _rule(
          6,
          RuleKind.geosite,
          'cn',
          RuleOutcome.direct,
          groupId: 2,
          geoStatus: GeoRuleStatus.ok,
        ),
      ],
    ),
  ],
);

List<Override> _overrides(ThemeVariant variant) => [
  routingControllerProvider.overrideWith(() => StaticRoutingController(_state)),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  geoSettingsControllerProvider(
    groupId: 2,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  geoSettingsControllerProvider(
    groupId: 3,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        catchAll: CatchAll.proxyAll,
        overrideProviderRules: true,
      ),
    ),
  ),
];

List<Override> _downloadingOverrides(ThemeVariant variant) => [
  routingControllerProvider.overrideWith(() => StaticRoutingController(_state)),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_downloadingState)),
  geoSettingsControllerProvider(
    groupId: 2,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  geoSettingsControllerProvider(
    groupId: 3,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        catchAll: CatchAll.proxyAll,
        overrideProviderRules: true,
      ),
    ),
  ),
];

/// A user group whose direct outcome holds several rules, so the text view's
/// opened direct box shows a multi-line seed; proxy and block each hold one and
/// stay collapsed.
final _textState = RoutingState(
  groups: [
    _group(
      id: 1,
      rules: [
        _rule(10, RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        _rule(11, RuleKind.ip, '172.16.0.0/12', RuleOutcome.direct),
        _rule(12, RuleKind.ip, '192.168.0.0/16', RuleOutcome.direct),
        _rule(13, RuleKind.app, 'ru.oneme.app', RuleOutcome.direct),
        _rule(
          14,
          RuleKind.geoip,
          'ru',
          RuleOutcome.proxy,
          geoStatus: GeoRuleStatus.ok,
        ),
        _rule(
          15,
          RuleKind.geosite,
          'category-ads',
          RuleOutcome.reject,
          geoStatus: GeoRuleStatus.ok,
        ),
      ],
    ),
  ],
);

List<Override> _textOverrides(ThemeVariant variant) => [
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(_textState),
  ),
  geoSettingsControllerProvider(
    groupId: 1,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => StaticGeoSettingsController(_loadedState)),
  ruleViewModeControllerProvider(
    1,
  ).overrideWith(() => _StaticViewMode(RuleViewMode.text)),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        catchAll: CatchAll.proxyAll,
        overrideProviderRules: true,
      ),
    ),
  ),
];

/// The domain rule (id 1) of [_state], opened for editing: a valid, non-empty
/// value with `direct` selected, so the confirm reads as enabled.
final _editDraft = RuleDraft(
  editingRuleId: 1,
  kind: RuleKind.domain,
  value: '.ru',
  outcome: RuleOutcome.direct,
);

List<Override> _editOverrides(ThemeVariant variant) => [
  ..._overrides(variant),
  ruleDraftControllerProvider.overrideWith(
    () => SeededDraftController(_editDraft),
  ),
  offerableKindsProvider.overrideWithValue(const [
    RuleKind.domain,
    RuleKind.full,
    RuleKind.keyword,
    RuleKind.regexp,
    RuleKind.ip,
    RuleKind.geosite,
    RuleKind.geoip,
    RuleKind.app,
  ]),
];

/// An `app` draft opened at the first rule slot of [_state] — the position the
/// edit golden already proves sits fully in the phone's frame — so the entity
/// slot renders the app/process select seam instead of the text field and the
/// golden captures the seam holding the type dropdown's height, unclipped.
final _editSeamDraft = RuleDraft(
  editingRuleId: 1,
  kind: RuleKind.app,
  value: 'org.telegram.messenger',
  outcome: RuleOutcome.proxy,
);

List<Override> _editSeamOverrides(ThemeVariant variant) => [
  ..._overrides(variant),
  ruleDraftControllerProvider.overrideWith(
    () => SeededDraftController(_editSeamDraft),
  ),
  offerableKindsProvider.overrideWithValue(const [
    RuleKind.domain,
    RuleKind.full,
    RuleKind.keyword,
    RuleKind.regexp,
    RuleKind.ip,
    RuleKind.geosite,
    RuleKind.geoip,
    RuleKind.app,
  ]),
];

/// Rule 1 opened for editing under `full` — a kind absent from every calm row
/// in [_state], so its trigger label is unique for the golden to tap, and near
/// the top of the offerable list so its selected (green-tinted) item stays in
/// view under the row cap. The value is well-formed, so the row reads valid
/// rather than in its red state, and the eight offerable kinds overflow the
/// menu's row cap so the opened body scrolls.
final _openDropdownDraft = RuleDraft(
  editingRuleId: 1,
  kind: RuleKind.full,
  value: 'example.com',
  outcome: RuleOutcome.direct,
);

List<Override> _openDropdownOverrides(ThemeVariant variant) => [
  ..._overrides(variant),
  ruleDraftControllerProvider.overrideWith(
    () => SeededDraftController(_openDropdownDraft),
  ),
  offerableKindsProvider.overrideWithValue(const [
    RuleKind.domain,
    RuleKind.full,
    RuleKind.keyword,
    RuleKind.regexp,
    RuleKind.ip,
    RuleKind.geosite,
    RuleKind.geoip,
    RuleKind.app,
  ]),
];

/// Scrolls the phone's card so the rules caption sits near the top of the
/// frame, where the subject of each rules golden has the room it needs.
Future<void> _scrollToRules(WidgetTester tester) async {
  await Scrollable.ensureVisible(
    tester.element(find.text('Rules').first),
    alignment: 0.1,
  );
  await pumpFrames(tester);
}

/// Scrolls the phone's card so the frame starts on the priority row, whose
/// top is a row boundary: the text editor then sits whole in the frame, and the
/// frame's top edge cuts between rows rather than through a label.
Future<void> _scrollToPriorityRow(WidgetTester tester) async {
  await Scrollable.ensureVisible(
    tester.element(
      find.text(AppLocale.en.translations.settings.routing.overrideGroup.title),
    ),
    alignment: 0,
  );
  await pumpFrames(tester);
}

// Both golden loops run their tickers live and pump a fixed number of frames
// rather than settling (`settle: false`, `tickersEnabled: true`): the card
// reads two async providers Riverpod reschedules on a ticker, and the loaded
// card holds no indefinite animation, so each captured frame is stable.
void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('settings routing ${shell.key} ${variant.key}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          framed(routingCard()),
          mode: shell.value,
          variant: variant.value,
          overrides: _overrides(variant.value),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/settings_routing_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings routing text mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(routingCard()),
        variant: variant.value,
        overrides: _textOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await _scrollToPriorityRow(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_routing_text_mobile_${variant.key}.png',
        ),
      );
    });
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings routing edit mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(routingCard()),
        variant: variant.value,
        overrides: _editOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await _scrollToRules(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_routing_edit_mobile_${variant.key}.png',
        ),
      );
    });
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings routing edit seam mobile ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(routingCard()),
        variant: variant.value,
        overrides: _editSeamOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await _scrollToRules(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_routing_edit_seam_mobile_${variant.key}.png',
        ),
      );
    });
  }

  // The opened MenuAnchor menu renders in the root overlay, a sibling of the
  // frame rather than a descendant, so this golden captures the whole app to
  // include it. `full` is the seeded kind and appears nowhere else in the calm
  // rows, so its trigger label is the unique thing to tap.
  for (final variant in goldenVariants.entries) {
    testWidgets('settings routing dropdown open mobile ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(routingCard()),
        variant: variant.value,
        overrides: _openDropdownOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await _scrollToRules(tester);

      await tester.tap(find.text('full'));
      await pumpFrames(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/settings_routing_dropdown_open_mobile_${variant.key}.png',
        ),
      );
    });
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings routing downloading mobile ${variant.key}', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        framed(routingCard()),
        variant: variant.value,
        overrides: _downloadingOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_routing_downloading_mobile_${variant.key}.png',
        ),
      );
    });
  }
}
