// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/connect_look_provider.dart';
import 'package:glitch_vpn/app/home_style.dart';
import 'package:glitch_vpn/app/television.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../support/fixtures.dart' as fixtures;

enum _Device { phone, desktop, television }

void main() {
  /// The device decides what the style may be and what the shell is, so the
  /// platform and the television probe are set, not a shell.
  Future<ProviderContainer> open({
    _Device device = _Device.phone,
    HomeStyle style = HomeStyle.button,
    ConnectLookChoice? look,
    bool loaded = true,
  }) async {
    debugDefaultTargetPlatformOverride = switch (device) {
      _Device.desktop => TargetPlatform.windows,
      _Device.phone || _Device.television => TargetPlatform.android,
    };
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final container = ProviderContainer(
      overrides: [
        isTelevisionProvider.overrideWith(
          (ref) async => device == _Device.television,
        ),
        preferencesProvider.overrideWith(
          (ref) =>
              loaded
                  ? Stream.value(
                    fixtures.preferences(homeStyle: style, connectLook: look),
                  )
                  : const Stream.empty(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(preferencesProvider, (_, _) {});
    container.listen(isTelevisionProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  group('the Home style in force', () {
    test('is Button while the preferences load', () async {
      final container = await open(loaded: false, style: HomeStyle.list);

      expect(container.read(homeStyleProvider), HomeStyle.button);
    });

    test('is Button until chosen', () async {
      final container = await open();

      expect(container.read(homeStyleProvider), HomeStyle.button);
    });

    test('follows the stored List on every device', () async {
      for (final device in _Device.values) {
        final container = await open(device: device, style: HomeStyle.list);

        expect(
          container.read(homeStyleProvider),
          HomeStyle.list,
          reason: device.name,
        );
      }
    });

    test('keeps a stored Table on the desktop', () async {
      final container = await open(
        device: _Device.desktop,
        style: HomeStyle.table,
      );

      expect(container.read(homeStyleProvider), HomeStyle.table);
    });

    test('reads a stored Table as Button off the desktop', () async {
      for (final device in [_Device.phone, _Device.television]) {
        final container = await open(device: device, style: HomeStyle.table);

        expect(
          container.read(homeStyleProvider),
          HomeStyle.button,
          reason: device.name,
        );
      }
    });
  });

  group('the connect look in force', () {
    test('is Glitch Dog by default off the television', () async {
      for (final device in [_Device.phone, _Device.desktop]) {
        final container = await open(device: device);

        expect(
          container.read(connectLookChoiceProvider),
          ConnectLookChoice.glitchDog,
          reason: device.name,
        );
      }
    });

    test('is Power Comet by default on the television', () async {
      final container = await open(device: _Device.television);

      expect(
        container.read(connectLookChoiceProvider),
        ConnectLookChoice.powerComet,
      );
    });

    test('is the platform default while the preferences load', () async {
      final container = await open(device: _Device.television, loaded: false);

      expect(
        container.read(connectLookChoiceProvider),
        ConnectLookChoice.powerComet,
      );
    });

    test('is the stored choice wherever it stands', () async {
      for (final device in [_Device.phone, _Device.television]) {
        for (final look in ConnectLookChoice.values) {
          final container = await open(device: device, look: look);

          expect(
            container.read(connectLookChoiceProvider),
            look,
            reason: device.name,
          );
        }
      }
    });
  });
}
