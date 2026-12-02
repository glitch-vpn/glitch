// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/window_sizer.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';

import '../support/provider_container.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late List<ShellMode> drawn;
  late Completer<void> landing;

  Future<void> slowResize(ShellMode mode) => landing.future;

  Future<void> choose({required bool advanced}) async {
    await container
        .read(settingsRepositoryProvider)
        .setHomeStyle(advanced ? HomeStyle.table : HomeStyle.button);
    await pumpEventQueue();
  }

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    db = AppDatabase.inMemory();
    addTearDown(db.close);
    landing = Completer<void>();
    drawn = [];
    container = makeContainer(
      db,
      overrides: [windowResizerProvider.overrideWithValue(slowResize)],
    );
    container.listen(
      drawnShellModeProvider,
      (_, mode) => drawn.add(mode),
      fireImmediately: true,
    );
    await choose(advanced: false);
    landing.complete();
    await pumpEventQueue();
    drawn.clear();
    landing = Completer<void>();
  });

  test('the advanced shell is not drawn before the window has grown', () async {
    await choose(advanced: true);

    expect(drawn, isEmpty);
    expect(container.read(drawnShellModeProvider), ShellMode.desktopSimple);

    landing.complete();
    await pumpEventQueue();

    expect(drawn, [ShellMode.desktopAdvanced]);
  });

  test(
    'the simple shell is drawn at once, before the window shrinks',
    () async {
      landing.complete();
      await choose(advanced: true);
      drawn.clear();
      landing = Completer<void>();

      await choose(advanced: false);

      expect(drawn, [ShellMode.desktopSimple]);
    },
  );

  test('a choice made while the window grows is the one drawn', () async {
    await choose(advanced: true);
    await choose(advanced: false);
    landing.complete();
    await pumpEventQueue();

    expect(container.read(drawnShellModeProvider), ShellMode.desktopSimple);
    expect(drawn, isNot(contains(ShellMode.desktopAdvanced)));
  });

  test('a phone draws its shell without waiting for a window', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final phone = makeContainer(
      db,
      overrides: [windowResizerProvider.overrideWithValue(slowResize)],
    );

    expect(phone.read(drawnShellModeProvider), ShellMode.mobile);
  });
}
