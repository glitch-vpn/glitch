// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'geo_refresh_failure.dart';

/// The bytes a download of one address has read so far. [total] is the declared
/// size, null when the server sends none.
class GeoTransfer {
  const GeoTransfer({required this.received, this.total});

  final int received;
  final int? total;
}

/// What is known of the download of one address. [awaited] says a download is
/// decided and has not reached the wire: its turn has not come, or the held file
/// is still being read. [failure] is why the last download left no fresh file,
/// null before one and once one succeeds.
class GeoDownloadState {
  const GeoDownloadState({this.awaited = false, this.transfer, this.failure});

  final bool awaited;
  final GeoTransfer? transfer;
  final GeoRefreshFailure? failure;

  bool get coming => awaited || transfer != null;
}

/// What is coming down, what failed and why, by address, whoever asked for it.
class GeoDownloads {
  final Map<String, int> _awaited = {};
  final Map<String, GeoTransfer> _transfers = {};
  final Map<String, GeoRefreshFailure> _failures = {};
  final Set<MultiStreamController<String>> _watchers = {};

  GeoDownloadState of(String url) => GeoDownloadState(
    awaited: _awaited.containsKey(url),
    transfer: _transfers[url],
    failure: _failures[url],
  );

  /// The address of each change, as it happens.
  Stream<String> get changes => Stream.multi((controller) {
    _watchers.add(controller);
    controller.onCancel = () => _watchers.remove(controller);
  });

  /// The state of [url], the current one on listening and then each change.
  Stream<GeoDownloadState> watch(String url) => Stream.multi((controller) {
    controller.add(of(url));
    final subscription = changes
        .where((changed) => changed == url)
        .listen((_) => controller.add(of(url)));
    controller.onCancel = subscription.cancel;
  });

  /// Shows [urls] as coming until each is given back to [release]. An address
  /// two callers expect stays so until both have released it.
  void expect(Iterable<String> urls) {
    for (final url in urls) {
      _awaited[url] = (_awaited[url] ?? 0) + 1;
      _changed(url);
    }
  }

  void release(String url) {
    final left = (_awaited[url] ?? 1) - 1;
    left == 0 ? _awaited.remove(url) : _awaited[url] = left;
    _changed(url);
  }

  void progress(String url, GeoTransfer transfer) {
    _transfers[url] = transfer;
    _changed(url);
  }

  /// Ends the transfer of [url] with what it left behind.
  void finish(String url, {GeoRefreshFailure? failure}) {
    _transfers.remove(url);
    failure == null ? _failures.remove(url) : _failures[url] = failure;
    _changed(url);
  }

  void _changed(String url) {
    for (final watcher in _watchers.toList()) {
      watcher.add(url);
    }
  }
}
