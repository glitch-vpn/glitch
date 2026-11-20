// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/app_picker_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixed_app_picker.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

/// Seeds the picker with a fixed state so the golden never touches the plugin or
/// the platform. Icons are left empty on purpose: real icon bytes are runtime
/// PNGs and non-deterministic, so every row draws its placeholder circle.
Override _fixedPicker(AppPickerState state) =>
    appPickerControllerProvider.overrideWith(
      () => switch (state) {
        AppPickerReady(:final apps, :final icons) => FixedAppPicker(
          apps,
          icons: icons,
        ),
        AppPickerUnavailable(:final failure) => FixedAppPicker.unavailable(
          failure,
        ),
        AppPickerLoading() => FixedAppPicker.loading(),
      },
    );

const _apps = [
  PickableApp(
    value: 'org.telegram.messenger',
    label: 'Telegram',
    subtitle: 'org.telegram.messenger',
    iconKey: 'org.telegram.messenger',
  ),
  PickableApp(
    value: 'com.weather.tracker',
    label: 'Weather Tracker',
    subtitle: 'com.weather.tracker',
    iconKey: 'com.weather.tracker',
  ),
  PickableApp(
    value: 'com.spotify.music',
    label: 'Spotify',
    subtitle: 'com.spotify.music',
    iconKey: 'com.spotify.music',
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  required AppPickerState state,
  required ThemeVariant variant,
}) async {
  await pumpPanelHost(
    tester,
    variant: variant,
    overrides: [_fixedPicker(state)],
  );
  await showPanelOverHost(
    tester,
    builder:
        (context) => GlitchPanelContent(
          title: context.t.settings.routing.chooseApps,
          icon: context.tokens.icons.selectApp,
          body: AppPickerBody(onSelected: (_) {}),
        ),
  );
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('app picker rows mobile ${variant.key}', (tester) async {
      await _pump(
        tester,
        state: const AppPickerReady(apps: _apps, icons: {}),
        variant: variant.value,
      );

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/app_picker_rows_mobile_${variant.key}.png'),
      );
    });
  }

  testWidgets('app picker few mobile dark', (tester) async {
    // One result: the list area keeps its fixed ~5.5-row height rather than
    // collapsing to a single row.
    await _pump(
      tester,
      state: AppPickerReady(apps: [_apps.first], icons: const {}),
      variant: ThemeVariant.dark,
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/app_picker_few_mobile_dark.png'),
    );
  });

  testWidgets('app picker unsupported mobile dark', (tester) async {
    await _pump(
      tester,
      state: const AppPickerUnavailable(InstalledAppsUnsupported()),
      variant: ThemeVariant.dark,
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/app_picker_unsupported_mobile_dark.png'),
    );
  });

  testWidgets('app picker empty mobile dark', (tester) async {
    await _pump(
      tester,
      state: const AppPickerReady(apps: [], icons: {}),
      variant: ThemeVariant.dark,
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/app_picker_empty_mobile_dark.png'),
    );
  });
}
