// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../net/address_policy.dart';
import '../net/download_file.dart';
import '../net/response_policy.dart';
import '../net/routed_http_client.dart';
import '../net/update_route.dart';
import '../net/update_routes.dart';
import 'disk_full.dart';

/// The most bytes a `.dat` may have: a file of exactly this many is kept, one
/// byte more is refused.
const maximumGeoBytes = 150 * 1024 * 1024;

/// What a geo fetch came back with, one case per outcome the transport can tell
/// apart. No case carries the URL, and a body's [toString] carries its length
/// rather than its bytes — a `.dat` is not secret, but the address that dialled
/// it and any validator on it are, and `debugPrint` survives a release build.
sealed class GeoHttpResult {
  const GeoHttpResult();
}

final class GeoHttpBody extends GeoHttpResult {
  const GeoHttpBody({required this.bytes, this.etag, this.lastModified});

  final Uint8List bytes;
  final String? etag;
  final String? lastModified;

  @override
  String toString() => 'GeoHttpBody(${bytes.length} bytes)';
}

/// The body of a `.dat` was streamed into [file] and hashed from disk. [bytes]
/// and [sha256] describe the file as the address served it.
final class GeoHttpDownloaded extends GeoHttpResult {
  const GeoHttpDownloaded({
    required this.file,
    required this.bytes,
    required this.sha256,
    this.etag,
    this.lastModified,
  });

  final File file;
  final int bytes;
  final String sha256;
  final String? etag;
  final String? lastModified;

  @override
  String toString() => 'GeoHttpDownloaded($bytes bytes)';
}

final class GeoHttpNotModified extends GeoHttpResult {
  const GeoHttpNotModified();
}

/// The response was refused for size. [bytes] is the declared `Content-Length`
/// when the precheck caught it, or the count read before the stream was aborted.
final class GeoHttpTooLarge extends GeoHttpResult {
  const GeoHttpTooLarge(this.bytes);

  final int bytes;

  @override
  String toString() => 'GeoHttpTooLarge($bytes bytes)';
}

final class GeoHttpFailed extends GeoHttpResult {
  const GeoHttpFailed(this.failure);

  final TransportFailure failure;

  @override
  String toString() => 'GeoHttpFailed(${failure.name})';
}

/// Fetches a geo database and its published digest sidecar. The request shape
/// mirrors the subscription transport — manual redirect loop, no automatic
/// following, stall and total timeouts — but the body ceiling is [maximumGeoBytes]
/// and the `Content-Length` is checked before a byte of body is read.
///
/// A route that does not bring the file has failed at whatever hop it broke, a
/// redirect's host or a body cut short included, and the next one starts from
/// the first address. A status other than `200`, a file over the ceiling, a
/// redirect the policy refuses and a disk that cannot take the file are not the
/// route's: no other is tried. A full disk is thrown, as the [FileSystemException]
/// it is ([isDiskFull]).
class GeoTransport {
  GeoTransport({
    required String version,
    String? platform,
    UpdateRoutes? routes,
    Duration stallTimeout = const Duration(seconds: 15),
    Duration totalTimeout = const Duration(minutes: 30),
    int maximumBytes = maximumGeoBytes,
  }) : _routes = routes ?? const FixedUpdateRoute(DirectUpdates()),
       _stallTimeout = stallTimeout,
       _totalTimeout = totalTimeout,
       _maximumBytes = maximumBytes,
       _clients = RoutedHttpClient(
         userAgent: clientUserAgent(version, platform: platform),
         connectionTimeout: stallTimeout,
       );

  static const maximumRedirects = 5;

  /// A digest sidecar is one hex line; a build that answers the sidecar URL with
  /// anything larger is not one, and is read no further than this.
  static const _sidecarMaxBytes = 4 * 1024;

  static final _hex64 = RegExp(r'^[0-9a-fA-F]{64}$');

  final UpdateRoutes _routes;
  final RoutedHttpClient _clients;
  final Duration _stallTimeout;
  final Duration _totalTimeout;
  final int _maximumBytes;

  /// Streams the `.dat` into [destination], applying the stored validators as a
  /// conditional request so an unchanged file comes back [GeoHttpNotModified]
  /// with no body. A refused or failed transfer leaves [destination] deleted.
  /// [onProgress] reports the bytes read so far and the declared
  /// total, `-1` when the server omits `Content-Length`. [owner] is whose
  /// servers may carry the download if the route the user chose does not
  /// connect. [permission] is asked as [attemptAcross] asks it.
  ///
  /// Throws the [FileSystemException] of a disk that has no room for the file.
  Future<GeoHttpResult> fetch(
    Uri url, {
    required UpdateOwner owner,
    required File destination,
    String? etag,
    String? lastModified,
    void Function(int received, int total)? onProgress,
    DownloadPermission? permission,
  }) async {
    var downloaded = false;
    try {
      final result = await _fetch(
        url,
        owner: owner,
        permission: permission,
        into: destination,
        etag: etag,
        lastModified: lastModified,
        maximumBytes: _maximumBytes,
        onProgress: onProgress,
      );
      downloaded = result is GeoHttpDownloaded;
      return result;
    } finally {
      if (!downloaded && await destination.exists()) await destination.delete();
    }
  }

  /// Reads a `<file>.sha256` sidecar, returning the lower-cased 64-hex digest it
  /// carries or null when there is none to read — a missing sidecar, a body that
  /// is not a digest, or a fetch that failed. The caller falls back to a
  /// conditional GET on any null.
  Future<String?> fetchDigest(
    Uri url, {
    required UpdateOwner owner,
    DownloadPermission? permission,
  }) async {
    final result = await _fetch(
      url,
      owner: owner,
      permission: permission,
      maximumBytes: _sidecarMaxBytes,
    );
    switch (result) {
      case GeoHttpBody(:final bytes):
        final text = utf8.decode(bytes, allowMalformed: true).trim();
        final token = text.isEmpty ? '' : text.split(RegExp(r'\s')).first;
        return _hex64.hasMatch(token) ? token.toLowerCase() : null;
      case GeoHttpDownloaded() ||
          GeoHttpNotModified() ||
          GeoHttpTooLarge() ||
          GeoHttpFailed():
        return null;
    }
  }

  void broughtNoFile(Uri url) => _routes.broughtNoFile(url);

  void close() => _clients.close();

  Future<GeoHttpResult> _fetch(
    Uri url, {
    required UpdateOwner owner,
    required DownloadPermission? permission,
    File? into,
    String? etag,
    String? lastModified,
    required int maximumBytes,
    void Function(int received, int total)? onProgress,
  }) => attemptAcross(
    _routes.attempts(owner, url),
    (route) => _fetchVia(
      route,
      url,
      into: into,
      etag: etag,
      lastModified: lastModified,
      maximumBytes: maximumBytes,
      onProgress: onProgress,
    ),
    permission: permission,
    refused: () => const GeoHttpFailed(TransportFailure.unreachable),
  );

  Future<RouteAttempt<GeoHttpResult>> _fetchVia(
    UpdateRoute route,
    Uri url, {
    File? into,
    String? etag,
    String? lastModified,
    required int maximumBytes,
    void Function(int received, int total)? onProgress,
  }) async {
    RouteAttempt<GeoHttpResult> answered(GeoHttpResult outcome) => (
      outcome: outcome,
      routeFailed: false,
    );

    var current = url;
    // A refusing status stands even when its error body never ends.
    var serverRefused = false;
    for (var hop = 0; ; hop++) {
      HttpClientRequest? request;
      if (!routeMayCarry(route, current)) {
        return answered(const GeoHttpFailed(TransportFailure.unreachable));
      }
      try {
        request = await _clients
            .obtain(route)
            .getUrl(current)
            .timeout(_stallTimeout);
        request
          ..followRedirects = false
          ..headers.set(HttpHeaders.acceptHeader, '*/*');
        // The stored validators go to every hop: a file behind a redirect (GitHub's
        // `/latest/`) is validated by the final host's ETag.
        if (etag != null) {
          request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
        }
        if (lastModified != null) {
          request.headers.set(HttpHeaders.ifModifiedSinceHeader, lastModified);
        }

        final response = await request.close().timeout(_stallTimeout);

        if (isFollowedRedirect(response.statusCode)) {
          final next = redirectTarget(
            origin: url,
            from: current,
            location: response.headers.value(HttpHeaders.locationHeader),
          );
          await response.drain<void>().timeout(_stallTimeout);
          if (next == null || hop >= maximumRedirects) {
            return answered(const GeoHttpFailed(TransportFailure.unreachable));
          }
          current = next;
          continue;
        }

        final status = response.statusCode;
        if (status == HttpStatus.notModified) {
          await response.drain<void>().timeout(_stallTimeout);
          return answered(const GeoHttpNotModified());
        }
        if (status != HttpStatus.ok) {
          serverRefused = true;
          await response.drain<void>().timeout(_stallTimeout);
          return answered(const GeoHttpFailed(TransportFailure.unreachable));
        }

        // The header is trusted to refuse before the body is dialled for; the
        // stream guard below still stands for a response that omits it or lies.
        final declared = response.contentLength;
        if (declared > maximumBytes) {
          await _discard(response);
          return answered(GeoHttpTooLarge(declared));
        }

        final etagHeader = response.headers.value(HttpHeaders.etagHeader);
        final modifiedHeader = response.headers.value(
          HttpHeaders.lastModifiedHeader,
        );
        if (into != null) {
          final (:bytes, :sha256) = await _stream(
            response,
            into,
            maximumBytes,
            total: declared,
            onProgress: onProgress,
          );
          return answered(
            GeoHttpDownloaded(
              file: into,
              bytes: bytes,
              sha256: sha256,
              etag: etagHeader,
              lastModified: modifiedHeader,
            ),
          );
        }

        final body = await _collect(response, maximumBytes);
        return answered(
          GeoHttpBody(
            bytes: body,
            etag: etagHeader,
            lastModified: modifiedHeader,
          ),
        );
      } on _GeoTooLarge catch (tooLarge) {
        request?.abort();
        return answered(GeoHttpTooLarge(tooLarge.bytes));
      } on Object catch (error) {
        request?.abort();
        if (isDiskFull(error)) rethrow;
        return (
          outcome: GeoHttpFailed(_transportFailure(error)),
          routeFailed: !serverRefused && error is! FileSystemException,
        );
      }
    }
  }

  /// Drops the body without reading it, so an oversized response the precheck
  /// caught costs no transfer beyond its headers.
  Future<void> _discard(HttpClientResponse response) async {
    final subscription = response.listen(null);
    await subscription.cancel();
  }

  Future<Uint8List> _collect(Stream<List<int>> body, int maximumBytes) {
    final bytes = BytesBuilder(copy: false);
    final collected = Completer<Uint8List>();
    late final StreamSubscription<List<int>> chunks;

    void fail(Object error, StackTrace stackTrace) {
      if (collected.isCompleted) return;
      chunks.cancel();
      collected.completeError(error, stackTrace);
    }

    final whole = Timer(
      _totalTimeout,
      () => fail(TimeoutException('body', _totalTimeout), StackTrace.current),
    );

    chunks = body
        .timeout(_stallTimeout)
        .listen(
          (chunk) {
            bytes.add(chunk);
            if (bytes.length > maximumBytes) {
              fail(_GeoTooLarge(bytes.length), StackTrace.current);
            }
          },
          onError: fail,
          onDone: () {
            if (!collected.isCompleted) collected.complete(bytes.takeBytes());
          },
          cancelOnError: true,
        );

    return collected.future.whenComplete(whole.cancel);
  }

  /// Stops writing at the first byte past [maximumBytes]. A silence of
  /// [_stallTimeout] or a transfer past [_totalTimeout] ends it.
  Future<({int bytes, String sha256})> _stream(
    Stream<List<int>> body,
    File destination,
    int maximumBytes, {
    int total = -1,
    void Function(int received, int total)? onProgress,
  }) async {
    final progress =
        onProgress == null
            ? null
            : DownloadProgress((received) => onProgress(received, total));
    final file = await destination.open(mode: FileMode.write);
    final deadline = DateTime.now().add(_totalTimeout);
    var received = 0;

    // Each write is awaited before the next chunk is taken, so the socket is
    // paused while the disk catches up and memory holds one chunk, not the file.
    try {
      await for (final chunk in body.timeout(_stallTimeout)) {
        if (DateTime.now().isAfter(deadline)) {
          throw TimeoutException('body', _totalTimeout);
        }
        received += chunk.length;
        if (received > maximumBytes) throw _GeoTooLarge(received);
        await file.writeFrom(chunk);
        progress?.report(received);
      }
    } on Object {
      try {
        await file.close();
      } on Object {
        // The failure that ended the transfer is the one to report.
      }
      rethrow;
    }
    await file.close();
    progress?.finish(received);
    return (
      bytes: received,
      sha256: await hashDownloadedFile(destination.path),
    );
  }

  TransportFailure _transportFailure(Object error) => switch (error) {
    TimeoutException() => TransportFailure.timeout,
    TlsException() => TransportFailure.tls,
    SocketException(address: null) => TransportFailure.dns,
    _ => TransportFailure.unreachable,
  };
}

/// A body that reached the ceiling mid-stream, carrying the count read so far so
/// a refusal can record the size that refused it.
class _GeoTooLarge implements Exception {
  const _GeoTooLarge(this.bytes);

  final int bytes;
}
