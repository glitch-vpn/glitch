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
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/main.dart' as app;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../test/support/system_folders.dart';
import '../../tool/fake_provider/server.dart';
import '../../tool/fake_provider/vless_server.dart';
import 'device.dart';

/// Answers only through one of the scenario's servers.
final site = Uri.http('a-site.$sitesBehindServer');

/// What the core measures a session by, in place of an address on the internet.
final _ping = Uri.http('ping.$sitesBehindServer');

/// What a person does in the app, in the words of the device's language. Each
/// verb waits for what it needs and fails by name when that does not come.
class Glitch {
  Glitch(this._tester, this._device);

  final WidgetTester _tester;
  final Device _device;
  final _servers = <FakeVlessServer>[];
  ProviderContainer? _app;

  static const _screenLimit = Duration(seconds: 15);
  static const _startLimit = Duration(seconds: 40);

  /// Servers on this device, which the subscription hands out.
  Future<List<FakeVlessServer>> startServers(List<String> names) async {
    for (final name in names) {
      final server = await FakeVlessServer.start(name: name);
      addTearDown(server.close);
      _servers.add(server);
    }
    return _servers;
  }

  /// Opens the app on folders of its own, so a scenario meets neither what an
  /// earlier one left nor the data of a Glitch in use on this device.
  Future<void> openForTheFirstTime() async {
    PathProviderPlatform.instance = SystemFolders(
      await Directory.systemTemp.createTemp('glitch_scenario_'),
    );
    await app.main();
    await _see(find.text(t.onboarding.addServers.title), within: _startLimit);
    final opened =
        _app = ProviderScope.containerOf(
          _tester.element(find.byType(GlitchApp)),
        );
    final vpn = opened.read(vpnServiceProvider);
    addTearDown(vpn.disconnect);
    await vpn.setLogLevel(LogLevelChoice.debug);
    await opened.read(settingsRepositoryProvider).setProbeAddress('$_ping');
  }

  Future<void> addSubscription() async {
    final provider = await FakeProviderServer.start(
      port: 0,
      liveLinks: [for (final server in _servers) server.link],
    );
    addTearDown(provider.close);
    await press(t.onboarding.addServers.pasteLink);
    await Clipboard.setData(
      ClipboardData(text: '${provider.baseUri}/sub/live'),
    );
    await press(t.accessibility.paste);
    await press(t.addConfig.submit);
    await _see(find.text(t.addConfig.addedTitle));
    await press(t.addConfig.done);
  }

  Future<void> finishFirstRun() async {
    await press(t.common.next);
    await press(t.common.next);
    await press(t.common.done);
    await _see(_control(t.accessibility.connect));
  }

  Future<void> connect() async {
    final consents = _app!.read(systemConsentsProvider);
    final vpnAllowed = await _app!.read(vpnConsentProvider.future);
    final asksNotifications =
        await consents.notificationPermissionIsAsked() &&
        !await consents.notificationsAllowed();

    await _press(_control(t.accessibility.connect));
    if (consents.asksVpnConsent && vpnAllowed != true) {
      await press(t.common.kContinue);
      await _device.allowVpn();
    }
    if (asksNotifications) {
      await _see(
        find.text(t.onboarding.notifications.title),
        within: _startLimit,
      );
      await press(t.common.notNow);
    }
    await _see(_control(t.accessibility.disconnect), within: _startLimit);
  }

  Future<void> disconnect() async {
    await _press(_control(t.accessibility.disconnect));
    await _see(_control(t.accessibility.connect));
  }

  Future<String?> open(Uri address) => _device.open(address);

  /// Presses what carries [label], once it is enabled.
  Future<void> press(String label) => _press(
    find.byElementPredicate((element) {
      if (element.widget case Text(:final data) when data == label) {
        final button = element.findAncestorWidgetOfExactType<GlitchButton>();
        return button == null || button.onPressed != null;
      }
      return false;
    }, description: 'an enabled «$label»'),
  );

  Finder _control(String label) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
    description: 'the control «$label»',
  );

  /// A press names one control: `tap` refuses two that carry the same words.
  Future<void> _press(Finder target) async {
    await _see(target);
    await _tester.tap(target.hitTestable());
    await _tester.pump();
  }

  /// Waits until [target] is on the screen with nothing over it.
  Future<void> _see(Finder target, {Duration within = _screenLimit}) async {
    final waited = Stopwatch()..start();
    while (target.hitTestable().evaluate().isEmpty) {
      if (waited.elapsed > within) {
        fail('${target.describeMatch(Plurality.one)} did not come in $within');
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
    final app = _app;
    if (app == null) return;
    for (final line in app.read(vpnServiceProvider).recentLogs) {
      debugPrintSynchronously(
        '${line.at} ${line.level.name} ${line.component} ${line.message}',
      );
    }
  }
}
