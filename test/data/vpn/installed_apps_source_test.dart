// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/results.dart';

class _FakeCore extends Mock implements GlitchVpnCore {}

void main() {
  setUpAll(() => registerFallbackValue(<String>[]));

  late _FakeCore core;

  setUp(() => core = _FakeCore());

  void answerAndroidListing(List<AndroidAppInfo> items) {
    when(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: any(named: 'launchableOnly'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => AndroidAppsPage(items: items, total: items.length),
    );
  }

  group('on Android', () {
    InstalledAppsSource source() =>
        InstalledAppsSource(core: core, platform: RoutingPlatform.android);

    test('maps each listed app to a pickable package', () async {
      answerAndroidListing(const [
        AndroidAppInfo(
          packageName: 'org.telegram.messenger',
          appName: 'Telegram',
        ),
      ]);

      final app = valueOf(await source().list()).single;

      expect(app.value, 'org.telegram.messenger');
      expect(app.label, 'Telegram');
      expect(app.subtitle, 'org.telegram.messenger');
      expect(app.iconKey, 'org.telegram.messenger');
    });

    test('leaves out every build of this app', () async {
      answerAndroidListing(const [
        AndroidAppInfo(
          packageName: 'io.github.glitchvpn',
          appName: 'Glitch VPN',
        ),
        AndroidAppInfo(
          packageName: 'io.github.glitchvpn.debug',
          appName: 'Glitch VPN',
        ),
        AndroidAppInfo(
          packageName: 'org.telegram.messenger',
          appName: 'Telegram',
        ),
      ]);

      final apps = valueOf(await source().list());

      expect(apps.map((app) => app.value), ['org.telegram.messenger']);
    });

    test('lists every package when system apps are not hidden', () async {
      answerAndroidListing(const []);

      await source().list(hideSystemApps: false);

      verify(
        () => core.appsListing(
          any(),
          query: any(named: 'query'),
          launchableOnly: false,
          limit: any(named: 'limit'),
        ),
      ).called(1);
    });

    test('reports a listing that threw as a core error', () async {
      when(
        () => core.appsListing(
          any(),
          query: any(named: 'query'),
          launchableOnly: any(named: 'launchableOnly'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(Exception('platform channel died'));

      expect(failureOf(await source().list()), isA<InstalledAppsCoreError>());
    });

    test(
      'asks the core only about the named packages and returns those installed',
      () async {
        when(
          () => core.appsInstalled(any()),
        ).thenAnswer((_) async => {'com.one'});

        expect(
          valueOf(await source().installedPackages({'com.one', 'com.two'})),
          {'com.one'},
        );
        verify(
          () => core.appsInstalled(
            any(that: unorderedEquals(['com.one', 'com.two'])),
          ),
        ).called(1);
        verifyNever(
          () => core.appsListing(
            any(),
            query: any(named: 'query'),
            launchableOnly: any(named: 'launchableOnly'),
            limit: any(named: 'limit'),
          ),
        );
      },
    );

    group('label', () {
      void installed(Set<String> packages) => when(
        () => core.appsInstalled(any()),
      ).thenAnswer((_) async => packages);

      test(
        'finds a system app by its package, past the picker listing',
        () async {
          installed({'com.android.chrome'});
          when(
            () => core.appsListing(
              any(),
              query: 'com.android.chrome',
              launchableOnly: false,
              limit: any(named: 'limit'),
            ),
          ).thenAnswer(
            (_) async => AndroidAppsPage(
              items: const [
                AndroidAppInfo(
                  packageName: 'com.android.chrome.beta',
                  appName: 'Chrome Beta',
                ),
                AndroidAppInfo(
                  packageName: 'com.android.chrome',
                  appName: 'Chrome',
                ),
              ],
              total: 2,
            ),
          );

          expect(await source().label('com.android.chrome'), 'Chrome');
        },
      );

      test('is null without a listing for a package not installed', () async {
        installed(const {});

        expect(await source().label('com.gone'), isNull);
        verifyNever(
          () => core.appsListing(
            any(),
            query: any(named: 'query'),
            launchableOnly: any(named: 'launchableOnly'),
            limit: any(named: 'limit'),
          ),
        );
      });

      test('is null when the core throws', () async {
        when(() => core.appsInstalled(any())).thenThrow(Exception('died'));

        expect(await source().label('com.one'), isNull);
      });
    });

    test('reports a failed read as a core error', () async {
      when(
        () => core.appsInstalled(any()),
      ).thenThrow(Exception('platform channel died'));

      expect(
        failureOf(await source().installedPackages({'com.one'})),
        isA<InstalledAppsCoreError>(),
      );
    });

    test('returns the icon bytes the core hands back', () async {
      final bytes = Uint8List.fromList(const [1, 2, 3]);
      when(
        () => core.appsIcon(any(), any()),
      ).thenAnswer((_) async => {'org.telegram.messenger': bytes});

      expect(await source().icons(const ['org.telegram.messenger']), {
        'org.telegram.messenger': bytes,
      });
    });

    test('swallows an icon lookup that threw into an empty map', () async {
      when(() => core.appsIcon(any(), any())).thenThrow(Exception('no icons'));

      expect(await source().icons(const ['org.telegram.messenger']), isEmpty);
    });
  });

  group('on Windows', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    InstalledAppsSource source() =>
        InstalledAppsSource(core: core, platform: RoutingPlatform.desktop);

    test('maps each installed program to a pickable process', () async {
      when(() => core.listInstalledApps()).thenAnswer(
        (_) async => const [
          InstalledApp(
            name: 'Google Chrome',
            path: r'C:\Program Files\Google\Chrome\chrome.exe',
            process: 'chrome.exe',
          ),
        ],
      );

      final app = valueOf(await source().list()).single;

      expect(app.value, 'chrome.exe');
      expect(app.label, 'Google Chrome');
      expect(app.subtitle, r'C:\Program Files\Google\Chrome\chrome.exe');
      expect(app.iconKey, r'C:\Program Files\Google\Chrome\chrome.exe');
    });

    test('leaves out every build of this app, whatever the case', () async {
      when(() => core.listInstalledApps()).thenAnswer(
        (_) async => const [
          InstalledApp(
            name: 'Glitch VPN',
            path: r'C:\Program Files\Glitch VPN\glitch_vpn.exe',
            process: 'glitch_vpn.exe',
          ),
          InstalledApp(
            name: 'Glitch VPN',
            path: r'C:\Program Files\Glitch VPN\Glitch.exe',
            process: 'Glitch.exe',
          ),
          InstalledApp(
            name: 'Notepad',
            path: r'C:\notepad.exe',
            process: 'notepad.exe',
          ),
        ],
      );

      final apps = valueOf(await source().list());

      expect(apps.map((app) => app.value), ['notepad.exe']);
    });

    test('filters the list by the query, name or path', () async {
      when(() => core.listInstalledApps()).thenAnswer(
        (_) async => const [
          InstalledApp(
            name: 'Google Chrome',
            path: r'C:\chrome.exe',
            process: 'chrome.exe',
          ),
          InstalledApp(
            name: 'Mozilla Firefox',
            path: r'C:\firefox.exe',
            process: 'firefox.exe',
          ),
          InstalledApp(
            name: 'Notepad',
            path: r'C:\notepad.exe',
            process: 'notepad.exe',
          ),
        ],
      );

      final apps = valueOf(await source().list(query: 'fire'));

      expect(apps.map((app) => app.value), ['firefox.exe']);
    });

    test('returns the icon bytes keyed by exe path', () async {
      final bytes = Uint8List.fromList(const [9, 9]);
      when(
        () => core.appIcons(any()),
      ).thenAnswer((_) async => {r'C:\chrome.exe': bytes});

      expect(await source().icons(const [r'C:\chrome.exe']), {
        r'C:\chrome.exe': bytes,
      });
    });

    test('swallows an icon lookup that threw into an empty map', () async {
      when(() => core.appIcons(any())).thenThrow(Exception('no icons'));

      expect(await source().icons(const [r'C:\chrome.exe']), isEmpty);
    });
  });

  test('a desktop that is neither Windows nor Android is unsupported', () async {
    // The default test target is Android, so a desktop platform here stands in
    // for macOS/Linux — a backend the plugin does not implement.
    final source = InstalledAppsSource(
      core: core,
      platform: RoutingPlatform.desktop,
    );

    expect(failureOf(await source.list()), isA<InstalledAppsUnsupported>());
    verifyNever(() => core.listInstalledApps());
  });
}
