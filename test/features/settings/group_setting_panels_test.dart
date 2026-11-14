// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';
import 'package:glitch_vpn/features/settings/application/geo_settings_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/applies_to.dart';
import 'package:glitch_vpn/features/settings/presentation/geo_settings_section.dart';
import 'package:glitch_vpn/features/settings/presentation/group_dns_section.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

/// B-0438: a group's Applies to, Geo files and DNS are rows that open their
/// settings in a panel, the sheet on the phone and the drawer on the desktop.
void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.translations;
  final labels = t.settings.routing;
  final servers = t.serverSelection.myOwnServers;
  final glitchServers = labels.scope.provider(provider: 'Glitch VPN');

  late RecordingRuleRepository repository;

  Future<void> pumpPage(WidgetTester tester, ShellMode mode) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      size: mode == ShellMode.mobile ? const Size(390, 2600) : null,
      overrides: advancedRoutingOverrides(
        repository: repository,
        state: sampleRoutingState(withDns: true),
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).first);
    await pumpFrames(tester, frames: 12);
  }

  Type containerOf(ShellMode mode) =>
      mode.isDesktop ? GlitchDrawer : GlitchSheet;

  Finder inPanel(ShellMode mode, Finder finder) =>
      find.descendant(of: find.byType(containerOf(mode)), matching: finder);

  /// A tap on the scrim: the page's far corner the container does not cover.
  Future<void> closeOnScrim(WidgetTester tester, ShellMode mode) async {
    await tester.tapAt(
      mode.isDesktop ? const Offset(200, 300) : const Offset(195, 20),
    );
    await pumpFrames(tester, frames: 20);
  }

  for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('on the ${mode.name}', () {
      testWidgets(
        'the rows show what the group holds and carry none of its settings',
        (tester) async {
          await pumpPage(tester, mode);

          expect(find.text(labels.scope.all), findsAtLeastNWidgets(2));
          expect(
            find.text('https://cloudflare-dns.com/dns-query, 1.1.1.1'),
            findsOneWidget,
          );
          expect(find.text(labels.geo.never), findsOneWidget);
          expect(find.byType(AppliesToChoice), findsNothing);
          expect(find.byType(GeoSettingsSection), findsNothing);
          expect(find.byType(GroupDnsSection), findsNothing);
          expect(find.byType(containerOf(mode)), findsNothing);
        },
      );

      testWidgets('Applies to opens the choice and a tap writes at once', (
        tester,
      ) async {
        await pumpPage(tester, mode);
        await tapText(tester, 'Work');
        expect(find.text('$servers, $glitchServers'), findsAtLeastNWidgets(2));

        await tapText(tester, labels.appliesTo);
        expect(inPanel(mode, find.byType(AppliesToChoice)), findsOneWidget);

        await tester.tap(inPanel(mode, find.text(labels.scope.all)));
        await pumpFrames(tester, frames: 12);

        expect(repository.scopedToAll, [2]);
        expect(inPanel(mode, find.byType(AppliesToChoice)), findsOneWidget);
      });

      testWidgets("a provider's Applies to is locked and opens nothing", (
        tester,
      ) async {
        await pumpPage(tester, mode);
        await tapText(tester, 'Glitch VPN');

        await tapText(tester, labels.appliesTo);

        expect(find.byType(containerOf(mode)), findsNothing);
        expect(find.byType(LockedField), findsOneWidget);
        expect(find.text(labels.group.providerReset), findsOneWidget);
      });

      testWidgets('Geo files opens both geodats', (tester) async {
        await pumpPage(tester, mode);

        await tapText(tester, labels.geo.title);

        expect(inPanel(mode, find.byType(GeoSettingsSection)), findsOneWidget);
        expect(inPanel(mode, find.text(labels.geo.geoip)), findsOneWidget);
        expect(inPanel(mode, find.text(labels.geo.geosite)), findsOneWidget);
      });

      testWidgets('DNS opens the servers and the default group records', (
        tester,
      ) async {
        await pumpPage(tester, mode);

        await tapText(tester, labels.dns.title);

        expect(inPanel(mode, find.text(labels.dns.servers)), findsOneWidget);
        expect(
          inPanel(mode, find.text(labels.dns.directServers)),
          findsOneWidget,
        );
        expect(
          inPanel(mode, find.text(labels.dns.hosts.title)),
          findsOneWidget,
        );
      });

      testWidgets("a provider's DNS opens without records and stays editable", (
        tester,
      ) async {
        await pumpPage(tester, mode);
        await tapText(tester, 'Glitch VPN');
        expect(find.text('10.8.0.1'), findsOneWidget);

        await tapText(tester, labels.dns.title);

        expect(inPanel(mode, find.text(labels.dns.servers)), findsOneWidget);
        expect(inPanel(mode, find.text(labels.dns.hosts.title)), findsNothing);
        expect(find.text(labels.group.providerReset), findsOneWidget);
        await tester.enterText(
          inPanel(mode, find.byType(EditableText)).first,
          '9.9.9.9',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await pumpFrames(tester, frames: 12);
        expect(repository.dnsServersWritten, [(3, '["9.9.9.9"]')]);
      });

      testWidgets('closing the panel with a DNS field focused keeps its edit', (
        tester,
      ) async {
        await pumpPage(tester, mode);
        await tapText(tester, labels.dns.title);

        await tester.enterText(
          inPanel(mode, find.byType(EditableText)).first,
          '9.9.9.9',
        );
        await closeOnScrim(tester, mode);

        expect(find.byType(containerOf(mode)), findsNothing);
        expect(repository.dnsServersWritten, [(1, '["9.9.9.9"]')]);
      });

      testWidgets('one panel is open at a time', (tester) async {
        await pumpPage(tester, mode);
        await tapText(tester, labels.dns.title);
        expect(find.byType(containerOf(mode)), findsOneWidget);

        await closeOnScrim(tester, mode);
        await tapText(tester, labels.geo.title);

        expect(find.byType(containerOf(mode)), findsOneWidget);
        expect(inPanel(mode, find.byType(GeoSettingsSection)), findsOneWidget);
        expect(inPanel(mode, find.byType(GroupDnsSection)), findsNothing);
      });
    });
  }

  test('Geo files says Updated with the older date once both are fetched', () {
    final fetched = GeoSourceView(
      url: 'https://cdn.example.com/geoip.dat',
      fetchedAt: DateTime(2026, 8, 2, 14, 1),
      bytes: 1,
      refusedTooLarge: false,
      download: null,
    );
    final olderGeosite = GeoSourceView(
      url: 'https://cdn.example.com/geosite.dat',
      fetchedAt: DateTime(2026, 7, 30, 9, 15),
      bytes: 1,
      refusedTooLarge: false,
      download: null,
    );
    final missing = GeoSourceView(
      url: 'https://cdn.example.com/geosite.dat',
      fetchedAt: null,
      bytes: null,
      refusedTooLarge: false,
      download: null,
    );

    expect(
      geoFilesSummary(
        t,
        GeoSettingsState(geoip: fetched, geosite: olderGeosite),
      ),
      labels.geo.updated(date: '30.07.2026 09:15'),
    );
    expect(
      geoFilesSummary(t, GeoSettingsState(geoip: fetched, geosite: missing)),
      labels.geo.never,
    );
  });
}
