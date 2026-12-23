// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show GeoTagKind;
import '../../../data/geo/geo_defaults.dart';
import '../../../data/geo/geo_downloads.dart';
import '../../../data/geo/geo_pipeline.dart' show GeoPipeline;
import '../../../data/geo/geo_refresh_failure.dart';
import '../../../data/repositories/geo_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/windows_kill_switch.dart';

part 'geo_settings_controller.g.dart';

/// A refresh in flight. [received] is the bytes read so far; [total] is the
/// declared download size, null when the server sends no `Content-Length` or
/// once the transfer is done and the off-isolate parse — which reports no bytes
/// — is running. A null [total] is what the card draws as an indeterminate bar.
class GeoDownload {
  const GeoDownload({required this.received, this.total});

  final int received;
  final int? total;
}

/// One geo-source card's data: the address it fetches from ([url] — the group's
/// own URL, or the built-in default when it names none), when it was last
/// fetched ([fetchedAt], UTC, the held file's own, null before one is held), the
/// size of the file at the address ([bytes], null before any fetch), whether the last fetch was refused for
/// crossing the size ceiling ([refusedTooLarge]), and the [download] in flight
/// when a refresh is running.
class GeoSourceView {
  const GeoSourceView({
    required this.url,
    required this.fetchedAt,
    required this.bytes,
    required this.refusedTooLarge,
    required this.download,
    this.builtIn = false,
    this.failure,
  });

  final String url;
  final DateTime? fetchedAt;
  final int? bytes;
  final bool refusedTooLarge;
  final GeoDownload? download;

  /// The group names no address, so [url] is the built-in one the file is
  /// fetched from: the card shows it as a placeholder, not as a value.
  final bool builtIn;

  /// Why the last download failed, whoever started it; null before one, and
  /// once one succeeds.
  final GeoRefreshFailure? failure;
}

class GeoSettingsState {
  const GeoSettingsState({required this.geoip, required this.geosite});

  final GeoSourceView geoip;
  final GeoSourceView geosite;
}

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: a card carries a [GeoDownload] while the
/// pipeline transfers its address, whoever started it, fed by the transport's
/// per-chunk progress. The URLs are editable only through [setUrl], which always
/// writes the user's own group — a delivered group's addresses are read-only.
@riverpod
class GeoSettingsController extends _$GeoSettingsController {
  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async {
    final repository = ref.watch(geoRepositoryProvider);
    final pipeline = ref.watch(geoPipelineProvider);
    final geoipView = await _resolve(
      repository,
      geoipUrl ?? defaultGeoipUrl,
      geoipUrl,
    );
    final geositeView = await _resolve(
      repository,
      geositeUrl ?? defaultGeositeUrl,
      geositeUrl,
    );

    _files.clear();
    final subscriptions = <StreamSubscription<GeoDownloadState>>[];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    for (final (kind, view) in [
      (GeoTagKind.ip, geoipView),
      (GeoTagKind.site, geositeView),
    ]) {
      subscriptions.add(await _follow(pipeline, kind, view.url));
    }

    return GeoSettingsState(
      geoip: _withDownload(geoipView, GeoTagKind.ip),
      geosite: _withDownload(geositeView, GeoTagKind.site),
    );
  }

  /// The download of each card's address, whoever asked.
  final Map<GeoTagKind, GeoDownloadState> _files = {};

  /// The cards whose own [refresh] has not returned.
  final Set<GeoTagKind> _refreshing = {};

  Future<GeoSourceView> _resolve(
    GeoRepository repository,
    String url,
    String? named,
  ) async {
    final source = await repository.sourceByUrl(url);
    return GeoSourceView(
      builtIn: named == null,
      url: url,
      fetchedAt: source?.heldAt,
      bytes: source?.upstreamBytes,
      refusedTooLarge: source?.refusedTooLarge ?? false,
      download: null,
    );
  }

  /// Follows the download of [url] into [kind]'s card, and returns once the one
  /// already running is known, so a card that opens mid-download starts with it.
  Future<StreamSubscription<GeoDownloadState>> _follow(
    GeoPipeline pipeline,
    GeoTagKind kind,
    String url,
  ) {
    final known = Completer<void>();
    final subscription = pipeline.downloads.watch(url).listen((file) {
      final wasRunning = _files[kind]?.transfer != null;
      _files[kind] = file;
      if (wasRunning && file.transfer == null) {
        unawaited(_readSource(kind, url));
      }
      if (known.isCompleted) {
        _showDownload(kind);
      } else {
        known.complete();
      }
    });
    return known.future.then((_) => subscription);
  }

  /// Reads [kind]'s source again once a transfer of [url] ends, so a download
  /// another caller ran shows its new date and size.
  Future<void> _readSource(GeoTagKind kind, String url) async {
    if (!ref.mounted) return;
    final source = await ref.read(geoRepositoryProvider).sourceByUrl(url);
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    final card = _card(current, kind);
    if (card.url != url) return;
    state = AsyncData(
      _replace(
        current,
        kind,
        _withDownload(
          GeoSourceView(
            builtIn: card.builtIn,
            url: card.url,
            fetchedAt: source?.heldAt,
            bytes: source?.upstreamBytes,
            refusedTooLarge: source?.refusedTooLarge ?? false,
            download: null,
          ),
          kind,
        ),
      ),
    );
  }

  void _showDownload(GeoTagKind kind) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      _replace(current, kind, _withDownload(_card(current, kind), kind)),
    );
  }

  /// [view] with what its address's download shows: the pipeline's bytes, or none
  /// yet while this card's own refresh has not reached the pipeline.
  GeoSourceView _withDownload(GeoSourceView view, GeoTagKind kind) {
    final transfer = _files[kind]?.transfer;
    return GeoSourceView(
      builtIn: view.builtIn,
      url: view.url,
      fetchedAt: view.fetchedAt,
      bytes: view.bytes,
      refusedTooLarge: view.refusedTooLarge,
      failure: _files[kind]?.failure,
      download:
          transfer != null
              ? GeoDownload(received: transfer.received, total: transfer.total)
              : _refreshing.contains(kind)
              ? const GeoDownload(received: 0)
              : null,
    );
  }

  Future<Result<void, KillSwitchHolding>> refresh(GeoTagKind kind) async {
    if (ref.read(windowsKillSwitchHoldsProvider)) {
      return const Err(KillSwitchHolding());
    }
    final current = state.value;
    if (current == null) return const Ok(null);

    final target = _card(current, kind);
    // A download already runs for this address, this card's or a background
    // one: the second tap is dropped so it cannot queue another transfer behind
    // the one in flight.
    if (target.download != null) return const Ok(null);

    _refreshing.add(kind);
    _showDownload(kind);
    try {
      final owner = await ref
          .read(ruleRepositoryProvider)
          .downloadOwnerOf(groupId);
      if (owner == null) return const Ok(null);

      await ref
          .read(geoGroupFetcherProvider)
          .refresh(target.url, kind, owner: owner);
      _refreshing.remove(kind);
      await _readSource(kind, target.url);
      return const Ok(null);
    } finally {
      if (_refreshing.remove(kind)) _showDownload(kind);
    }
  }

  /// Writes both URLs together — the one being changed and the other verbatim —
  /// because the repository takes them as a pair so a caller cannot clear one
  /// while meaning to edit the other. An emptied field clears back to the
  /// built-in default.
  Future<Result<void, RepositoryFailure>> setUrl(
    GeoTagKind kind,
    String value,
  ) {
    final trimmed = value.trim();
    final next = trimmed.isEmpty ? null : trimmed;
    return _writeUrls(
      geoipUrl: kind == GeoTagKind.ip ? next : geoipUrl,
      geositeUrl: kind == GeoTagKind.site ? next : geositeUrl,
    );
  }

  Future<Result<void, RepositoryFailure>> _writeUrls({
    required String? geoipUrl,
    required String? geositeUrl,
  }) async {
    final written = await ref
        .read(ruleRepositoryProvider)
        .setUserGeoUrls(geoipUrl: geoipUrl, geositeUrl: geositeUrl);
    if (written case Ok()) {
      ref.read(geoGroupFetcherProvider).scheduleDefaultGroup();
    }
    return written;
  }

  GeoSourceView _card(GeoSettingsState state, GeoTagKind kind) =>
      kind == GeoTagKind.ip ? state.geoip : state.geosite;

  GeoSettingsState _replace(
    GeoSettingsState state,
    GeoTagKind kind,
    GeoSourceView view,
  ) =>
      kind == GeoTagKind.ip
          ? GeoSettingsState(geoip: view, geosite: state.geosite)
          : GeoSettingsState(geoip: state.geoip, geosite: view);
}
