// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/connect_look_provider.dart';
import 'package:glitch_vpn/app/home_style.dart';
import 'package:glitch_vpn/app/shell/shell_mode_provider.dart';
import 'package:glitch_vpn/app/television.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../support/fixtures.dart' as fixtures;

enum _Device { phone, desktop, television }

void main() {
  Future<ProviderContainer> open({
    ShellMode mode = ShellMode.mobile,
    HomeStyle style = HomeStyle.button,
    ConnectLookChoice? look,
    bool loaded = true,
  }) async {
    final container = ProviderContainer(
      overrides: [
        shellModeProvider.overrideWithValue(mode),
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
    await pumpEventQueue();
    return container;
  }

  const devices = _Device.values;

  /// The device decides what the style may be, so the platform and the
  /// television probe are set, not the shell the style itself chooses.
  Future<ProviderContainer> openOn(
    _Device device, {
    required HomeStyle style,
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
          (ref) => Stream.value(fixtures.preferences(homeStyle: style)),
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
      for (final device in devices) {
        final container = await openOn(device, style: HomeStyle.list);

        expect(
          container.read(homeStyleProvider),
          HomeStyle.list,
          reason: device.name,
        );
      }
    });

    test('keeps a stored Table on the desktop', () async {
      final container = await openOn(_Device.desktop, style: HomeStyle.table);

      expect(container.read(homeStyleProvider), HomeStyle.table);
    });

    test('reads a stored Table as Button off the desktop', () async {
      for (final device in [_Device.phone, _Device.television]) {
        final container = await openOn(device, style: HomeStyle.table);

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
      for (final mode in [
        ShellMode.mobile,
        ShellMode.tablet,
        ShellMode.desktopSimple,
        ShellMode.desktopAdvanced,
      ]) {
        final container = await open(mode: mode);

        expect(
          container.read(connectLookChoiceProvider),
          ConnectLookChoice.glitchDog,
          reason: '$mode',
        );
      }
    });

    test('is Power Comet by default on the television', () async {
      final container = await open(mode: ShellMode.television);

      expect(
        container.read(connectLookChoiceProvider),
        ConnectLookChoice.powerComet,
      );
    });

    test('is the platform default while the preferences load', () async {
      final container = await open(mode: ShellMode.television, loaded: false);

      expect(
        container.read(connectLookChoiceProvider),
        ConnectLookChoice.powerComet,
      );
    });

    test('is the stored choice wherever it stands', () async {
      for (final mode in [ShellMode.mobile, ShellMode.television]) {
        for (final look in ConnectLookChoice.values) {
          final container = await open(mode: mode, look: look);

          expect(
            container.read(connectLookChoiceProvider),
            look,
            reason: '$mode',
          );
        }
      }
    });
  });
}
