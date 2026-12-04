// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:package_info_plus/package_info_plus.dart';

import '../core/l10n/stored_locale.dart';
import '../core/utils/platform_channels.dart';
import '../core/l10n/plural_resolvers.dart';
import '../data/data_providers.dart';
import '../data/net/background_update_routes.dart';
import '../data/net/refresh_scheduler.dart';
import '../data/net/subscription_refresher.dart';
import '../data/repositories/carried_servers.dart';
import '../data/updates/app_update.dart';
import '../i18n/translations.g.dart';
import 'slang_notice_push_texts.dart';

/// Android's background job starts a headless engine here when the interface is
/// not up: it refreshes the subscriptions that are due, posts the notices that
/// came of it, and tells the host it is `done`.
@pragma('vm:entry-point')
Future<void> onBackgroundRefresh() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await applyPluralResolvers();
    final container = await backgroundContainer();
    try {
      await runBackgroundRefresh(container);
    } finally {
      container.dispose();
    }
  } on Object catch (error) {
    // The kind alone: a failure's text can carry an address.
    debugPrint('Background refresh failed: ${error.runtimeType}');
  } finally {
    try {
      await backgroundChannel.invokeMethod<void>('done');
    } on MissingPluginException {
      // No host is listening, as in a test.
    }
  }
}

/// The container of a run with no interface and no core. The core is never
/// initialised here, since `initialize()` resets the inspector, registers the
/// status port again and clears the record of the connected servers a running
/// tunnel's process owns: the service is not provided, the tunnel's servers are
/// read from the store, and a fetch goes the way the stored choice says unless
/// that is a server. [overrides] come last, for a test.
Future<ProviderContainer> backgroundContainer({
  List<Override> overrides = const [],
}) async {
  final info = await PackageInfo.fromPlatform();
  return ProviderContainer(
    overrides: [
      appVersionProvider.overrideWithValue(info.version),
      noticePushTextsProvider.overrideWithValue(const SlangNoticePushTexts()),
      vpnServiceProvider.overrideWith(
        (ref) =>
            throw StateError('the background refresh never touches the core'),
      ),
      carriedServersProvider.overrideWith(
        (ref) => StoredCarriedServers(ref.watch(settingsRepositoryProvider)),
      ),
      updateRoutesProvider.overrideWith(
        (ref) => BackgroundUpdateRoutes(ref.watch(settingsRepositoryProvider)),
      ),
      appOnScreenProvider.overrideWithValue(() => false),
      // Only Android runs this container, and it has a shade to post to.
      postsNoticesToSystemProvider.overrideWithValue(true),
      ...overrides,
    ],
  );
}

/// Refreshes what is due, notes the subscriptions near their end, asks whether
/// a newer version of the app is out, and pushes what that recorded. «Through a
/// server» and the geo files wait for the foreground: the first needs the core,
/// and the second a network the user allowed for it.
Future<void> runBackgroundRefresh(ProviderContainer container) async {
  final settings = container.read(settingsRepositoryProvider);
  final locale = await applyStoredLocale((await settings.read()).localeCode);
  // An ending notice names its month, and with no window open nothing else
  // loads the date symbols the foreground's localizations load.
  await GlobalMaterialLocalizations.delegate.load(locale.flutterLocale);
  final subscriptions = container.read(subscriptionRepositoryProvider);
  final refresher = SubscriptionRefresher(
    transport: container.read(subscriptionTransportProvider),
    subscriptions: subscriptions,
    configs: container.read(configRepositoryProvider),
    settings: settings,
    active: container.read(carriedServersProvider),
    rules: container.read(ruleRepositoryProvider),
    nowUtc: () => DateTime.now().toUtc(),
    recordsNoAnswer: false,
  );
  await RefreshScheduler(
    subscriptions: subscriptions,
    refresher: refresher,
    notices: container.read(noticeRepositoryProvider),
    nowUtc: () => DateTime.now().toUtc(),
  ).refreshDueNow();
  await runDailyUpdateCheck(container);
  await container.read(noticePusherProvider).push();
}
