// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/application/rule_draft_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_card_body.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

/// Seeds the inline editor so a test sees a rule expanded into its edit state —
/// the dropdown, entity field, outcome selector and confirm — instead of only
/// the calm list.
class SeededDraftController extends RuleDraftController {
  SeededDraftController(this._draft);

  final RuleDraft _draft;

  @override
  RuleDraft? build() => _draft;
}

/// The state a [StaticGeoSettingsController] answers with, from the addresses
/// its provider was built for.
typedef GeoSettingsStateOf =
    GeoSettingsState Function(String? geoipUrl, String? geositeUrl);

const _emptySource = GeoSourceView(
  url: 'https://example.com/geo.dat',
  fetchedAt: null,
  bytes: null,
  refusedTooLarge: false,
  download: null,
);

/// Both geo cards unfetched, whatever addresses the group was built for.
GeoSettingsState emptyGeoSettingsState(String? geoipUrl, String? geositeUrl) =>
    const GeoSettingsState(geoip: _emptySource, geosite: _emptySource);

/// Stands in for the real geo-settings controller so a test shows a fixed state
/// and never touches the store.
class StaticGeoSettingsController extends GeoSettingsController {
  StaticGeoSettingsController(this._stateOf);

  final GeoSettingsStateOf _stateOf;

  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async => _stateOf(geoipUrl, geositeUrl);
}

/// The Routing card as it sits in the settings screen — seeded open, in the
/// same padding and rail-width column [SettingsScreen] frames it in — so a test
/// sees the expanded card and its body rather than a bare widget.
Widget routingCard() => Builder(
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
