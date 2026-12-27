// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/platform_channels.dart';
import '../data/data_providers.dart';
import '../data/updates/app_update.dart';
import '../i18n/translations.g.dart';

part 'background_refresh_host.g.dart';

/// The interface's side of the notices' push, on every platform: every notice
/// a refresh here records is pushed as it arrives, or as the update the person
/// asked for ends, which on a desktop is only the toast the window raises for it
/// (`PlatformNoticePusher.postsToSystem`).
///
/// On Android it is also the interface's side of the background job, in the
/// engine the activity owns: the job is enqueued while a subscription exists
/// and cancelled when none does; a run the job asks for (`runDue`) is done here
/// on the one database connection, and `refreshed` says a headless run wrote
/// behind it. Watched from the composition root; nothing else reads it, and the
/// channel has this one handler.
@Riverpod(keepAlive: true)
void refreshAndPushHost(Ref ref) {
  final notices = ref.watch(noticeRepositoryProvider);
  final unpushed = notices
      .watchVisible()
      .where(
        (all) => all.any(
          (n) => n.pushedAt == null && n.unread && n.withdrawnAt == null,
        ),
      )
      .listen((_) => unawaited(_push(ref)), onError: (_) {});
  final released = ref
      .watch(noticeHoldsProvider)
      .released
      .listen((_) => unawaited(_push(ref)));
  // A notice that came while the app was away and had no shade to go to.
  final lifecycle = AppLifecycleListener(onResume: () => unawaited(_push(ref)));
  ref.onDispose(() {
    unpushed.cancel();
    released.cancel();
    lifecycle.dispose();
  });

  if (!Platform.isAndroid) return;
  final subscriptions = ref.watch(subscriptionRepositoryProvider);
  final database = ref.watch(appDatabaseProvider);

  backgroundChannel.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'runDue':
        await runDueRefresh(ref);
      case 'refreshed':
        // A write by another connection tells this one's streams nothing.
        database.markTablesUpdated(database.allTables);
    }
  });

  final enabled = subscriptions
      .watchAll()
      .map((all) => all.isNotEmpty)
      .distinct()
      .listen((exists) => unawaited(_enable(exists)), onError: (_) {});

  // The channels' names follow the language: made at launch, renamed on a change.
  unawaited(_syncChannels(ref));
  final language = LocaleSettings.getLocaleStream().listen(
    (_) => unawaited(_syncChannels(ref)),
  );

  ref.onDispose(() {
    language.cancel();
    backgroundChannel.setMethodCallHandler(null);
    enabled.cancel();
  });
}

/// What a run the job asks for does in the interface's engine: the due
/// refreshes, the daily check for a newer version of the app, and the push of
/// what they recorded. The check is the job's, so a version it finds is a
/// notice for the shade and waits for the window; it does not arrive read.
Future<void> runDueRefresh(Ref ref) async {
  await ref.read(refreshSchedulerProvider).refreshDueNow();
  try {
    await ref.read(appUpdateCheckerProvider).checkDaily();
  } on Object catch (error) {
    debugPrint('The daily update check failed: ${error.runtimeType}');
  }
  await ref.read(noticePusherProvider).push();
}

Future<void> _enable(bool exists) async {
  try {
    await backgroundChannel.invokeMethod<void>(exists ? 'schedule' : 'cancel');
  } on MissingPluginException {
    // A host without the job, as in a test.
  }
}

Future<void> _syncChannels(Ref ref) async {
  try {
    await ref.read(noticePusherProvider).syncChannels();
  } on Object catch (error) {
    debugPrint('Making the notice channels failed: ${error.runtimeType}');
  }
}

Future<void> _push(Ref ref) async {
  try {
    await ref.read(noticePusherProvider).push();
  } on Object catch (error) {
    debugPrint('Posting notices failed: ${error.runtimeType}');
  }
}
