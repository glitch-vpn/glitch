// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_defaults.dart';
import 'package:glitch_vpn/data/geo/geo_rule_validation.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/application/rule_draft_controller.dart';
import 'package:glitch_vpn/features/settings/application/rule_view_mode_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_card_body.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/routing_fixtures.dart';

/// Seeds the inline editor so a golden captures a rule expanded into its edit
/// state — the dropdown, entity field, outcome selector and confirm — instead
/// of only the calm list.
class _SeededDraftController extends RuleDraftController {
  _SeededDraftController(this._draft);

  final RuleDraft _draft;

  @override
  RuleDraft? build() => _draft;
}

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

/// Stands in for the real geo-settings controller so the golden shows both cards
/// loaded, with a deterministic timestamp and size, and never touches the store.
class _StaticGeoSettingsController extends GeoSettingsController {
  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => GeoSettingsState(
    geoip: _loaded(geoipUrl ?? defaultGeoipUrl),
    geosite: _loaded(geositeUrl ?? defaultGeositeUrl),
  );
}

/// The geoip card mid-download at a fixed fraction — the geosite card loaded
/// beside it — so the golden captures the progress bar and the `X / Y` tally.
class _DownloadingGeoSettingsController extends GeoSettingsController {
  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => GeoSettingsState(
    geoip: GeoSourceView(
      url: geoipUrl ?? defaultGeoipUrl,
      fetchedAt: null,
      bytes: null,
      refusedTooLarge: false,
      download: _download,
    ),
    geosite: _loaded(geositeUrl ?? defaultGeositeUrl),
  );
}

/// The Routing card as it sits in the settings screen — seeded open, in the
/// same padding and rail-width column [SettingsScreen] frames it in — so the
/// golden captures the expanded card and its body rather than a bare widget.
Widget _routingCard() => Builder(
  builder: (context) {
    final tokens = context.tokens;
    final mobile = context.shellMode == ShellMode.mobile;
    final scroller = SingleChildScrollView(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: GlitchExpandableCard(
        icon: tokens.icons.routing,
        title: context.t.settings.routing.title,
        initiallyExpanded: true,
        child: const RoutingCardBody(),
      ),
    );
    if (mobile) return scroller;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              (SettingsScreen.maxContentWidth + tokens.metrics.spacingMd * 2) *
              tokens.metrics.scale,
        ),
        child: scroller,
      ),
    );
  },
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
  ),
  geoStatus: geoStatus,
);

RoutingGroupView _group({
  required int id,
  required List<RoutingRuleView> rules,
  int? providerId,
  String? providerName,
  bool enabled = true,
}) => RoutingGroupView(
  group: RuleGroup(id: id, providerId: providerId, enabled: enabled),
  providerName: providerName,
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
      id: 2,
      providerId: 42,
      providerName: 'glitch-vpn-rules',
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
  ).overrideWith(() => _StaticGeoSettingsController()),
  geoSettingsControllerProvider(
    groupId: 2,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => _StaticGeoSettingsController()),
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
  ).overrideWith(() => _DownloadingGeoSettingsController()),
  geoSettingsControllerProvider(
    groupId: 2,
    geoipUrl: null,
    geositeUrl: null,
  ).overrideWith(() => _StaticGeoSettingsController()),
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
  ).overrideWith(() => _StaticGeoSettingsController()),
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
    () => _SeededDraftController(_editDraft),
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
    () => _SeededDraftController(_editSeamDraft),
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
    () => _SeededDraftController(_openDropdownDraft),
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
    tester.element(find.text('rules').first),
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
          framed(_routingCard()),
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
        framed(_routingCard()),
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
        framed(_routingCard()),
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
        framed(_routingCard()),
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
        framed(_routingCard()),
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
        framed(_routingCard()),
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
