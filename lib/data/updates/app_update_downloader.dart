// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Safety cap for a single downloaded APK.
const maxApkDownloadBytes = 256 * 1024 * 1024;

/// Maximum redirect hops followed when fetching a GitHub release asset.
const _maxRedirects = 5;

/// Connection and per-chunk idle timeout for APK downloads.
const apkDownloadTimeout = Duration(seconds: 20);

/// Cancellation token for an in-flight APK download.
class DownloadCancellation {
  bool _cancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final callbacks = List<void Function()>.of(_listeners);
    _listeners.clear();
    for (final callback in callbacks) {
      callback();
    }
  }

  void addListener(void Function() callback) {
    if (_cancelled) {
      callback();
    } else {
      _listeners.add(callback);
    }
  }
}

/// What an APK download came to.
sealed class ApkDownloadResult {
  const ApkDownloadResult();
}

/// The APK downloaded completely and matched its SHA-256 digest.
class ApkDownloadReady extends ApkDownloadResult {
  const ApkDownloadReady(this.filePath);

  final String filePath;
}

/// The user cancelled the download; any partial file was removed.
class ApkDownloadCancelled extends ApkDownloadResult {
  const ApkDownloadCancelled();
}

/// The download failed on the network, returned an error, or ended short.
class ApkDownloadNetworkFailed extends ApkDownloadResult {
  const ApkDownloadNetworkFailed();
}

/// The file arrived with a different SHA-256 than `release.json` named and was
/// deleted.
class ApkDownloadHashMismatch extends ApkDownloadResult {
  const ApkDownloadHashMismatch();
}

/// Downloads a release APK to cache, reporting progress and checking its
/// SHA-256 digest before returning its path.
typedef ApkDownloadCallback =
    Future<ApkDownloadResult> Function({
      required Uri uri,
      required String fileName,
      required String expectedSha256,
      int? expectedSizeBytes,
      required void Function(int receivedBytes, int? totalBytes) onProgress,
      required DownloadCancellation cancellation,
    });

/// Downloads [uri] into a private cache subdirectory, streams chunks to disk
/// while hashing them with SHA-256, and deletes the file on any failure,
/// cancellation, short read, or hash mismatch.
Future<ApkDownloadResult> downloadVerifiedApk({
  required Uri uri,
  required String fileName,
  required String expectedSha256,
  int? expectedSizeBytes,
  required void Function(int receivedBytes, int? totalBytes) onProgress,
  required DownloadCancellation cancellation,
  @visibleForTesting Directory? cacheDirectory,
  @visibleForTesting bool allowHttpForTesting = false,
}) async {
  if (cancellation.isCancelled) return const ApkDownloadCancelled();
  if (!allowHttpForTesting && uri.scheme != 'https') {
    return const ApkDownloadNetworkFailed();
  }

  final root = cacheDirectory ?? await getTemporaryDirectory();
  final dir = Directory(p.join(root.path, 'self_update'));
  if (!dir.existsSync()) {
    await dir.create(recursive: true);
  } else {
    // Clear older versions' APKs before downloading a new one.
    await _clearDirectory(dir);
  }
  final target = File(p.join(dir.path, fileName));
  await _deleteIfExists(target);

  final client =
      HttpClient()
        ..connectionTimeout = apkDownloadTimeout
        ..autoUncompress = false;
  cancellation.addListener(() => client.close(force: true));

  IOSink? sink;
  try {
    final response = await _getFollowingRedirects(
      client,
      uri,
      allowHttpForTesting: allowHttpForTesting,
      cancellation: cancellation,
    );
    if (cancellation.isCancelled) {
      await _deleteIfExists(target);
      return const ApkDownloadCancelled();
    }
    if (response == null || response.statusCode != HttpStatus.ok) {
      await _deleteIfExists(target);
      return const ApkDownloadNetworkFailed();
    }

    final declaredLength =
        response.contentLength > 0 ? response.contentLength : null;
    if (declaredLength != null && declaredLength > maxApkDownloadBytes) {
      await _deleteIfExists(target);
      return const ApkDownloadNetworkFailed();
    }
    final reportedTotal = declaredLength ?? expectedSizeBytes;

    final digestCollector = _SingleDigestSink();
    final hashSink = sha256.startChunkedConversion(digestCollector);
    final out = target.openWrite();
    sink = out;
    var received = 0;

    onProgress(0, reportedTotal);
    await for (final chunk in response.timeout(apkDownloadTimeout)) {
      if (cancellation.isCancelled) {
        await out.close();
        sink = null;
        await _deleteIfExists(target);
        return const ApkDownloadCancelled();
      }
      received += chunk.length;
      if (received > maxApkDownloadBytes) {
        await out.close();
        sink = null;
        await _deleteIfExists(target);
        return const ApkDownloadNetworkFailed();
      }
      out.add(chunk);
      hashSink.add(chunk);
      onProgress(received, reportedTotal);
    }

    await out.flush();
    await out.close();
    sink = null;
    hashSink.close();

    if (cancellation.isCancelled) {
      await _deleteIfExists(target);
      return const ApkDownloadCancelled();
    }
    if (received == 0 ||
        (declaredLength != null && received != declaredLength)) {
      await _deleteIfExists(target);
      return const ApkDownloadNetworkFailed();
    }

    final actualSha256 = digestCollector.digest?.toString().toLowerCase();
    if (actualSha256 != expectedSha256.toLowerCase()) {
      await _deleteIfExists(target);
      return const ApkDownloadHashMismatch();
    }

    return ApkDownloadReady(target.path);
  } on Object {
    if (sink != null) {
      try {
        await sink.close();
      } on Object {
        // Best-effort close before removing the partial file.
      }
    }
    await _deleteIfExists(target);
    return cancellation.isCancelled
        ? const ApkDownloadCancelled()
        : const ApkDownloadNetworkFailed();
  } finally {
    client.close(force: true);
  }
}

Future<HttpClientResponse?> _getFollowingRedirects(
  HttpClient client,
  Uri start, {
  required bool allowHttpForTesting,
  required DownloadCancellation cancellation,
}) async {
  var current = start;
  for (var hop = 0; hop <= _maxRedirects; hop++) {
    if (cancellation.isCancelled) return null;
    if (!allowHttpForTesting && current.scheme != 'https') return null;

    final request = await client.getUrl(current).timeout(apkDownloadTimeout);
    request.followRedirects = false;
    final response = await request.close().timeout(apkDownloadTimeout);

    if (!_isRedirect(response.statusCode)) return response;
    final location = response.headers.value(HttpHeaders.locationHeader);
    await response.drain<void>();
    if (location == null || location.isEmpty) return null;
    final next = current.resolve(location);
    if (!allowHttpForTesting && next.scheme != 'https') return null;
    current = next;
  }
  return null;
}

bool _isRedirect(int status) =>
    status == HttpStatus.movedPermanently ||
    status == HttpStatus.found ||
    status == HttpStatus.seeOther ||
    status == HttpStatus.temporaryRedirect ||
    status == HttpStatus.permanentRedirect;

Future<void> _clearDirectory(Directory dir) async {
  try {
    await for (final entity in dir.list()) {
      try {
        await entity.delete(recursive: true);
      } on Object {
        // Best-effort cleanup of stale update files.
      }
    }
  } on Object {
    // Best-effort listing.
  }
}

Future<void> _deleteIfExists(File file) async {
  try {
    if (file.existsSync()) await file.delete();
  } on Object {
    // Best-effort cleanup.
  }
}

class _SingleDigestSink implements Sink<Digest> {
  Digest? digest;

  @override
  void add(Digest data) {
    digest = data;
  }

  @override
  void close() {}
}
