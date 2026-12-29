// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../fake_provider/server.dart';
import '../fake_provider/vless_server.dart';

/// The app under test: a release build with an id of its own, so that another
/// Glitch on the device is never touched. run.dart builds it.
const app = 'io.github.glitchvpn.glitch.outlives';

/// The name it has on the device, `android/app/src/outlives` holds it.
const _name = 'Glitch under test';
const _apk = 'build/app/outputs/flutter-apk/app-github-release.apk';
const _apkOnDevice = '/data/local/tmp/glitch-devices.apk';
const _viewOnDevice = '/data/local/tmp/glitch-devices.xml';
const _tile = '$app/io.github.glitchvpn.glitch.QuickTileService';
const _providerPort = 18582;

/// How long a person waits for a page or a screen before calling it broken. The
/// television needs most of it for the first screen it draws.
const patience = Duration(seconds: 40);

/// What [read] gives once it [holds], or when [within] is over.
Future<T> until<T>(
  Future<T> Function() read,
  bool Function(T) holds, {
  Duration within = patience,
}) async {
  final waited = Stopwatch()..start();
  while (true) {
    final value = await read();
    if (holds(value) || waited.elapsed > within) return value;
  }
}

/// A control as a screen reader finds it.
typedef Control =
    ({
      String label,
      String id,
      String kind,
      bool enabled,
      bool focused,
      int x,
      int y,
    });

/// A phone or a television attached to this computer, as the person who holds
/// it uses it: its screen is read and pressed over adb. It gets the app at
/// [install] and is given back without it.
class AndroidDevice {
  AndroidDevice._(this.serial);

  /// The one attached television, or the one attached phone.
  static Future<AndroidDevice> attached({required bool television}) async {
    final listed = await Process.run('adb', ['devices']);
    final found = <AndroidDevice>[];
    for (final line in const LineSplitter().convert('${listed.stdout}')) {
      if (!line.endsWith('\tdevice')) continue;
      final device = AndroidDevice._(line.split('\t').first);
      final features = await device.shell('pm list features');
      if (features.contains('android.software.leanback') == television) {
        found.add(device);
      }
    }
    return found.single;
  }

  final String serial;

  /// Runs on this computer and is reached over Wi-Fi, so it is gone with it.
  late final FakeVlessServer server;

  Future<String> _adb(List<String> arguments, {String input = ''}) async {
    final adb = await Process.start('adb', ['-s', serial, ...arguments]);
    adb.stdin.write(input);
    await adb.stdin.close();
    final said =
        await [
          adb.stdout,
          adb.stderr,
        ].map((stream) => stream.transform(utf8.decoder).join()).wait;
    return said.join();
  }

  Future<String> shell(String script) =>
      _adb(const ['shell', 'sh'], input: '$script\n');

  /// Asks until the answer holds [words].
  Future<void> waitFor(
    String question,
    String words, {
    Duration within = patience,
  }) async {
    final said = await until(
      () => shell(question),
      (said) => said.contains(words),
      within: within,
    );
    expect(said, contains(words));
  }

  /// A new install, with Android's consents given and the subscription of a
  /// server beside this test ready to be added.
  Future<void> install({bool largeAuto = false}) async {
    expect(await _vpns(), '0', reason: 'a VPN is on: turn it off first');
    final power = await shell('dumpsys power | grep mWakefulness=');
    if (power.contains('Asleep')) addTearDown(() => key('SLEEP'));
    addTearDown(giveBack);
    await giveBack();
    final locale = await shell('getprop persist.sys.locale');
    await LocaleSettings.setLocaleRaw(locale.trim());
    await _adb(const ['push', _apk, _apkOnDevice]);
    expect(await _installApk(), contains('Success'));
    await shell(
      'pm grant $app android.permission.POST_NOTIFICATIONS; '
      'appops set $app ACTIVATE_VPN allow',
    );
    await _startServer(largeAuto);
  }

  /// MIUI asks on the screen about every install over adb.
  Future<String> _installApk() async {
    var installed = false;
    final said = shell('pm install -r $_apkOnDevice').whenComplete(() {
      installed = true;
    });
    while (!installed) {
      final window = await shell('dumpsys window | grep mCurrentFocus');
      if (!window.contains('AdbInstallActivity')) continue;
      final install = (await screen()).firstWhereOrNull(
        (control) => control.id == 'android:id/button2',
      );
      if (install != null) await _tapAt(install);
    }
    return said;
  }

  Future<void> _startServer(bool largeAuto) async {
    final addresses = await shell('ip -4 addr show wlan0');
    final network =
        RegExp(r'inet (\d+\.\d+\.\d+\.)').firstMatch(addresses)![1]!;
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    );
    server = await FakeVlessServer.start(
      name: 'Harbor 01',
      address: interfaces
          .expand((each) => each.addresses)
          .firstWhere((address) => address.address.startsWith(network)),
    );
    addTearDown(server.close);
    final provider = await FakeProviderServer.start(
      port: 0,
      liveLinks: [
        if (largeAuto)
          for (var index = 0; index < 50; index++)
            Uri.parse(server.link)
                .replace(
                  userInfo:
                      '11111111-2222-3333-4444-${index.toString().padLeft(12, '0')}',
                  fragment: 'Refused $index',
                )
                .toString(),
        server.link,
      ],
    );
    addTearDown(provider.close);
    await _adb(['reverse', 'tcp:$_providerPort', 'tcp:${provider.port}']);
  }

  /// Nothing of this test is left on the device, and no VPN of its.
  Future<void> giveBack() async {
    await shell(
      'cmd statusbar remove-tile $_tile; cmd statusbar collapse; '
      'pm uninstall $app; rm -f $_apkOnDevice $_viewOnDevice; '
      'dumpsys deviceidle unforce; dumpsys battery reset; svc wifi enable; '
      'settings delete global hide_error_dialogs; '
      'input keyevent KEYCODE_WAKEUP',
    );
    await _adb(['reverse', '--remove', 'tcp:$_providerPort']);
  }

  /// Follows [link] in another app, a browser say.
  Future<void> follow(String link) =>
      shell("am start -W -a android.intent.action.VIEW -d '$link' $app");

  Future<void> followSubscriptionLink() =>
      follow('glitch://add/http://127.0.0.1:$_providerPort/sub/live');

  Future<void> open() => shell('am start -W -n $app/$app.launcher.Glitch');

  Future<void> stop() => shell('am force-stop $app');

  Future<void> crash() => shell(
    'settings put global hide_error_dialogs 1; old=\$(pidof $app); '
    'am crash $app; while [ "\$(pidof $app)" = "\$old" ]; do sleep 0.1; done',
  );

  /// Opens the list of recent apps and sweeps this one away. MIUI has its card
  /// go to the side.
  Future<void> sweepOutOfRecents() async {
    await open();
    await key('APP_SWITCH');
    final card = await find(
      'the card of $_name',
      (control) => control.label.startsWith(_name),
    );
    await shell('input swipe ${card.x} ${card.y + 300} 0 ${card.y + 300} 150');
    await key('HOME');
  }

  /// Ends the app as Android does for the memory.
  Future<void> endInBackground() => shell(
    'input keyevent KEYCODE_HOME; '
    'while pidof $app; do am kill $app; sleep 0.1; done',
  );

  /// Dark and unplugged, in Android's deepest idle from the start: by itself it
  /// comes to that in an hour or more.
  Future<void> sleep(Duration time) async {
    await shell(
      'dumpsys battery unplug; input keyevent KEYCODE_SLEEP; '
      'dumpsys deviceidle force-idle deep',
    );
    await Future<void>.delayed(time);
  }

  Future<void> wake(String pin) async {
    await shell('dumpsys deviceidle unforce; dumpsys battery reset');
    await _unlock(pin);
  }

  /// MIUI starts an app by itself, after a crash and after a restart, only where
  /// its Autostart has it on, and what a shell sets of that does not last.
  Future<void> allowAutostart() async {
    final miui = await shell('getprop ro.miui.ui.version.name');
    if (miui.trim().isEmpty) return;
    await shell(
      'am start -W --activity-clear-task -n com.miui.securitycenter/'
      'com.miui.permcenter.autostart.AutoStartManagementActivity',
    );
    final row = await until(() async {
      final shown = await screen();
      final found = shown.firstWhereOrNull((control) => control.label == _name);
      if (found == null) await shell('input swipe 500 1800 500 1000 600');
      return found;
    }, (row) => row != null);
    await _tapAt(row!);
    await waitFor('appops get $app 10008 | grep ignore || echo on', 'on');
    await key('HOME');
  }

  Future<void> restart(String pin) async {
    await _adb(const ['reboot']);
    await until(
      () => shell('getprop sys.boot_completed'),
      (said) => said.trim() == '1',
      within: const Duration(minutes: 3),
    );
    await _unlock(pin);
  }

  /// Types [pin] once, and only into the lock's own field: on a phone that is
  /// not locked it would go into whatever is open.
  Future<void> _unlock(String pin) async {
    const isLocked =
        "dumpsys trust | grep -F '(current)' | grep -q deviceLocked=1";
    final said = await until(
      () => shell(
        'input keyevent KEYCODE_WAKEUP; sleep 1; '
        'if $isLocked; then input swipe 500 1800 500 400; sleep 1; '
        'if $_pinFieldHasFocus && $isLocked; then '
        "input text '$pin'; input keyevent KEYCODE_ENTER; sleep 3; "
        '$isLocked && echo refused || echo unlocked; fi; '
        'else echo unlocked; fi',
      ),
      // Android makes a person wait after five wrong ones.
      (said) => said.contains(RegExp('unlocked|refused')),
    );
    expect(said, contains('unlocked'));
  }

  /// Read from what Android's own screens say of themselves: `uiautomator`
  /// waits for a screen at rest, and a VPN's notification changes each second.
  static const _pinFieldHasFocus =
      "dumpsys window | grep -q 'mCurrentFocus=.*NotificationShade}' && "
      'ui=\$(dumpsys activity service com.android.systemui) && '
      'echo "\$ui" | grep -q mBouncerFullyShown=true && '
      "echo \"\$ui\" | grep -q '{[^ ]* V[^ ]* [.]F[^}]*id/pinEntry}'";

  Future<void> putTileInShade() async {
    await shell('cmd statusbar add-tile $_tile');
    await tileSays(t.home.status.notConnected);
  }

  /// The app takes a press within a second of the tile's change for one on what
  /// the tile showed before (`TileOffer`), so this one waits as a hand does.
  Future<void> pressTile() =>
      shell('sleep 1.5; cmd statusbar click-tile $_tile');

  Future<void> tileSays(String words) => waitFor(
    'dumpsys activity service com.android.systemui/.SystemUIService '
    "| grep 'spec=custom($app/'",
    words,
  );

  /// How many VPNs Android has up.
  Future<String> _vpns() async =>
      (await shell(
        'dumpsys connectivity '
        "| grep -cE 'NetworkAgentInfo.*(VPN CONNECTED|type: VPN.*CONNECTED/)'",
      )).trim();

  /// The number Android gave the VPN that is up: every new one gets its own.
  Future<String> vpnNumber() async {
    final networks = await shell(
      "dumpsys connectivity | grep 'NetworkAgentInfo.*VPN CONNECTED'",
    );
    return RegExp(r'network\{\d+\}').firstMatch(networks)?[0] ?? 'no VPN';
  }

  Future<void> vpnIsGone() async =>
      expect(await until(_vpns, (vpns) => vpns == '0'), '0');

  /// The site behind the server as another program on the device reads it, once
  /// it opens, or null.
  Future<String?> siteOpens({Duration within = patience}) =>
      until(_readSite, (page) => page != null, within: within);

  Future<String?> _readSite() async {
    final said = await shell(
      "(printf 'GET / HTTP/1.0\\r\\nHost: $siteBehindServer\\r\\n\\r\\n'; "
      'sleep 3) | timeout 5 nc $siteBehindServer 80 | tail -n 1',
    );
    return said.contains(server.page) ? server.page : null;
  }

  /// What is on the screen for a screen reader. The app draws it for one only
  /// once asked, so an empty answer is asked again.
  Future<List<Control>> screen() async {
    final view = await shell(
      'uiautomator dump $_viewOnDevice >/dev/null 2>&1; cat $_viewOnDevice',
    );
    return [
      for (final node in RegExp('<node [^>]*bounds=[^>]*>').allMatches(view))
        _control({
          for (final pair in RegExp('([a-z-]+)="([^"]*)"').allMatches(node[0]!))
            pair[1]!: pair[2]!,
        }),
    ];
  }

  Control _control(Map<String, String> node) {
    final edges =
        RegExp(r'\d+')
            .allMatches(node['bounds']!)
            .map((edge) => int.parse(edge[0]!))
            .toList();
    final said = node['content-desc'] ?? '';
    return (
      label: (said.isEmpty ? node['text'] ?? '' : said).replaceAll(
        '&#10;',
        '\n',
      ),
      id: node['resource-id'] ?? '',
      kind: node['class'] ?? '',
      enabled: node['enabled'] == 'true',
      focused: node['focused'] == 'true',
      x: (edges[0] + edges[2]) ~/ 2,
      y: (edges[1] + edges[3]) ~/ 2,
    );
  }

  /// The enabled control that [is_] is, once it has come and stands still, or a
  /// failure that names it [what].
  Future<Control> find(String what, bool Function(Control) is_) async {
    Control? before;
    var shown = const <Control>[];
    final waited = Stopwatch()..start();
    while (waited.elapsed < patience) {
      shown = await screen();
      final now = shown.firstWhereOrNull(
        (control) => control.enabled && is_(control),
      );
      if (now != null && now == before) return now;
      before = now;
    }
    final labels = shown.map((control) => control.label);
    fail('«$what» did not come. On the screen: ${labels.join(' | ')}');
  }

  Future<Control> see(String label) =>
      find(label, (control) => control.label == label);

  Future<void> press(String label) async => _tapAt(await see(label));

  /// Types into the one field on the screen. Its keyboard can come late and take
  /// the first letters, so what is not all there is typed again.
  Future<void> type(String text) async {
    bool isField(Control control) => control.kind.endsWith('EditText');
    await until(() async {
      await _tapAt(await find('a field', isField));
      await shell(
        'input keyevent KEYCODE_MOVE_END ${'KEYCODE_DEL ' * 40}; '
        "input text '$text'",
      );
      return (await find('a field', isField)).label;
    }, (typed) => typed.contains(text));
  }

  /// The row named [label], whose description or value follows.
  Future<void> pressRow(String label) async =>
      _tapAt(await find(label, (control) => control.label.startsWith(label)));

  Future<void> _tapAt(Control control) =>
      shell('input tap ${control.x} ${control.y}');

  Future<void> key(String name) => shell('input keyevent KEYCODE_$name');

  /// Walks with the remote's arrows to the control that begins with [label],
  /// and presses OK on it.
  Future<void> choose(String label) async {
    bool isIt(Control control) => control.label.startsWith(label);
    for (var step = 0; step < 25; step++) {
      final target = await find(label, isIt);
      final here = (await screen()).lastWhereOrNull(
        (control) => control.focused && control.label.isNotEmpty,
      );
      if (here != null && isIt(here)) return key('DPAD_CENTER');
      final right = target.x - (here?.x ?? 0);
      final down = target.y - (here?.y ?? 0);
      await key(
        down.abs() > 20
            ? (down > 0 ? 'DPAD_DOWN' : 'DPAD_UP')
            : (right > 0 ? 'DPAD_RIGHT' : 'DPAD_LEFT'),
      );
    }
    fail('The remote does not reach «$label»');
  }
}
