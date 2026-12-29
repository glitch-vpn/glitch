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
/// build of this tree with an id of its own. The job puts it at [installedApk].
const installedApp = 'io.github.glitchvpn.glitch.outlives';
const installedApk = '/data/local/tmp/outlives.apk';
const _tile = '$installedApp/io.github.glitchvpn.glitch.QuickTileService';
const _shade = 'com.android.systemui';

/// Android restarts a service a second after its process ended, or ten where
/// another of its restarts was close.
const _patience = Duration(seconds: 15);

/// A few rounds of the slowest emulator's shade. A check that installs the app
/// first still ends with its own words, inside its two minutes.
const _shadePatience = Duration(seconds: 40);

/// The log on a press of the tile: the app acts on it, or Android dropped it.
final _heard = RegExp('ACTION_QUICK_START |ACTION_DISCONNECT received');
const _dropped = 'click on non-listening state';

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
    await LocaleSettings.useDeviceLocale();
    final glitch = InstalledGlitch._(patrol.platform.android);
    await glitch._prepare();
    await body(glitch);
  });
  // Reading the screen turns accessibility on in this app too, which Flutter
  // would count as a handle the test had left. Off before any test starts: from
  // then on Patrol keeps the binding from hearing of it.
  TestWidgetsFlutterBinding
      .instance
      .platformDispatcher
      .semanticsEnabledTestValue = false;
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
    final consent = await runInAndroid('appops get $installedApp ACTIVATE_VPN');
    if (!consent.contains('allow')) await _install();
    await stop();
    addTearDown(stop);
    _began = await _now();
  }

  Future<String> _now() async =>
      (await runInAndroid("date '+%m-%d %H:%M:%S.%N'")).trim();

  /// Android then also forgets the app's last crash and the link that opened it.
  Future<void> stop() => runInAndroid('am force-stop $installedApp');

  /// A new install with a subscription, its first run done and Android's
  /// consents given. The VPN's is the last, and says that all of it is there.
  Future<void> _install() async {
    await runInAndroid('pm uninstall $installedApp');
    expect(await runInAndroid('pm install $installedApk'), contains('Success'));
    await addSubscriptionFromLink();
    await press(t.common.next);
    await press(t.onboarding.mode.advanced);
    await press(t.common.done);
    await openSettings(t.settings.tab.connection);
    await pressRowBelow(t.settings.pingAddress.title);
    await press(t.settings.pingAddress.custom);
    // Flutter can lose what is typed as the keyboard comes, and Save stays off.
    // The Back with which Patrol would hide the keyboard closes the panel.
    await tap(AndroidSelector(className: 'android.widget.EditText'));
    await waitFor('dumpsys input_method', 'mInputShown=true');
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
      'pm grant $installedApp android.permission.POST_NOTIFICATIONS; '
      'appops set $installedApp ACTIVATE_VPN allow',
    );
  }

  /// Follows the provider's link in another app, a browser say.
  Future<void> followLink() => runInAndroid(
    'am start -W -a android.intent.action.VIEW '
    "-d 'glitch://add/${_provider.baseUri}/sub/live' $installedApp",
  );

  Future<void> addSubscriptionFromLink() async {
    await followLink();
    await press(t.addConfig.submit);
    await press(t.addConfig.done);
  }

  Future<void> openSettings(String section) async {
    await press(t.navigation.settings);
    await tap(_row(section));
  }

  Future<void> pressRowBelow(String label) async {
    while ((await _views(_row(label))).isEmpty) {
      await runInAndroid('input swipe 500 1600 500 900');
    }
    await tap(_row(label));
  }

  Future<void> open() => runInAndroid(
    'cmd statusbar collapse; am start -W -n $installedApp/$installedApp.launcher.Glitch',
  );

  /// Connects in the app and leaves it for the launcher.
  Future<void> connect() async {
    await open();
    await press(t.accessibility.connect);
    await see(t.connectionInfo.state.connected);
    await runInAndroid('input keyevent KEYCODE_HOME');
  }

  /// The shade stays closed: Android holds on to a tile it has shown, and starts
  /// the app for it again a second after its process ended.
  Future<void> putTileInShade() async {
    addTearDown(() => runInAndroid('cmd statusbar remove-tile $_tile'));
    await runInAndroid('cmd statusbar add-tile $_tile');
    await tileSays(t.home.status.notConnected);
  }

  Future<void> tileSays(String words) => waitFor(
    'dumpsys activity service $_shade/.SystemUIService '
    "| grep 'spec=custom($installedApp/'",
    words,
  );

  /// Android drops a press while it starts the tile's service again, and says
  /// so. Only then is it made again: a second press that is heard disconnects.
  Future<void> pressTile() async {
    for (var press = 1; press <= 3; press++) {
      final log = "logcat -d -T '${await _now()}' -s GlitchVpnService";
      await runInAndroid('cmd statusbar click-tile $_tile');
      final said = await _until(
        () => runInAndroid('$log TileLifecycleManager'),
        (said) => said.contains(_heard) || said.contains(_dropped),
      );
      if (said.contains(_heard)) return;
      if (!said.contains(_dropped)) break;
    }
    fail('The press on the tile was never heard');
  }

  /// Leaves the app, and ends it as Android does for the memory.
  Future<void> endInBackground() => runInAndroid(
    'input keyevent KEYCODE_HOME; '
    'while pidof $installedApp; do am kill $installedApp; sleep 0.1; done',
  );

  /// Android may show the notification folded, and drops a press that meets a
  /// change of its words, one a second, or closes the shade on it: the press is
  /// made until the app hears it. The notification is found by its [title]: the
  /// app's name, or the state alone under a disguise.
  Future<void> disconnectInNotification({String? title}) async {
    addTearDown(() => runInAndroid('cmd statusbar collapse'));
    final button = AndroidSelector(
      contentDescription: t.notification.disconnectAction,
      applicationPackage: _shade,
    );
    final waited = Stopwatch()..start();
    do {
      if (waited.elapsed > _shadePatience) fail('Disconnect was never heard');
      await runInAndroid('cmd statusbar expand-notifications');
      final folded = (await _views(button)).isEmpty;
      await (folded ? _unfoldNotification(title ?? t.appName) : tap(button));
      await Future<void>.delayed(const Duration(seconds: 1));
    } while ((await logged('action=.*ACTION_DISCONNECT ')).isEmpty);
  }

  /// The button that unfolds a notification stands beside its title, and folds
  /// it again once unfolded. The shade can be unreadable for a moment, so that
  /// Disconnect was not found in a notification that already shows it.
  Future<void> _unfoldNotification(String title) async {
    final titles = await _views(
      AndroidSelector(textStartsWith: title, applicationPackage: _shade),
    );
    final buttons = await _views(
      AndroidSelector(resourceName: 'android:id/expand_button'),
    );
    if (titles.isEmpty || buttons.isEmpty) return;
    final heights = titles.map((title) => title.visibleCenter.y);
    num apart(AndroidNativeView button) =>
        heights.map((height) => (height - button.visibleCenter.y).abs()).min;
    final nearest = minBy(buttons, apart)!;
    if (nearest.contentDescription == 'Collapse') return;
    await _tapAt(nearest.visibleCenter);
  }

  /// The app's notifications in the shade, once there are [settleAt].
  Future<int> notifications({required int settleAt}) => _until(
    () async => int.parse(
      await runInAndroid("cmd notification list | grep -cF '|$installedApp|'"),
    ),
    (shown) => shown == settleAt,
  );

  /// Android's networks that are a VPN, once there is none.
  Future<String> vpnNetworks() => _until(
    () => runInAndroid("dumpsys connectivity | grep 'VPN CONNECTED'"),
    (networks) => networks.isEmpty,
  );

  /// What Android's log holds of [words] since the check began.
  Future<String> logged(String words) =>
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
  Future<void> waitFor(String question, String words) async {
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
  Future<void> press(String label) => tap(_called(label));

  /// Presses where [button] has come to rest: a panel that opens, or that the
  /// keyboard pushes up, moves its own. Patrol's press does not wait for that.
  Future<void> tap(AndroidSelector button) async {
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
    applicationPackage: installedApp,
    isEnabled: true,
  );

  /// The row named [label], whose description or value follows.
  AndroidSelector _row(String label) => AndroidSelector(
    contentDescriptionStartsWith: label,
    applicationPackage: installedApp,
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
