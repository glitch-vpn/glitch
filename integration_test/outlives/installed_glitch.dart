// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:patrol/patrol.dart';

import '../../tool/fake_provider/server.dart';
import '../../tool/fake_provider/vless_server.dart';
import '../support/another_program.dart';

/// The app under test, `flutter build apk --release -P outlives=true`: a release
/// build of this tree with an id of its own. The job puts it at [_apk].
const _app = 'io.github.glitchvpn.glitch.outlives';
const _apk = '/data/local/tmp/outlives.apk';
const _tile = '$_app/io.github.glitchvpn.glitch.QuickTileService';
const _shade = 'com.android.systemui';

/// Android restarts a service a second after its process ended, or ten where
/// another of its restarts was close.
const _patience = Duration(seconds: 15);

/// What a person or Android does to an installed app, from another package, so
/// that [body] goes on when the app's process has ended. The app has one server
/// and is stopped at the start.
void outlives(
  String description,
  Future<void> Function(InstalledGlitch glitch) body,
) {
  patrolTest(description, timeout: const Timeout(Duration(minutes: 2)), (
    patrol,
  ) async {
    // Reading the screen turns accessibility on in this app too, which Flutter
    // would count as a handle the test had left.
    patrol.tester.platformDispatcher.semanticsEnabledTestValue = false;
    await LocaleSettings.useDeviceLocale();
    final glitch = InstalledGlitch._(patrol.platform.android);
    await glitch._prepare();
    await body(glitch);
  });
}

class InstalledGlitch {
  InstalledGlitch._(this._android);

  final AndroidAutomator _android;
  late final FakeVlessServer server;
  late final FakeProviderServer _provider;
  late final String _began;

  Future<void> _prepare() async {
    // The same in every check, each a process of its own: the app keeps its link.
    server = await FakeVlessServer.start(
      name: 'Harbor 01',
      port: 18581,
      userId: List.filled(16, 7),
    );
    addTearDown(server.close);
    _provider = await FakeProviderServer.start(
      port: 18582,
      liveLinks: [server.link],
    );
    addTearDown(_provider.close);
    final consent = await runInAndroid('appops get $_app ACTIVATE_VPN');
    if (!consent.contains('allow')) await _install();
    await _stop();
    addTearDown(_stop);
    _began = (await runInAndroid("date '+%m-%d %H:%M:%S.%N'")).trim();
  }

  /// Android then also forgets the app's last crash and the link that opened it.
  Future<void> _stop() => runInAndroid('am force-stop $_app');

  /// A new install with a subscription, its first run done and Android's
  /// consents given. The VPN's is the last, and says that all of it is there.
  Future<void> _install() async {
    await runInAndroid('pm uninstall $_app');
    expect(await runInAndroid('pm install $_apk'), contains('Success'));
    await addSubscriptionFromLink();
    await press(t.common.next);
    await press(t.onboarding.mode.advanced);
    await press(t.common.done);
    await _openConnectionSettings();
    final pingAddress = _row(t.settings.pingAddress.title);
    while ((await _views(pingAddress)).isEmpty) {
      await runInAndroid('input swipe 500 1600 500 900');
    }
    await _tap(pingAddress);
    await press(t.settings.pingAddress.custom);
    // Flutter can lose what is typed as the keyboard comes, and Save stays off.
    // The Back with which Patrol would hide the keyboard closes the panel.
    await _tap(AndroidSelector(className: 'android.widget.EditText'));
    await _waitFor('dumpsys input_method', 'mInputShown=true');
    do {
      await _android.enterTextByIndex(
        'http://$pingBehindServer',
        index: 0,
        keyboardBehavior: KeyboardBehavior.alternative,
      );
    } while ((await _views(_called(t.common.save))).isEmpty);
    await press(t.common.save);
    await _android.waitUntilVisible(
      AndroidSelector(contentDescriptionContains: pingBehindServer),
    );
    await runInAndroid(
      'pm grant $_app android.permission.POST_NOTIFICATIONS; '
      'appops set $_app ACTIVATE_VPN allow',
    );
  }

  /// Follows the provider's link in another app, a browser say.
  Future<void> addSubscriptionFromLink() async {
    await runInAndroid(
      'am start -W -a android.intent.action.VIEW '
      "-d 'glitch://add/${_provider.baseUri}/sub/live' $_app",
    );
    await press(t.addConfig.submit);
    await press(t.addConfig.done);
  }

  Future<void> _openConnectionSettings() async {
    await press(t.navigation.settings);
    await _tap(_row(t.settings.tab.connection));
  }

  Future<void> open() => runInAndroid(
    'cmd statusbar collapse; am start -W -n $_app/$_app.launcher.Glitch',
  );

  /// Connects in the app and leaves it for the launcher.
  Future<void> connect() async {
    await open();
    await press(t.accessibility.connect);
    await see(t.connectionInfo.state.connected);
    await runInAndroid('input keyevent KEYCODE_HOME');
  }

  /// The row is a switch, so the next check has a new install.
  Future<void> turnOnStartAutomatically() async {
    addTearDown(() => runInAndroid('pm uninstall $_app'));
    await open();
    await _openConnectionSettings();
    await _tap(_row(t.settings.autostart.title));
    await press(t.accessibility.back);
    await press(t.navigation.home);
  }

  /// The shade stays closed: Android holds on to a tile it has shown, and starts
  /// the app for it again a second after its process ended.
  Future<void> putTileInShade() async {
    addTearDown(() => runInAndroid('cmd statusbar remove-tile $_tile'));
    await runInAndroid('cmd statusbar add-tile $_tile');
    await _waitFor(
      'dumpsys activity service $_shade/.SystemUIService '
      "| grep 'spec=custom($_app/'",
      t.home.status.notConnected,
    );
  }

  Future<void> pressTile() => runInAndroid('cmd statusbar click-tile $_tile');

  /// Leaves the app, and ends it as Android does for the memory.
  Future<void> endInBackground() => runInAndroid(
    'input keyevent KEYCODE_HOME; '
    'while pidof $_app; do am kill $_app; sleep 0.1; done',
  );

  /// Android may show the notification folded, and drops a press that meets a
  /// change of its words, one a second, or closes the shade on it: the press is
  /// made until the app hears it.
  Future<void> disconnectInNotification() async {
    addTearDown(() => runInAndroid('cmd statusbar collapse'));
    final button = AndroidSelector(
      contentDescription: t.notification.disconnectAction,
      applicationPackage: _shade,
    );
    do {
      await runInAndroid('cmd statusbar expand-notifications');
      final folded = (await _views(button)).isEmpty;
      await (folded ? _unfoldNotification() : _tap(button));
      await Future<void>.delayed(const Duration(seconds: 1));
    } while ((await _logged('action=.*ACTION_DISCONNECT ')).isEmpty);
  }

  /// The button that unfolds a notification stands beside the app's name.
  Future<void> _unfoldNotification() async {
    final names = await _views(
      AndroidSelector(text: t.appName, applicationPackage: _shade),
    );
    final buttons = await _views(
      AndroidSelector(resourceName: 'android:id/expand_button'),
    );
    if (names.isEmpty || buttons.isEmpty) return;
    final heights = names.map((name) => name.visibleCenter.y);
    num apart(AndroidNativeView button) =>
        heights.map((height) => (height - button.visibleCenter.y).abs()).min;
    await _tapAt(minBy(buttons, apart)!.visibleCenter);
  }

  /// The app's notifications in the shade, once there are [settleAt].
  Future<int> notifications({required int settleAt}) => _until(
    () async => int.parse(
      await runInAndroid("cmd notification list | grep -cF '|$_app|'"),
    ),
    (shown) => shown == settleAt,
  );

  /// Android can ask about a crash, and keeps the process until it is answered.
  Future<void> crash() =>
      _endsProcess('settings put global hide_error_dialogs 1; am crash $_app');

  /// Installs the same build again, as Android installs an update.
  Future<void> update() => _endsProcess('pm install -r $_apk');

  Future<void> _endsProcess(String command) async {
    final said = await runInAndroid('''
old=\$(pidof $_app)
$command
for i in \$(seq 100); do
  [ -n "\$old" ] && [ "\$(pidof $_app)" = "\$old" ] || { echo ended; exit; }
  sleep 0.1
done''');
    expect(said, contains('ended'), reason: 'the process ends');
  }

  /// Android's networks that are a VPN, once there is none.
  Future<String> vpnNetworks() => _until(
    () => runInAndroid("dumpsys connectivity | grep 'VPN CONNECTED'"),
    (networks) => networks.isEmpty,
  );

  /// The restarts of the VPN's service that Android has put down.
  Future<String> vpnRestarts() =>
      _logged('Scheduling restart of crashed service $_app/.*GlitchVpnService');

  /// Android holds on to a tile the shade has shown.
  Future<void> showTile() async {
    await runInAndroid('cmd statusbar expand-settings');
    await _waitFor('dumpsys activity services $_app', 'QuickTileService');
  }

  /// Android 13 and older start the app for its tile, and stop the VPN's service
  /// then, where the tile comes before the restart: here it always does.
  Future<void> holdRestartsBack() async {
    const setting = 'global activity_manager_constants';
    addTearDown(() => runInAndroid('settings delete $setting'));
    await runInAndroid('settings put $setting service_restart_duration=11000');
  }

  Future<String> idleStops() =>
      _logged('Stopping service due to app idle.*GlitchVpnService');

  /// What Android's log holds of [words] since the check began.
  Future<String> _logged(String words) =>
      runInAndroid("logcat -d -T '$_began' | grep '$words'");

  /// The site as another program reads it once it opens, null when it does not.
  Future<String?> siteOpens() => _until(_readSite, (page) => page != null);

  /// Null once the site does not open, the page when it still does.
  Future<String?> siteCloses() async {
    final page = await _until(_readSite, (page) => page == null);
    if (page == null && await openInAnotherProgram(_provider.baseUri) == null) {
      fail('Nobody could look: the provider does not open either');
    }
    return page;
  }

  Future<String?> _readSite() =>
      openInAnotherProgram(Uri.http(siteBehindServer));

  /// Asks Android until its answer holds [words].
  Future<void> _waitFor(String question, String words) async {
    final said = await _until(
      () => runInAndroid(question),
      (said) => said.contains(words),
    );
    expect(said, contains(words));
  }

  /// What [read] gives once it [holds], or when [_patience] is over.
  Future<T> _until<T>(Future<T> Function() read, bool Function(T) holds) async {
    final waited = Stopwatch()..start();
    while (true) {
      final value = await read();
      if (holds(value) || waited.elapsed > _patience) return value;
    }
  }

  /// Presses what a screen reader calls [label].
  Future<void> press(String label) => _tap(_called(label));

  /// Presses where [button] has come to rest: a panel that opens, or that the
  /// keyboard pushes up, moves its own. Patrol's press does not wait for that.
  Future<void> _tap(AndroidSelector button) async {
    await _android.waitUntilVisible(button);
    Point2D? before;
    Point2D? now;
    do {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      before = now;
      now = (await _views(button)).firstOrNull?.visibleCenter;
    } while (now == null || now != before);
    await _tapAt(now);
  }

  Future<void> _tapAt(Point2D point) =>
      runInAndroid('input tap ${point.x.round()} ${point.y.round()}');

  Future<void> see(String label) => _android.waitUntilVisible(_called(label));

  AndroidSelector _called(String label) => AndroidSelector(
    contentDescription: label,
    applicationPackage: _app,
    isEnabled: true,
  );

  /// The row named [label], whose description or value follows.
  AndroidSelector _row(String label) => AndroidSelector(
    contentDescriptionStartsWith: label,
    applicationPackage: _app,
  );

  /// Read again where Android replaced one of them meanwhile.
  Future<List<AndroidNativeView>> _views(AndroidSelector views) async {
    while (true) {
      try {
        return (await _android.getNativeViews(views)).roots;
      } on PatrolActionException {
        continue;
      }
    }
  }
}
