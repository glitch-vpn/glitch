// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import '../../core/result.dart';
import '../repositories/notice_repository.dart';
import '../repositories/settings_repository.dart';
import 'release_manifest.dart';

/// What the app asks about its own full releases: the asset of the latest
/// GitHub release, no API and no identifier.
const releaseManifestUrl =
    'https://$releaseRepositoryHost$releaseRepositoryPath/releases/latest/download/release.json';

/// The feed of the releases, pre-releases included, that the check reads while
/// test versions are on.
const releaseFeedUrl =
    'https://$releaseRepositoryHost$releaseRepositoryPath/releases.atom';

/// The most the feed is read from: it carries the notes of its ten entries.
const releaseFeedBytes = 512 * 1024;

/// How long the check waits for the answer.
const releaseCheckTimeout = Duration(seconds: 10);

/// How long a check, once made, stands for the daily one.
const releaseCheckInterval = Duration(days: 1);

/// Google Play's installer package, which an install from Play reports.
const googlePlayInstaller = 'com.android.vending';

/// Reads one of the release addresses: null when nothing is published there, and
/// throws when it cannot be reached.
typedef ReleaseFetcher = Future<String?> Function(Uri address);

/// Whether test versions are offered: the user's choice, else on in a
/// pre-release and off in a full one.
bool offersTestVersions({required bool? chosen, required String running}) =>
    chosen ?? isPreReleaseVersion(running);

// The notes inside an entry are escaped, so only the feed's own ids match.
final _feedEntryId = RegExp(
  r'<id>tag:github\.com,2008:Repository/\d+/v([^<\s]+)</id>',
);

final _candidate = RegExp(r'-rc\.\d+$');

/// The most versions taken from the feed.
const releaseFeedVersions = 10;

/// The full releases and the release candidates the [feed] names, the newest
/// first. A test tag's build (`-ci.<n>`) has another signature, so Android would
/// refuse it over this one.
List<String> releaseVersionsIn(String feed) {
  final versions =
      {for (final entry in _feedEntryId.allMatches(feed)) entry.group(1)!}
          .where(
            (version) =>
                isReleaseVersion(version) &&
                (!isPreReleaseVersion(version) || _candidate.hasMatch(version)),
          )
          .toList()
        ..sort(
          (a, b) =>
              isNewerVersion(a, b)
                  ? -1
                  : isNewerVersion(b, a)
                  ? 1
                  : 0,
        );
  return versions.take(releaseFeedVersions).toList();
}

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
    ReleaseFetcher fetch = fetchReleaseAnswer,
    bool Function()? throughTunnel,
  }) : _settings = settings,
       _notices = notices,
       _clock = clock,
       _fetch = fetch,
       _throughTunnel = throughTunnel;

  final String runningVersion;
  final Future<bool> Function() installedFromPlay;
  final SettingsRepository _settings;
  final NoticeRepository _notices;
  final DateTime Function() _clock;
  final ReleaseFetcher _fetch;
  final bool Function()? _throughTunnel;

  Future<UpdateCheckResult>? _inFlight;
  bool _retryOnConnect = false;

  /// Checks once a day while automatic checks are on. On Windows a failure
  /// outside the tunnel gets one more try through it. A future time is ignored.
  /// Storing the time before the fetch lets another process see the day taken.
  /// If the time cannot be stored, the check waits.
  /// [windowFollows] says the foreground shows the window for what is found, so
  /// its notice arrives read.
  Future<UpdateCheckResult> checkDaily({bool windowFollows = false}) => _once(
    () async {
      final preferences = await _settings.read();
      final last = preferences.lastAppUpdateCheckAt;
      final now = _clock();
      final due =
          last == null ||
          last.isAfter(now) ||
          !now.isBefore(last.add(releaseCheckInterval));
      if (!preferences.appUpdateChecks) return const UpdateCheckSkipped();
      if (!due) return _retry(windowFollows);
      _retryOnConnect = false;
      final stored = await _settings.markAppUpdateChecked(now);
      if (stored case Err()) return const UpdateCheckSkipped();
      final direct = _throughTunnel?.call() == false;
      final result = await _check(windowFollows);
      switch (result) {
        case UpdateCheckFailed():
          _retryOnConnect = direct;
          // The connect may have shared this very fetch.
          if (direct &&
              _throughTunnel?.call() == true &&
              (await _settings.read()).appUpdateChecks) {
            return _retry(windowFollows);
          }
        case UpdateCheckFound() || UpdateCheckCurrent() || UpdateCheckSkipped():
          break;
      }
      return result;
    },
  );

  Future<UpdateCheckResult> _retry(bool windowFollows) async {
    if (!_retryOnConnect || _throughTunnel?.call() != true) {
      return const UpdateCheckSkipped();
    }
    switch (await _settings.markAppUpdateChecked(_clock())) {
      case Err():
        return const UpdateCheckSkipped();
      case Ok():
        if (_throughTunnel?.call() != true) return const UpdateCheckSkipped();
        _retryOnConnect = false;
        return _check(windowFollows);
    }
  }

  /// The check the user asked for: it ignores the switch and the day.
  Future<UpdateCheckResult> checkNow({bool windowFollows = false}) =>
      _once(() async {
        await _settings.markAppUpdateChecked(_clock());
        final result = await _check(windowFollows);
        switch (result) {
          case UpdateCheckCurrent() || UpdateCheckFound():
            _retryOnConnect = false;
          case UpdateCheckFailed()
              when _retryOnConnect && _throughTunnel?.call() == true:
            if ((await _settings.read()).appUpdateChecks) {
              return _retry(windowFollows);
            }
          case UpdateCheckSkipped() || UpdateCheckFailed():
            break;
        }
        return result;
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
    final ReleaseManifest? release;
    try {
      final testVersions = offersTestVersions(
        chosen: (await _settings.read()).testVersions,
        running: runningVersion,
      );
      release =
          testVersions ? await _newestPublished() : await _latestFullRelease();
    } on Object {
      return const UpdateCheckFailed();
    }
    if (release == null) {
      await _notices.clearNewVersion();
      return const UpdateCheckCurrent();
    }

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

  /// The latest full release, or null while none is out.
  Future<ReleaseManifest?> _latestFullRelease() async {
    final body = await _fetch(Uri.parse(releaseManifestUrl));
    if (body != null) return _described(body);
    // A full release running means that one was out, so its absence is a fault.
    if (!isPreReleaseVersion(runningVersion)) {
      throw const FormatException('no full release');
    }
    return null;
  }

  /// The newest release above the running one that this install can take, or
  /// null. The next version down stands in for one still in draft, whose tag the
  /// feed names too, and on a Play install for one Play does not offer.
  Future<ReleaseManifest?> _newestPublished() async {
    final feed = await _fetch(Uri.parse(releaseFeedUrl));
    final versions = releaseVersionsIn(feed ?? '');
    if (versions.isEmpty) throw const FormatException('no release in the feed');
    for (final version in versions) {
      if (!isNewerVersion(version, runningVersion)) break;
      final release = await fetchReleaseOf(version, fetch: _fetch);
      if (release == null) continue;
      if (release.version != version) {
        throw const FormatException('another version described');
      }
      if (!release.play && await installedFromPlay()) continue;
      return release;
    }
    return null;
  }
}

ReleaseManifest _described(String body) =>
    ReleaseManifest.tryParse(body) ??
    (throw const FormatException('not a release description'));

/// What the release [version] says of itself: null when it is not published, a
/// draft or a withdrawn one, and throws when it cannot be read.
Future<ReleaseManifest?> fetchReleaseOf(
  String version, {
  ReleaseFetcher fetch = fetchReleaseAnswer,
}) async {
  final body = await fetch(releaseManifestUri(version));
  return body == null ? null : _described(body);
}

/// The answer of [address], without cookies or credentials, held to a short
/// timeout and to the size of the feed or of a release's description.
///
/// GitHub's «latest» leaves out drafts and pre-releases, and redirects to the
/// tag of a full release: a `404` with no redirect says that none is out, and one
/// after a redirect that the release lacks the file. A tag's own address redirects
/// only to a file that is there, so its `404` with no redirect stands for a draft,
/// a withdrawn release and a missing file alike.
Future<String?> fetchReleaseAnswer(Uri address) async {
  final limit =
      address.path.endsWith('.atom') ? releaseFeedBytes : releaseManifestBytes;
  final client = HttpClient()..connectionTimeout = releaseCheckTimeout;
  try {
    final request = await client.getUrl(address).timeout(releaseCheckTimeout);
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
      if (bytes.length > limit) {
        throw const HttpException('answer too large');
      }
    }
    return utf8.decode(bytes);
  } finally {
    client.close(force: true);
  }
}
