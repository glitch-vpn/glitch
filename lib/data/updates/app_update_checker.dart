// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import '../../core/result.dart';
import '../repositories/notice_repository.dart';
import '../repositories/settings_repository.dart';
import 'release_manifest.dart';

/// The one address the app asks about its own releases: the asset of the
/// latest GitHub release, no API and no identifier.
const releaseManifestUrl =
    'https://$releaseRepositoryHost$releaseRepositoryPath/releases/latest/download/release.json';

/// How long the check waits for the answer.
const releaseCheckTimeout = Duration(seconds: 10);

/// How long a check, once made, stands for the daily one.
const releaseCheckInterval = Duration(days: 1);

/// Google Play's installer package, which an install from Play reports.
const googlePlayInstaller = 'com.android.vending';

/// Reads the release description: null while no full release is out, and throws
/// when it cannot be reached.
typedef ReleaseFetcher = Future<String?> Function();

/// What a check came to.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

/// The daily check did not run: the switch is off, one ran within the day, or
/// its time could not be stored.
class UpdateCheckSkipped extends UpdateCheckResult {
  const UpdateCheckSkipped();
}

/// No later version is on offer to this install.
class UpdateCheckCurrent extends UpdateCheckResult {
  const UpdateCheckCurrent();
}

/// A later version is on offer; its notice stands.
class UpdateCheckFound extends UpdateCheckResult {
  const UpdateCheckFound(this.release);

  final ReleaseManifest release;
}

/// The release description could not be read.
class UpdateCheckFailed extends UpdateCheckResult {
  const UpdateCheckFailed();
}

/// Asks the release description whether a later version is out and records it
/// as the notice of a new version. A Play install is told only of a version
/// the description says Play offers, since the store may not have it yet.
class AppUpdateChecker {
  AppUpdateChecker({
    required this.runningVersion,
    required this.installedFromPlay,
    required SettingsRepository settings,
    required NoticeRepository notices,
    required DateTime Function() clock,
    ReleaseFetcher fetch = fetchReleaseManifest,
  }) : _settings = settings,
       _notices = notices,
       _clock = clock,
       _fetch = fetch;

  final String runningVersion;
  final Future<bool> Function() installedFromPlay;
  final SettingsRepository _settings;
  final NoticeRepository _notices;
  final DateTime Function() _clock;
  final ReleaseFetcher _fetch;

  Future<UpdateCheckResult>? _inFlight;

  /// The automatic check: only while «App updates» is on, and once a day. A
  /// stored time later than now is not a check made. The time is stored before
  /// the fetch, so a second process that reads the store while this one waits
  /// finds the day taken; a time that cannot be stored means no check.
  /// [windowFollows] says the foreground shows the window for what is found, so
  /// its notice arrives read.
  Future<UpdateCheckResult> checkDaily({bool windowFollows = false}) =>
      _once(() async {
        final preferences = await _settings.read();
        final last = preferences.lastAppUpdateCheckAt;
        final now = _clock();
        final due =
            last == null ||
            last.isAfter(now) ||
            !now.isBefore(last.add(releaseCheckInterval));
        if (!preferences.appUpdateChecks || !due) {
          return const UpdateCheckSkipped();
        }
        final stored = await _settings.markAppUpdateChecked(now);
        if (stored is Err) return const UpdateCheckSkipped();
        return _check(windowFollows);
      });

  /// The check the user asked for: it ignores the switch and the day.
  Future<UpdateCheckResult> checkNow({bool windowFollows = false}) =>
      _once(() async {
        await _settings.markAppUpdateChecked(_clock());
        return _check(windowFollows);
      });

  /// One check at a time: a call made while another runs takes its answer, so
  /// overlapping callers fetch once.
  Future<UpdateCheckResult> _once(Future<UpdateCheckResult> Function() body) {
    final running = _inFlight;
    if (running != null) return running;
    final run = body().whenComplete(() => _inFlight = null);
    _inFlight = run;
    return run;
  }

  Future<UpdateCheckResult> _check(bool windowFollows) async {
    final String? body;
    try {
      body = await _fetch();
    } on Object {
      return const UpdateCheckFailed();
    }
    if (body == null) {
      // A full release running means that one was out, so its absence is a fault.
      if (!isPreReleaseVersion(runningVersion)) {
        return const UpdateCheckFailed();
      }
      await _notices.clearNewVersion();
      return const UpdateCheckCurrent();
    }
    final release = ReleaseManifest.tryParse(body);
    if (release == null) return const UpdateCheckFailed();

    var offered = isNewerVersion(release.version, runningVersion);
    if (offered && !release.play) {
      try {
        offered = !await installedFromPlay();
      } on Object {
        return const UpdateCheckFailed();
      }
    }
    if (!offered) {
      await _notices.clearNewVersion();
      return const UpdateCheckCurrent();
    }
    final recorded = await _notices.recordNewVersion(
      release.version,
      security: release.security,
      storedNotes: release.storedNotes,
      seen: windowFollows,
      at: _clock(),
    );
    return switch (recorded) {
      Ok() => UpdateCheckFound(release),
      Err() => const UpdateCheckFailed(),
    };
  }
}

/// The release description from [address], by default [releaseManifestUrl],
/// without cookies or credentials, held to a short timeout and a size limit.
///
/// GitHub's «latest» leaves out drafts and pre-releases. With a full release out
/// it redirects to that release's asset, so a `404` with no redirect says that
/// there is none, and one after a redirect that the release lacks the file.
Future<String?> fetchReleaseManifest([Uri? address]) async {
  final client = HttpClient()..connectionTimeout = releaseCheckTimeout;
  try {
    final request = await client
        .getUrl(address ?? Uri.parse(releaseManifestUrl))
        .timeout(releaseCheckTimeout);
    final response = await request.close().timeout(releaseCheckTimeout);
    if (response.statusCode == HttpStatus.notFound &&
        response.redirects.isEmpty) {
      return null;
    }
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('status ${response.statusCode}');
    }
    final bytes = <int>[];
    await for (final chunk in response.timeout(releaseCheckTimeout)) {
      bytes.addAll(chunk);
      if (bytes.length > releaseManifestBytes) {
        throw const HttpException('answer too large');
      }
    }
    return utf8.decode(bytes);
  } finally {
    client.close(force: true);
  }
}
