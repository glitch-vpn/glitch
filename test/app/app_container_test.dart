// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_container.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Glitch VPN',
      packageName: 'io.github.glitchvpn',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });
  tearDown(() => adoptUiContainer(null));

  group('the system start container', () {
    test('is the running UI container, left alive afterwards', () async {
      final ui = ProviderContainer(
        overrides: [appVersionProvider.overrideWithValue('ui')],
      );
      addTearDown(ui.dispose);
      adoptUiContainer(ui);

      final used = await withSystemStartContainer((c) async => c);

      expect(identical(used, ui), isTrue);
      expect(ui.read(appVersionProvider), 'ui');
    });

    test('is a container of its own, disposed afterwards, with none', () async {
      late String version;
      final used = await withSystemStartContainer((c) async {
        version = c.read(appVersionProvider);
        return c;
      });

      expect(version, '1.2.3');
      expect(() => used.read(appVersionProvider), throwsStateError);
    });
  });
}
