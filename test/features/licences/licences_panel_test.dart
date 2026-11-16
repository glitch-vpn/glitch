// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/features/licences/application/licence_catalogue_provider.dart';
import 'package:glitch_vpn/features/licences/data/component_licences.dart';
import 'package:glitch_vpn/features/licences/data/licence_catalogue.dart';
import 'package:glitch_vpn/features/licences/presentation/licences_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/licence_registry.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync().settings.about.licences;

void main() {
  setUpAll(loadAppFonts);
  tearDown(LicenseRegistry.reset);

  test(
    'a package is named from its text and the packages are sorted',
    () async {
      LicenseRegistry.reset();
      LicenseRegistry.addLicense(() async* {
        yield const LicenseEntryWithLineBreaks(['zeta'], 'Some other terms.');
        yield const LicenseEntryWithLineBreaks([
          'Alpha',
        ], 'Permission is hereby granted, free of charge, to any person');
        yield const LicenseEntryWithLineBreaks([
          'beta',
        ], 'Licensed under the Apache License, Version 2.0 (the "License")');
      });

      final catalogue = await readLicenceCatalogue(LicenseRegistry.licenses);

      final packages = catalogue.groups[LicenceGroup.packages]!;
      expect(packages.map((p) => p.name), ['Alpha', 'beta', 'zeta']);
      expect(packages.map((p) => p.licence), ['MIT', 'Apache-2.0', null]);
    },
  );

  testWidgets('the list opens a licence as the next step, and ← returns', (
    tester,
  ) async {
    final host = await pumpPanelHost(
      tester,
      overrides: await licenceCatalogueOverrides(tester, windows: false),
    );

    showLicencesPanel(host.context);
    await tester.pumpAndSettle();

    expect(find.text(_labels.note), findsOneWidget);
    expect(find.text(_labels.sourceCode), findsOneWidget);
    for (final title in [
      _labels.groups.app,
      _labels.groups.core,
      _labels.groups.fonts,
      _labels.groups.packages,
    ]) {
      expect(find.text(title.toUpperCase()), findsOneWidget);
    }
    expect(find.text('Wintun'), findsNothing);

    await tester.tap(find.text('Mihomo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('GNU GENERAL PUBLIC LICENSE'), findsWidgets);
    expect(find.text(_labels.note), findsNothing);

    await tester.tap(find.byIcon(host.context.tokens.icons.back));
    await tester.pumpAndSettle();

    expect(find.text(_labels.note), findsOneWidget);
  });

  testWidgets('the Windows list carries Wintun', (tester) async {
    final host = await pumpPanelHost(
      tester,
      overrides: await licenceCatalogueOverrides(tester, windows: true),
    );

    showLicencesPanel(host.context);
    await tester.pumpAndSettle();

    expect(find.text('Wintun'), findsOneWidget);
  });

  testWidgets('the source link names the running version\'s tag', (
    tester,
  ) async {
    final host = await pumpPanelHost(tester);

    expect(
      host.ref.read(licencesSourceUrlProvider),
      'https://github.com/glitch-vpn/glitch-client/tree/v1.0.1',
    );
  });
}
