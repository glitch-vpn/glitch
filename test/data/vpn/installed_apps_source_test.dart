// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/results.dart';

class _FakeCore extends Mock implements GlitchVpnCore {}

void main() {
  setUpAll(() => registerFallbackValue(<String>[]));

  late _FakeCore core;

  group('byLabel', () {
    PickableApp app(String label, String value) => PickableApp(
      value: value,
      label: label,
      subtitle: value,
      iconKey: value,
    );

    test('sorts a no-break space as a space, and shows the label as given', () {
      final sorted = byLabel([
        app('Android TV Remote Service', 'remote'),
        app('Android\u00A0TV Home', 'home'),
        app('Android TV Core Services', 'core'),
      ]);

      expect(
        [for (final entry in sorted) entry.value],
        ['core', 'home', 'remote'],
      );
      expect(sorted[1].label, 'Android\u00A0TV Home');
    });
  });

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

    test('lists the apps by name, whatever the case', () async {
      answerAndroidListing(const [
        AndroidAppInfo(packageName: 'com.z', appName: 'Zoom'),
        AndroidAppInfo(packageName: 'com.b', appName: 'bank'),
        AndroidAppInfo(packageName: 'com.t', appName: 'Telegram'),
        AndroidAppInfo(packageName: 'com.y', appName: 'Яндекс'),
        AndroidAppInfo(packageName: 'com.a', appName: 'Alpha'),
      ]);

      final apps = valueOf(await source().list());

      expect(apps.map((app) => app.label), [
        'Alpha',
        'bank',
        'Telegram',
        'Zoom',
        'Яндекс',
      ]);
    });

    test('leaves out every build of this app', () async {
      answerAndroidListing(const [
        AndroidAppInfo(
          packageName: 'io.github.glitchvpn.glitch',
          appName: 'Glitch',
        ),
        AndroidAppInfo(
          packageName: 'io.github.glitchvpn.glitch.debug',
          appName: 'Glitch',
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
      test('names a system app by its package', () async {
        when(
          () => core.appsLabel(any()),
        ).thenAnswer((_) async => {'com.android.chrome': 'Chrome'});

        expect(await source().label('com.android.chrome'), 'Chrome');
        verify(() => core.appsLabel(['com.android.chrome'])).called(1);
        verifyNever(() => core.appsInstalled(any()));
        verifyNever(
          () => core.appsListing(
            any(),
            query: any(named: 'query'),
            launchableOnly: any(named: 'launchableOnly'),
            limit: any(named: 'limit'),
          ),
        );
      });

      test('is null for a package the core does not answer', () async {
        when(() => core.appsLabel(any())).thenAnswer((_) async => const {});

        expect(await source().label('com.gone'), isNull);
      });

      test('is null when the core throws', () async {
        when(() => core.appsLabel(any())).thenThrow(Exception('died'));

        expect(await source().label('com.one'), isNull);
      });
    });

    test('reads the labels of the named packages in one call', () async {
      when(() => core.appsLabel(any())).thenAnswer(
        (_) async => const {
          'com.android.chrome': 'Chrome',
          'org.telegram.messenger': 'Telegram',
        },
      );

      expect(
        await source().labels({'com.android.chrome', 'org.telegram.messenger'}),
        {'com.android.chrome': 'Chrome', 'org.telegram.messenger': 'Telegram'},
      );
      verify(
        () => core.appsLabel(['com.android.chrome', 'org.telegram.messenger']),
      ).called(1);
      verifyNever(
        () => core.appsListing(
          any(),
          query: any(named: 'query'),
          launchableOnly: any(named: 'launchableOnly'),
          limit: any(named: 'limit'),
        ),
      );
    });

    test('asks for no labels when no package is named', () async {
      expect(await source().labels(const {}), isEmpty);
      verifyNever(() => core.appsLabel(any()));
    });

    test('answers no labels when the lookup throws', () async {
      when(() => core.appsLabel(any())).thenThrow(Exception('died'));

      expect(await source().labels({'com.android.chrome'}), isEmpty);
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

    test('lists the programs by name, whatever the case', () async {
      when(() => core.listInstalledApps()).thenAnswer(
        (_) async => const [
          InstalledApp(name: 'chrome', path: r'C:\c.exe', process: 'c.exe'),
          InstalledApp(name: 'Zoom', path: r'C:\z.exe', process: 'z.exe'),
          InstalledApp(name: 'Alpha', path: r'C:.exe', process: 'a.exe'),
        ],
      );

      final apps = valueOf(await source().list());

      expect(apps.map((app) => app.label), ['Alpha', 'chrome', 'Zoom']);
    });

    test('leaves out every build of this app, whatever the case', () async {
      when(() => core.listInstalledApps()).thenAnswer(
        (_) async => const [
          InstalledApp(
            name: 'Glitch',
            path: r'C:\Program Files\Glitch\glitch_vpn.exe',
            process: 'glitch_vpn.exe',
          ),
          InstalledApp(
            name: 'Glitch',
            path: r'C:\Program Files\Glitch\Glitch.exe',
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

    test('has no app labels', () async {
      expect(await source().labels({'a.b'}), isEmpty);
      verifyNever(() => core.appsLabel(any()));
      verifyNever(
        () => core.appsListing(
          any(),
          query: any(named: 'query'),
          launchableOnly: any(named: 'launchableOnly'),
          limit: any(named: 'limit'),
        ),
      );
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
