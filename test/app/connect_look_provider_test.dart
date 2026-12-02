// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/connect_look_provider.dart';
import 'package:glitch_vpn/app/shell/shell_mode_provider.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/connect_looks/mascot_look.dart';
import 'package:glitch_vpn/core/ui/connect_looks/power_comet_look.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../support/fixtures.dart' as fixtures;

void main() {
  Future<Type> lookWorn({
    required ShellMode mode,
    ConnectLookChoice? choice,
  }) async {
    final container = ProviderContainer(
      overrides: [
        shellModeProvider.overrideWithValue(mode),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(fixtures.preferences(connectLook: choice)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(preferencesProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(connectLookProvider).runtimeType;
  }

  test('the television wears Power Comet until a choice is made', () async {
    expect(await lookWorn(mode: ShellMode.television), PowerCometLook);
  });

  test('every other shell wears the mascot until a choice is made', () async {
    for (final mode in ShellMode.values.where((mode) => !mode.isTelevision)) {
      expect(await lookWorn(mode: mode), MascotLook, reason: mode.name);
    }
  });

  test('a stored choice is worn on every shell', () async {
    for (final mode in ShellMode.values) {
      expect(
        await lookWorn(mode: mode, choice: ConnectLookChoice.glitchDog),
        MascotLook,
        reason: mode.name,
      );
      expect(
        await lookWorn(mode: mode, choice: ConnectLookChoice.powerComet),
        PowerCometLook,
        reason: mode.name,
      );
    }
  });
}
