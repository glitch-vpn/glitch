// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show GeoTagKind;
import '../../../data/geo/geo_defaults.dart';
import '../../../data/geo/geo_refresh_failure.dart';
import '../../../data/repositories/geo_repository.dart';
import '../../../data/repositories/repository_failure.dart';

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

  /// Why the last refresh the user asked for failed; null before one, and once
  /// one succeeds.
  final GeoRefreshFailure? failure;
}

class GeoSettingsState {
  const GeoSettingsState({required this.geoip, required this.geosite});

  final GeoSourceView geoip;
  final GeoSourceView geosite;
}

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size and re-fetches on demand: [refresh] carries a [GeoDownload] while the
/// pipeline runs, fed by the transport's per-chunk progress. The URLs are
/// editable only through [setUrl], which always writes the user's own group — a
/// delivered group's addresses are read-only.
@riverpod
class GeoSettingsController extends _$GeoSettingsController {
  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async {
    final repository = ref.watch(geoRepositoryProvider);
    return GeoSettingsState(
      geoip: await _resolve(repository, geoipUrl ?? defaultGeoipUrl, geoipUrl),
      geosite: await _resolve(
        repository,
        geositeUrl ?? defaultGeositeUrl,
        geositeUrl,
      ),
    );
  }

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

  Future<Result<void, GeoRefreshFailure>> refresh(GeoTagKind kind) async {
    final current = state.value;
    if (current == null) return const Ok(null);

    final target = _card(current, kind);
    // A refresh already runs for this source: the second tap is dropped so it
    // cannot launch a concurrent transfer over the one in flight.
    if (target.download != null) return const Ok(null);

    void publish(GeoDownload? download) {
      final latest = state.value ?? current;
      state = AsyncData(
        _replace(
          latest,
          kind,
          GeoSourceView(
            builtIn: target.builtIn,
            url: target.url,
            fetchedAt: target.fetchedAt,
            bytes: target.bytes,
            refusedTooLarge: target.refusedTooLarge,
            download: download,
          ),
        ),
      );
    }

    publish(const GeoDownload(received: 0));

    final owner = await ref
        .read(ruleRepositoryProvider)
        .downloadOwnerOf(groupId);
    if (owner == null) {
      publish(null);
      return const Ok(null);
    }

    final result = await ref
        .read(geoPipelineProvider)
        .refreshSource(
          target.url,
          kind,
          owner: owner,
          onProgress:
              (received, total) => publish(
                GeoDownload(
                  received: received,
                  total: total < 0 ? null : total,
                ),
              ),
        );
    final source = await ref
        .read(geoRepositoryProvider)
        .sourceByUrl(target.url);

    final outcome = geoRefreshOutcome(result);
    final latest = state.value ?? current;
    state = AsyncData(
      _replace(
        latest,
        kind,
        GeoSourceView(
          builtIn: target.builtIn,
          url: target.url,
          fetchedAt: source?.heldAt,
          bytes: source?.upstreamBytes,
          refusedTooLarge: source?.refusedTooLarge ?? false,
          download: null,
          failure: switch (outcome) {
            Err(:final failure) => failure,
            Ok() => null,
          },
        ),
      ),
    );
    return outcome;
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
