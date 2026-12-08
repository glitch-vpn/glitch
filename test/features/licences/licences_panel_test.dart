// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/features/licences/application/licence_catalogue_provider.dart';
import 'package:glitch/features/licences/data/component_licences.dart';
import 'package:glitch/features/licences/data/licence_catalogue.dart';
import 'package:glitch/features/licences/presentation/licences_panel.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../support/licence_registry.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _licences = _labels.settings.about.licences;

/// Answers every launch and keeps what it was asked to open.
class _RecordingLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final launched = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

void main() {
  setUpAll(loadAppFonts);
  tearDown(LicenseRegistry.reset);

  group('the catalogue', () {
    Future<LicenceCatalogue> catalogueOf(List<LicenseEntry> entries) {
      LicenseRegistry.reset();
      LicenseRegistry.addLicense(() => Stream.fromIterable(entries));
      return readLicenceCatalogue(LicenseRegistry.licenses);
    }

    test('names a package from its text and sorts the packages', () async {
      final catalogue = await catalogueOf(const [
        LicenseEntryWithLineBreaks(['zeta'], 'Some other terms.'),
        LicenseEntryWithLineBreaks([
          'Alpha',
        ], 'Permission is hereby granted, free of charge, to any person'),
        LicenseEntryWithLineBreaks([
          'beta',
        ], 'Licensed under the Apache License, Version 2.0 (the "License")'),
      ]);

      final packages = catalogue.groups[LicenceGroup.packages]!;
      expect(packages.map((p) => p.name), ['Alpha', 'beta', 'zeta']);
      expect(packages.map((p) => p.licence), ['MIT', 'Apache-2.0', null]);
    });

    test(
      'leaves the app out of the packages: its row is the App group',
      () async {
        final pubspecName =
            RegExp(
              r'^name:\s*(\S+)',
              multiLine: true,
            ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
        expect(licenceRegistryPackage, pubspecName);

        final catalogue = await catalogueOf([
          LicenseEntryWithLineBreaks([pubspecName], 'Mozilla Public License'),
          const LicenseEntryWithLineBreaks(['other'], 'Some terms.'),
        ]);

        expect(catalogue.groups[LicenceGroup.packages]!.map((p) => p.name), [
          'other',
        ]);
      },
    );

    test('a package with two different licences is named by neither', () async {
      final catalogue = await catalogueOf(const [
        LicenseEntryWithLineBreaks([
          'both',
        ], 'Permission is hereby granted, free of charge, to any person'),
        LicenseEntryWithLineBreaks([
          'both',
        ], 'Apache License, Version 2.0, January 2004'),
      ]);

      expect(catalogue.groups[LicenceGroup.packages]!.single.licence, isNull);
    });

    group('names a licence by how its text opens', () {
      const cases = {
        'a GPL notice': (
          'Copyright (C) 2022 by someone. This program is free software: you '
              'can redistribute it under the terms of the GNU General Public '
              'License as published by the Free Software Foundation, either '
              'version 3 of the License',
          'GPL-3.0',
        ),
        'the LGPL with a copyright line first': (
          'Copyright (C) 2020 Someone\n\nGNU LESSER GENERAL PUBLIC LICENSE '
              'Version 3, 29 June 2007. This version of the GNU Lesser General '
              'Public License incorporates the terms of version 3 of the GNU '
              'General Public License',
          'LGPL-3.0',
        ),
        'the GPL, whose closing paragraph names the LGPL': (
          'GNU GENERAL PUBLIC LICENSE Version 3, 29 June 2007 ... use the GNU '
              'Lesser General Public License instead of this License.',
          'GPL-3.0',
        ),
        'MIT, naming the Apache licence for one file': (
          'MIT License\nPermission is hereby granted, free of charge, to any '
              'person ... The file foo.c is licensed under the Apache '
              'License, Version 2.0.',
          'MIT',
        ),
        'MIT, naming an OFL font': (
          'MIT License Permission is hereby granted, free of charge ... '
              'License: SIL Open Font License, Version 1.1',
          'MIT',
        ),
        'BSD-3 after a copyright line': (
          'Copyright 2013 The authors. All rights reserved. Redistribution '
              'and use in source and binary forms, with or without '
              'modification, are permitted provided that ... Neither the name '
              'of the authors',
          'BSD-3-Clause',
        ),
        'BSD-3 offering the GPL as an alternative': (
          'Redistribution and use in source and binary forms ... Neither the '
              'name of ... Alternatively, this software may be distributed '
              'under the terms of the GNU General Public License ("GPL") '
              'version 2',
          null,
        ),
        'the OFL': (
          'Copyright 2020 The Project Authors. This Font Software is licensed '
              'under the SIL Open Font License, Version 1.1.',
          'OFL-1.1',
        ),
        'a text it does not know': ('Some other terms.', null),
      };

      for (final MapEntry(key: name, value: (text, expected))
          in cases.entries) {
        test(name, () => expect(identifyLicence(text), expected));
      }
    });

    test('joins a bullet the parser split over its wrapped lines', () {
      final paragraphs = joinWrappedLines(
        const LicenseEntryWithLineBreaks(
          ['x'],
          '''
Redistribution and use in source and binary forms are permitted:

    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Neither the name of Google Inc. nor the names of its
      contributors may be used to endorse or promote products.

THIS SOFTWARE IS PROVIDED "AS IS"''',
        ).paragraphs,
      );

      expect(paragraphs.map((p) => p.indent), [0, 1, 0]);
      expect(paragraphs[1].text, contains('retain the above copyright'));
      expect(paragraphs[1].text, contains('may be used to endorse'));
    });
  });

  group('the panel', () {
    Future<({BuildContext context, List<int> reads})> open(
      WidgetTester tester, {
      ShellMode mode = ShellMode.mobile,
      bool windows = false,
      Override? catalogue,
    }) async {
      final loaded = await readFilledLicenceCatalogue(tester, windows: windows);
      final reads = <int>[];
      final host = await pumpPanelHost(
        tester,
        mode: mode,
        overrides: [
          catalogue ??
              licenceCatalogueProvider.overrideWith((ref) {
                reads.add(reads.length);
                return loaded;
              }),
        ],
      );
      showLicencesPanel(host.context);
      await tester.pumpAndSettle();
      return (context: host.context, reads: reads);
    }

    double offset(WidgetTester tester) =>
        tester
            .state<ScrollableState>(find.byType(Scrollable).last)
            .position
            .pixels;

    testWidgets('the list opens a licence as the next step, and ← returns', (
      tester,
    ) async {
      final panel = await open(tester);

      expect(find.text(_licences.note), findsOneWidget);
      expect(find.text(_licences.sourceCode), findsOneWidget);
      for (final title in [_licences.groups.app, _licences.groups.core]) {
        expect(find.text(title.toUpperCase()), findsOneWidget);
      }
      expect(find.text('Wintun'), findsNothing);

      await tester.tap(find.text('Mihomo'));
      await tester.pumpAndSettle();

      expect(find.textContaining('GNU GENERAL PUBLIC LICENSE'), findsWidgets);
      expect(find.text(_licences.note), findsNothing);

      await tester.tap(find.byIcon(panel.context.tokens.icons.back));
      await tester.pumpAndSettle();

      expect(find.text(_licences.note), findsOneWidget);
    });

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      for (final byBackButton in [false, true]) {
        testWidgets(
          '${byBackButton ? "the system's back" : "←"} returns to the list '
          'where it was, with no second read, on ${mode.name}',
          (tester) async {
            final panel = await open(tester, mode: mode);
            await tester.drag(
              find.byType(Scrollable).last,
              const Offset(0, -600),
            );
            await tester.pumpAndSettle();
            final before = offset(tester);
            expect(before, greaterThan(0));
            final row = packagesWithLicence.keys.firstWhere(
              (name) => find.text(name).hitTestable().evaluate().isNotEmpty,
            );

            await tester.tap(find.text(row).hitTestable());
            await tester.pumpAndSettle();
            expect(find.text(_licences.note), findsNothing);

            if (byBackButton) {
              await tester.binding.handlePopRoute();
            } else {
              await tester.tap(find.byIcon(panel.context.tokens.icons.back));
            }
            await tester.pumpAndSettle();

            expect(find.text(row), findsWidgets, reason: 'the list is back');
            expect(offset(tester), before);
            expect(panel.reads, hasLength(1));
          },
        );
      }
    }

    testWidgets('the system\'s back from the list closes the panel', (
      tester,
    ) async {
      await open(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_licences.note), findsNothing);
    });

    testWidgets('the Windows list carries Wintun', (tester) async {
      await open(tester, windows: true);

      await tester.scrollUntilVisible(
        find.text('Wintun'),
        200,
        scrollable: find.byType(Scrollable).last,
      );

      expect(find.text('Wintun'), findsOneWidget);
    });

    testWidgets('a failed read says what to do, and keeps the note', (
      tester,
    ) async {
      await open(
        tester,
        catalogue: licenceCatalogueProvider.overrideWith(
          (ref) => throw StateError('no registry'),
        ),
      );

      expect(find.text(_licences.note), findsOneWidget);
      expect(find.text(_labels.storeFailure.retry), findsOneWidget);
    });

    testWidgets('the source link opens the running version\'s tag on a tap, '
        'and not before', (tester) async {
      final launcher = _RecordingLauncher();
      UrlLauncherPlatform.instance = launcher;
      await open(tester);

      expect(launcher.launched, isEmpty);

      await tester.tap(find.text(_licences.sourceCode));
      await tester.pumpAndSettle();

      expect(launcher.launched, [
        'https://github.com/glitch-vpn/glitch/tree/v1.0.1',
      ]);
    });
  });

  group('a licence\'s text', () {
    Future<void> pumpText(
      WidgetTester tester,
      List<List<LicenceParagraph>> texts,
    ) => pumpScreen(
      tester,
      framed(CustomScrollView(slivers: [LicenceTextSliver(texts: texts)])),
    );

    testWidgets('indents 16 for each level the parser found', (tester) async {
      await pumpText(tester, const [
        [
          LicenceParagraph('plain'),
          LicenceParagraph('one level', indent: 1),
          LicenceParagraph('two levels', indent: 2),
        ],
      ]);

      final plain = tester.getTopLeft(find.text('plain')).dx;
      expect(tester.getTopLeft(find.text('one level')).dx, plain + 16);
      expect(tester.getTopLeft(find.text('two levels')).dx, plain + 32);
    });

    testWidgets('draws a line 24 from each of a package\'s several texts', (
      tester,
    ) async {
      await pumpText(tester, const [
        [LicenceParagraph('first text')],
        [LicenceParagraph('second text')],
      ]);

      final gap =
          tester.getTopLeft(find.text('second text')).dy -
          tester.getBottomLeft(find.text('first text')).dy;
      expect(gap, 24 + 1 + 24);
    });
  });
}
