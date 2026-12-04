// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/time/clock.dart';
import '../data_providers.dart';
import '../repositories/notice_repository.dart';
import 'app_update_checker.dart';
import 'release_manifest.dart';

part 'app_update.g.dart';

/// Where «Update» leads for the install in hand. The GitHub build's own
/// download and install join here as a third place.
enum AppUpdateTarget {
  /// Google Play's page of the app.
  play,

  /// The release's page on GitHub.
  release,
}

/// Whether this install came from Google Play.
@visibleForTesting
Future<bool> readInstalledFromPlay() async {
  if (!Platform.isAndroid) return false;
  final info = await PackageInfo.fromPlatform();
  return info.installerStore == googlePlayInstaller;
}

@Riverpod(keepAlive: true)
Future<bool> installedFromPlay(Ref ref) => readInstalledFromPlay();

@Riverpod(keepAlive: true)
AppUpdateChecker appUpdateChecker(Ref ref) => AppUpdateChecker(
  runningVersion: ref.watch(appVersionProvider),
  installedFromPlay: () => ref.read(installedFromPlayProvider.future),
  settings: ref.watch(settingsRepositoryProvider),
  notices: ref.watch(noticeRepositoryProvider),
  clock: ref.watch(clockProvider),
);

/// Where «Update» leads: Google Play's page for an install from Play, the
/// release's page for everything else.
@riverpod
Future<AppUpdateTarget> appUpdateTarget(Ref ref) async =>
    await ref.watch(installedFromPlayProvider.future)
        ? AppUpdateTarget.play
        : AppUpdateTarget.release;

/// The address of Google Play's page of the app.
const playPageUrl =
    'https://play.google.com/store/apps/details?id=io.github.glitchvpn';

/// The page of the release [version] on GitHub.
String releasePageUrl(String version) =>
    'https://github.com/glitch-vpn/glitch-client/releases/tag/v$version';

/// The one entry the Android background job calls: the daily check, with no
/// window, which records a newer version's notice when one is out.
Future<void> runDailyUpdateCheck(ProviderContainer container) async {
  await container.read(appUpdateCheckerProvider).checkDaily();
}

/// What About's row and the window over Home read.
class AppUpdateState {
  const AppUpdateState({
    this.checking = false,
    this.failed = false,
    this.manualCheckMade = false,
    this.release,
    this.offer,
  });

  /// A manual check is in flight.
  final bool checking;

  /// The last check could not reach the release.
  final bool failed;

  /// A check was asked for since the app started.
  final bool manualCheckMade;

  /// The newer release the last check found, with its notes.
  final ReleaseManifest? release;

  /// The release whose window is waiting to be shown over Home.
  final ReleaseManifest? offer;

  AppUpdateState copyWith({
    bool? checking,
    bool? failed,
    bool? manualCheckMade,
    ReleaseManifest? release,
    Object? offer = _keep,
  }) => AppUpdateState(
    checking: checking ?? this.checking,
    failed: failed ?? this.failed,
    manualCheckMade: manualCheckMade ?? this.manualCheckMade,
    release: release ?? this.release,
    offer: identical(offer, _keep) ? this.offer : offer as ReleaseManifest?,
  );

  static const _keep = Object();
}

@Riverpod(keepAlive: true)
class AppUpdate extends _$AppUpdate {
  @override
  AppUpdateState build() => const AppUpdateState();

  /// The daily check: the window is put up only for a version whose window was
  /// not shown before.
  Future<void> checkDaily() async {
    final result = await ref.read(appUpdateCheckerProvider).checkDaily();
    switch (result) {
      case UpdateCheckFound(:final release):
        state = state.copyWith(release: release, failed: false);
        final shown =
            (await ref.read(settingsRepositoryProvider).read())
                .appUpdateShownVersion;
        if (shown != release.version) {
          state = state.copyWith(offer: release);
        }
      case UpdateCheckFailed():
        state = state.copyWith(failed: true);
      case UpdateCheckCurrent():
        state = state.copyWith(failed: false);
      case UpdateCheckSkipped():
        break;
    }
  }

  /// «Check now»: the window opens at once on what it finds.
  Future<void> checkNow() async {
    if (state.checking) return;
    state = state.copyWith(
      checking: true,
      failed: false,
      manualCheckMade: true,
    );
    final result = await ref.read(appUpdateCheckerProvider).checkNow();
    switch (result) {
      case UpdateCheckFound(:final release):
        state = state.copyWith(
          checking: false,
          release: release,
          offer: release,
        );
      case UpdateCheckFailed():
        state = state.copyWith(checking: false, failed: true);
      case UpdateCheckCurrent() || UpdateCheckSkipped():
        state = state.copyWith(checking: false);
    }
  }

  /// «What's new»: the window again for the version waiting, read again when
  /// the app was restarted since it was found.
  Future<void> showWindow() async {
    final release = state.release;
    if (release != null) {
      state = state.copyWith(offer: release);
      return;
    }
    await checkNow();
  }

  /// The window has been put up: it is not offered again for this version.
  Future<void> windowShown(String version) async {
    state = state.copyWith(offer: null);
    await ref.read(settingsRepositoryProvider).markAppUpdateShown(version);
    await ref.read(noticeRepositoryProvider).readNewVersion(version);
  }
}

/// The version a newer-release notice names, and whether it fixes a security
/// issue; null when the app is up to date.
class WaitingVersion {
  const WaitingVersion(this.version, {required this.security});

  final String version;
  final bool security;
}

/// The newer release the last check found, whether or not the centre still
/// lists its notice; null once the running version is that one or later.
@riverpod
WaitingVersion? waitingVersion(Ref ref) {
  final newest = ref.watch(newestVersionNoticeProvider).value;
  final version = newest?.version;
  if (version == null ||
      !isNewerVersion(version, ref.watch(appVersionProvider))) {
    return null;
  }
  return WaitingVersion(version, security: newest!.security);
}

@riverpod
Stream<NoticeItem?> newestVersionNotice(Ref ref) =>
    ref.watch(noticeRepositoryProvider).watchNewestVersion();

/// What About's row draws from: the check's state, the release waiting, and
/// whether the daily check is on.
class AppUpdateView {
  const AppUpdateView({
    this.state = const AppUpdateState(),
    this.waiting,
    this.automaticChecks = true,
  });

  final AppUpdateState state;
  final WaitingVersion? waiting;
  final bool automaticChecks;
}

@riverpod
AppUpdateView appUpdateView(Ref ref) => AppUpdateView(
  state: ref.watch(appUpdateProvider),
  waiting: ref.watch(waitingVersionProvider),
  automaticChecks:
      ref.watch(preferencesProvider).value?.appUpdateChecks ?? true,
);
