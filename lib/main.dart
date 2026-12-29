// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show Platform, exit;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_container.dart';
import 'app/notification_disconnect.dart';
// Android's background job starts `onBackgroundRefresh` by name, so the build
// keeps it only while a library the app imports holds it.
// ignore: unused_import
import 'app/background_refresh.dart' show onBackgroundRefresh;
import 'app/desktop_window.dart';
import 'app/glitch_app.dart';
import 'app/reduce_motion.dart';
import 'app/system_bars.dart';
import 'app/system_start.dart';
import 'app/ui_launch.dart';
import 'app/window_seen.dart';
import 'app/window_sizer.dart';
import 'app/windows_tray.dart';
import 'core/l10n/plural_resolvers.dart';
import 'core/layout/shell_mode.dart';
import 'core/result.dart';
import 'core/utils/share_cache.dart';
import 'data/app_folders.dart';
import 'data/data_providers.dart';
import 'data/net/common_roots.dart';
import 'data/vpn/hotspot_service.dart' show stopOwnHotspot;
import 'features/licences/data/component_licences.dart';
import 'i18n/translations.g.dart';

Future<void> main([List<String> arguments = const []]) async {
  // The start at sign-in, after an update and elevated: Windows' alone.
  if (!Platform.isWindows) arguments = const [];
  WidgetsFlutterBinding.ensureInitialized();
  // Before any fetch: this platform's TLS does not ask Windows for a root.
  if (Platform.isWindows) await addCommonRoots();
  unawaited(drawUnderSystemBars());
  registerComponentLicences(windows: Platform.isWindows);
  await applyPluralResolvers();
  await LocaleSettings.useDeviceLocale();
  await showDesktopWindow(
    ShellMode.desktopBeforeSettings,
    reveal: !Platform.isWindows,
  );

  final container = await appContainer();
  adoptUiContainer(container);
  await registerNotificationDisconnect();
  // Before the tray. The tray builds ActiveConnection, which reads this
  // record and clears it when no tunnel is behind it.
  final afterUpdate = afterUpdateLaunch(arguments);
  final sessionOnRecord =
      afterUpdate ? await connectedSessionOnRecord(container) : null;
  var reveal = false;
  if (Platform.isWindows) {
    final windowSeen = container.read(windowSeenProvider.notifier)
      ..startHidden();
    reveal = !startsInWindowsTray(arguments);
    try {
      final trayAvailable = await container.read(windowsTrayProvider.future);
      reveal = reveal || !trayAvailable;
    } on Object catch (error) {
      debugPrint('Windows tray startup failed: ${error.runtimeType}');
      reveal = true;
    }
    // The first frame is what the window opens with, so the stored settings are
    // known before it: they say which page it holds and how large the window is.
    // Until startShown every animation on that page is muted.
    await sizeWindowForFirstPage(container);
    if (reveal) windowSeen.startShown();
  }
  // Read before the first frame, so a weak device never starts what Reduce
  // motion then stops.
  await container.read(isWeakDeviceProvider.future);
  await container.read(systemAnimationsDisabledProvider.notifier).firstAnswer;
  unawaited(
    clearSharedCache(
      cacheDirectory: container.read(appFoldersProvider).cacheDirectory,
    ),
  );
  unawaited(
    onUiLaunch(
      container,
      elevatedConnect: elevatedConnectLaunch(arguments),
      afterUpdate: afterUpdate,
      sessionOnRecord: sessionOnRecord,
      atSignIn: startsInWindowsTray(arguments),
    ),
  );
  unawaited(_registerSystemStart(container));

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(child: const GlitchApp()),
    ),
  );
  if (reveal) await revealDrawnWindow();
}

/// What the uninstaller's switch runs in place of [main], with no window
/// (windows/runner/hotspot_switch.cpp, which names it).
@pragma('vm:entry-point')
Future<void> stopHotspotForUninstall() async {
  if (!Platform.isWindows) return;
  WidgetsFlutterBinding.ensureInitialized();
  var stopped = false;
  try {
    stopped = await stopOwnHotspot();
  } finally {
    exit(stopped ? 0 : 1);
  }
}

/// The registration is made after the core is initialised, at every launch,
/// since the plugin keeps the one it last got and a build may move the handler.
Future<void> _registerSystemStart(ProviderContainer container) async {
  final initialized = await container.read(vpnInitializationProvider.future);
  if (initialized case Err()) return;
  await container
      .read(vpnServiceProvider)
      .registerSystemStartHandler(onVpnSystemStart);
}
