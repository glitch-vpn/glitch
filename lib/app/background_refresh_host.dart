// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/utils/platform_channels.dart';
import '../data/data_providers.dart';
import '../i18n/translations.g.dart';

part 'background_refresh_host.g.dart';

/// The interface's side of Android's background job, in the engine the activity
/// owns: the job is enqueued while a subscription exists and cancelled when none
/// does; a run the job asks for (`runDue`) is done here on the one database
/// connection, and `refreshed` says a headless run wrote behind it. Every
/// notice a refresh here records is pushed as it arrives. Watched from the
/// composition root; nothing else reads it, and the channel has this one
/// handler.
@Riverpod(keepAlive: true)
void backgroundRefreshHost(Ref ref) {
  if (!Platform.isAndroid) return;
  final subscriptions = ref.watch(subscriptionRepositoryProvider);
  final database = ref.watch(appDatabaseProvider);
  final notices = ref.watch(noticeRepositoryProvider);
  final scheduler = ref.watch(refreshSchedulerProvider);

  backgroundChannel.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'runDue':
        await scheduler.refreshDueNow();
        await ref.read(noticePusherProvider).push();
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
  final unpushed = notices
      .watchVisible()
      .where(
        (all) => all.any(
          (n) => n.pushedAt == null && n.unread && n.withdrawnAt == null,
        ),
      )
      .listen((_) => unawaited(_push(ref)), onError: (_) {});

  // The channels' names follow the language: made at launch, renamed on a change.
  unawaited(_syncChannels(ref));
  final language = LocaleSettings.getLocaleStream().listen(
    (_) => unawaited(_syncChannels(ref)),
  );

  ref.onDispose(() {
    language.cancel();
    backgroundChannel.setMethodCallHandler(null);
    enabled.cancel();
    unpushed.cancel();
  });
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
