// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/glitch_app.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/home/application/permission_schedule.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/main.dart' as glitch;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:patrol/patrol.dart';

import '../../test/support/no_internet.dart';
import '../../test/support/system_folders.dart';
import '../../tool/fake_provider/server.dart';
import '../../tool/fake_provider/vless_server.dart';
import 'another_program.dart';

/// Opens through one of the scenario's servers and nowhere else.
final site = Uri.http(siteBehindServer);

/// Anybody's page, by address. While the VPN is on, it opens only past the VPN.
final outside = Uri.parse('http://1.0.0.1/cdn-cgi/trace');

/// What the core measures a session by, in place of an address on the internet.
final _ping = Uri.http(pingBehindServer);

/// What a person does in the app, in the words of the device's language. Each
/// verb ends when what it says has happened, and fails by name when that does
/// not come. What one scenario alone needs is a function in its own file, made
/// of [press], [see], [set], [app] and [android].
class Glitch {
  Glitch(this._tester, {this.android});

  static const _patience = Duration(seconds: 40);

  final WidgetTester _tester;

  /// Presses what is Android's own; null on Windows.
  final AndroidAutomator? android;
  final _servers = <FakeVlessServer>[];

  /// Hands out the servers of [startServers].
  late final FakeProviderServer provider;

  /// The running app's own container, once it is open.
  late final ProviderContainer app;

  /// Servers on this device, and the provider whose subscription names them.
  Future<List<FakeVlessServer>> startServers(List<String> names) async {
    for (final name in names) {
      final server = await FakeVlessServer.start(name: name);
      addTearDown(server.close);
      _servers.add(server);
    }
    provider = await FakeProviderServer.start(
      port: 0,
      liveLinks: [for (final server in _servers) server.link],
    );
    addTearDown(provider.close);
    return _servers;
  }

  /// Opens the app on an empty folder of its own, so a scenario meets neither
  /// what an earlier one left nor the data of a Glitch in use on this device.
  Future<void> openForTheFirstTime() async {
    final folder = Directory('${Directory.systemTemp.path}/glitch_scenario');
    if (folder.existsSync()) await folder.delete(recursive: true);
    PathProviderPlatform.instance = SystemFolders(folder);
    HttpOverrides.global = NoInternet();
    await glitch.main();
    await see(find.text(t.onboarding.addServers.title));
    app = ProviderScope.containerOf(_tester.element(find.byType(GlitchApp)));
    final vpn = app.read(vpnServiceProvider);
    addTearDown(vpn.disconnect);
    await vpn.setLogLevel(LogLevelChoice.debug);
    await set((settings) => settings.setProbeAddress('$_ping'));
  }

  /// Writes a setting the scenario stands on.
  Future<void> set(
    Future<Result<void, Object>> Function(SettingsRepository settings) write,
  ) async {
    final written = await write(app.read(settingsRepositoryProvider));
    expect(written, isA<Ok<void, Object>>(), reason: 'the setting is written');
  }

  Future<void> addSubscription() async {
    await press(t.onboarding.addServers.pasteLink);
    await Clipboard.setData(
      ClipboardData(text: '${provider.baseUri}/sub/live'),
    );
    await press(t.accessibility.paste);
    await press(t.addConfig.submit);
    await see(find.text(t.addConfig.addedTitle));
    await press(t.addConfig.done);
  }

  Future<void> finishFirstRun() async {
    await press(t.common.next);
    await press(t.common.next);
    await press(t.common.done);
    await see(control(t.accessibility.connect));
  }

  /// Connects, with yes to the VPN and Not now to notifications where this
  /// connect is the one that asks. Ends when Home says Connected.
  Future<void> connect() async {
    final consents = app.read(systemConsentsProvider);
    final asksVpn =
        consents.asksVpnConsent &&
        await app.read(vpnConsentProvider.future) != true;
    final asksNotifications =
        !app.read(notificationRationaleAskProvider) &&
        await consents.notificationPermissionIsAsked() &&
        !await consents.notificationsAllowed();

    await pressOn(control(t.accessibility.connect));
    if (asksVpn) {
      await press(t.common.kContinue);
      await android!.tap(AndroidSelector(resourceName: 'android:id/button1'));
    }
    if (asksNotifications) await press(t.common.notNow);
    await see(find.text(t.connectionInfo.state.connected));
  }

  /// Ends when Home says Not connected: Connect alone is there from the press
  /// on, while the session still stops.
  Future<void> disconnect() async {
    await pressOn(control(t.accessibility.disconnect));
    await see(find.text(t.home.status.notConnected));
  }

  /// The page as another program on this device reads it, or null when it does
  /// not open. The provider's page, which no VPN carries, shows that the
  /// program can read one.
  Future<String?> open(Uri address) async {
    final page = await openInAnotherProgram(address);
    if (page == null && await openInAnotherProgram(provider.baseUri) == null) {
      fail('Nobody could look at $address: the provider does not open either');
    }
    return page;
  }

  /// The page once it opens with nothing pressed, or null when it does not.
  Future<String?> openInTime(Uri address) async {
    final waited = Stopwatch()..start();
    while (true) {
      final page = await open(address);
      if (page != null || waited.elapsed > _patience) return page;
      for (var frame = 0; frame < 20; frame++) {
        await _tester.pump(const Duration(milliseconds: 50));
      }
    }
  }

  /// Presses what carries [label].
  Future<void> press(String label) => pressOn(
    find.byElementPredicate((element) {
      final button = element.findAncestorWidgetOfExactType<GlitchButton>();
      return element.widget is Text &&
          (element.widget as Text).data == label &&
          (button == null || button.onPressed != null && !button.loading);
    }, description: 'an enabled «$label»'),
  );

  /// The enabled control a screen reader calls [label].
  Finder control(String label) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == label &&
        widget.properties.enabled != false,
    description: 'the enabled control «$label»',
  );

  /// A press names one control: `tap` refuses two that carry the same words.
  Future<void> pressOn(Finder target) async {
    await see(target);
    debugPrintSynchronously('Pressing ${target.describeMatch(Plurality.one)}');
    await _tester.tap(target.hitTestable());
    await _tester.pump();
  }

  /// Waits until [target] is on the screen with nothing over it. A failure
  /// names what is there instead.
  Future<void> see(Finder target) async {
    final waited = Stopwatch()..start();
    while (target.hitTestable().evaluate().isEmpty) {
      if (waited.elapsed > _patience) {
        String words(Finder texts) => _tester
            .widgetList<Text>(texts)
            .map((text) => text.data)
            .nonNulls
            .join(' | ');
        final all = find.byType(Text, skipOffstage: false);
        fail(
          '${target.describeMatch(Plurality.one)} did not come in $_patience. '
          'On the screen: ${words(find.byType(Text).hitTestable())}. '
          'In the whole app, also out of sight: ${words(all)}',
        );
      }
      final drawn = target.evaluate();
      if (drawn.isNotEmpty) await Scrollable.ensureVisible(drawn.first);
      await _tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// What a failure is read from: what each server was asked for, then the
  /// app's and the core's log.
  void printRecords() {
    for (final server in _servers) {
      debugPrintSynchronously('${server.name} was asked for ${server.asked}');
    }
    for (final line in app.read(vpnServiceProvider).recentLogs) {
      debugPrintSynchronously(
        '${line.at} ${line.level.name} ${line.component} ${line.message}',
      );
    }
  }
}
