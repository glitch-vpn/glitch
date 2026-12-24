// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/first_run/first_run_gate.dart';
import 'package:glitch/app/first_run/first_run_import_launch.dart';
import 'package:glitch/app/os_link_listener.dart';
import 'package:glitch/app/os_link_source.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';

import 'fake_os_link_source.dart';
import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'no_servers_store.dart';
import 'pump_screen.dart';

/// What the app shows once the first run is done.
const homeReached = Key('home reached');

/// Takes the first run's writes and answers them the way the store does, by
/// putting them into the preferences the gate and the steps watch.
class FirstRunSettings extends SettingsRepository {
  FirstRunSettings(
    super.db, {
    this.done = false,
    this.homeStyle = HomeStyle.button,
    this.advanced = false,
  }) {
    _publish();
  }

  final _preferences = StreamController<AppPreferences>();
  bool done;
  HomeStyle homeStyle;
  bool advanced;

  Stream<AppPreferences> get preferencesStream => _preferences.stream;

  void _publish() => _preferences.add(
    preferences(
      firstRunDone: done,
      homeStyle: homeStyle,
      desktopAdvanced: advanced,
    ),
  );

  @override
  Future<Result<void, RepositoryFailure>> markFirstRunDone() async {
    done = true;
    _publish();
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setHomeStyle(HomeStyle style) async {
    homeStyle = style;
    _publish();
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setDesktopAdvanced(
    bool advanced,
  ) async {
    this.advanced = advanced;
    _publish();
    return const Ok(null);
  }

  /// Not awaited: a stream nobody listened to never finishes closing.
  void close() => unawaited(_preferences.close());
}

/// The gate over a marker for Home, on a store with the [groups] already
/// added. A phone's frame stands under its status bar.
Future<FirstRunSettings> pumpFirstRun(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
  AppLocale locale = AppLocale.en,
  Size? size,
  double scale = 1,

  /// False where the test gives the view its own system bars.
  bool statusBar = true,
  List<ProviderWithServers> groups = const [],

  /// Groups that change as the test writes them, in place of the fixed
  /// [groups].
  Stream<List<ProviderWithServers>>? groupsStream,

  Map<int, SubscriptionWithProvider> subscriptions = const {},
  NoServersStore? noServersStore,

  /// What stands behind the gate once it is open.
  Widget home = const SizedBox(key: homeReached),
  HomeStyle homeStyle = HomeStyle.button,
  bool advanced = false,
  bool done = false,
  bool importLaunch = false,

  /// False while the stored preferences have not answered yet.
  bool loaded = true,

  /// The links the platform delivers: the gate then stands under the app's
  /// own link listener, as in the app.
  FakeOsLinkSource? links,
  List<Override> overrides = const [],
}) async {
  final db = inMemoryStore();
  final settings = FirstRunSettings(
    db,
    done: done,
    homeStyle: homeStyle,
    advanced: advanced,
  );
  addTearDown(settings.close);
  final gate =
      links == null
          ? FirstRunGate(child: home)
          : OsLinkListener(
            readLink: (raw) async => incomingLinkFrom(raw),
            child: FirstRunGate(child: home),
          );
  await pumpHome(
    tester,
    root: statusBar ? underStatusBar(gate) : gate,
    size: size,
    scale: scale,
    locale: locale,
    mode: mode,
    variant: variant,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(engines: const {VpnEngine.xray, VpnEngine.mihomo}),
        db: db,
        groups: groups,
        groupsStream: groupsStream,
        subscriptions: subscriptions,
        noServersStore: noServersStore,
        preferencesStream:
            loaded ? settings.preferencesStream : const Stream.empty(),
      ),
      if (links != null) osLinkSourceProvider.overrideWithValue(links),
      settingsRepositoryProvider.overrideWithValue(settings),
      if (importLaunch)
        firstRunImportLaunchProvider.overrideWith(_Imported.new),
      ...overrides,
    ],
  );
  return settings;
}

class _Imported extends FirstRunImportLaunch {
  @override
  bool build() => true;
}
