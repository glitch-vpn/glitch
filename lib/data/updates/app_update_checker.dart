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
    'https://github.com/glitch-vpn/glitch-client/releases/latest/download/release.json';

/// How long the check waits for the answer.
const releaseCheckTimeout = Duration(seconds: 10);

/// How long a check, once made, stands for the daily one.
const releaseCheckInterval = Duration(days: 1);

/// Google Play's installer package, which an install from Play reports.
const googlePlayInstaller = 'com.android.vending';

/// Reads the release description, or throws when it cannot be reached.
typedef ReleaseFetcher = Future<String> Function();

/// What a check came to.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

/// The daily check did not run: the switch is off, or one ran within the day.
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

  /// The automatic check: only while «App updates» is on, and once a day.
  Future<UpdateCheckResult> checkDaily() async {
    final preferences = await _settings.read();
    final last = preferences.lastAppUpdateCheckAt;
    final due =
        last == null || !_clock().isBefore(last.add(releaseCheckInterval));
    if (!preferences.appUpdateChecks || !due) return const UpdateCheckSkipped();
    return checkNow();
  }

  /// The check the user asked for: it ignores the switch and the day.
  Future<UpdateCheckResult> checkNow() async {
    final String body;
    try {
      body = await _fetch();
    } on Object {
      return await _failed();
    }
    final release = ReleaseManifest.tryParse(body);
    if (release == null) return await _failed();

    await _settings.markAppUpdateChecked(_clock());

    final offered =
        isNewerVersion(release.version, runningVersion) &&
        (release.play || !await installedFromPlay());
    if (!offered) {
      await _notices.clearNewVersion();
      return const UpdateCheckCurrent();
    }
    final recorded = await _notices.recordNewVersion(
      release.version,
      security: release.security,
      at: _clock(),
    );
    return switch (recorded) {
      Ok() => UpdateCheckFound(release),
      Err() => const UpdateCheckFailed(),
    };
  }

  /// A failed attempt counts for the day too: an unreachable address is not
  /// asked again at every start.
  Future<UpdateCheckResult> _failed() async {
    await _settings.markAppUpdateChecked(_clock());
    return const UpdateCheckFailed();
  }
}

/// The release description from [releaseManifestUrl], over https, without
/// cookies or credentials, held to a short timeout and a size limit.
Future<String> fetchReleaseManifest() async {
  final client = HttpClient()..connectionTimeout = releaseCheckTimeout;
  try {
    final request = await client
        .getUrl(Uri.parse(releaseManifestUrl))
        .timeout(releaseCheckTimeout);
    final response = await request.close().timeout(releaseCheckTimeout);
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
