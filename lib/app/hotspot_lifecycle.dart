// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/result.dart';
import '../data/data_providers.dart';
import '../data/vpn/hotspot_service.dart';
import 'desktop_window.dart';

part 'hotspot_lifecycle.g.dart';

/// How long quitting waits for the hotspot to stop before it quits anyway.
const hotspotQuitGrace = Duration(seconds: 10);

/// Takes the window off the screen when a quit has to wait for the hotspot, so
/// the seconds the stop takes read as the app already gone. A seam for tests.
@Riverpod(keepAlive: true)
Future<void> Function() quitWindowHider(Ref ref) => hideWindow;

/// Brings the Windows hotspot back when the app starts with its switch on, and
/// stops it when the app quits, so a hotspot never outlives the app that owns
/// its block. Waits for the core to load first: starting asks it to repair
/// Windows' sharing.
@Riverpod(keepAlive: true)
void hotspotLifecycle(Ref ref) {
  final service = ref.watch(hotspotServiceProvider);
  if (!service.isSupportedPlatform) return;
  unawaited(_startOnceCoreLoaded(service, ref));
  final listener = AppLifecycleListener(
    onExitRequested: () async {
      try {
        // Every way of quitting the window ends here, so the hide is here too.
        if (ref.read(reportedHotspotProvider).status.phase !=
            HotspotPhase.off) {
          await ref.read(quitWindowHiderProvider)();
        }
      } on Object catch (error) {
        debugPrint('window hide on quit failed: ${error.runtimeType}');
      }
      try {
        await service.stopForQuit().timeout(hotspotQuitGrace);
      } on Object catch (error) {
        // Quitting goes on whatever the stop did.
        debugPrint('hotspot stop on quit failed: ${error.runtimeType}');
      }
      return AppExitResponse.exit;
    },
  );
  ref.onDispose(listener.dispose);
}

Future<void> _startOnceCoreLoaded(HotspotService service, Ref ref) async {
  try {
    final initialized = await ref.watch(vpnInitializationProvider.future);
    if (initialized is Ok) {
      await service.start();
    } else {
      await service.coreUnavailable();
    }
  } on Object catch (error) {
    debugPrint('hotspot start failed: ${error.runtimeType}');
    await service.coreUnavailable();
  }
}
