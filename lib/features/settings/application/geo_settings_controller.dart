// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart' show GeoTagKind, RuleKind;
import '../../../data/geo/geo_defaults.dart';
import '../../../data/geo/geo_downloads.dart';
import '../../../data/geo/geo_wanted_tags.dart' show inheritedGeoAddress;
import '../../../data/geo/renewed_geo_file.dart';
import '../../../data/net/update_routes.dart' show UserOwner;
import '../../../data/repositories/geo_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/vpn/windows_kill_switch.dart';

part 'geo_settings_controller.g.dart';

/// One geo-source card's data: the address it fetches from ([url] — the group's
/// own, or the one a group that names none reads), when it was last fetched
/// ([fetchedAt], UTC, the held file's own, null before one is held; a file the
/// app carries has the date of its release, or that a newer one was last known to
/// be the latest), the size of
/// the file at the address ([bytes], null before any fetch), whether the last
/// fetch was refused for crossing the size ceiling ([refusedTooLarge]), and the
/// [download] of the address, whoever asked for it.
class GeoSourceView {
  const GeoSourceView({
    required this.url,
    required this.fetchedAt,
    required this.bytes,
    required this.refusedTooLarge,
    this.download = const GeoDownloadState(),
    this.inherited = false,
  });

  /// The card of the file at [url] while no record says more. A file the app
  /// carries is there without one, dated by its release.
  factory GeoSourceView.unread(String url, {required bool inherited}) {
    final builtIn = builtInGeoFileAt(url);
    return GeoSourceView(
      url: url,
      inherited: inherited,
      fetchedAt: builtIn?.released,
      bytes: builtIn?.bytes,
      refusedTooLarge: false,
    );
  }

  final String url;
  final DateTime? fetchedAt;
  final int? bytes;
  final bool refusedTooLarge;
  final GeoDownloadState download;

  /// The day or the moment [fetchedAt] stands for. A file the app carries has no
  /// time, and the day of its release is the same everywhere.
  String? get dateText => switch ((fetchedAt, builtInGeoFileAt(url))) {
    (null, _) => null,
    (final at?, null) => formatTimestamp(at.toLocal()),
    (final at?, final file?) => formatDate(
      at.isAtSameMomentAs(file.released) ? at.toUtc() : at.toLocal(),
    ),
  };

  /// The group names no address, so the card shows [url] as a placeholder, not
  /// as a value.
  final bool inherited;
}

class GeoSettingsState {
  const GeoSettingsState({required this.geoip, required this.geosite});

  final GeoSourceView geoip;
  final GeoSourceView geosite;
}

/// Backs the Geoip.dat / Geosite.dat cards inside a routing rule group, keyed by
/// the group and its two stored URLs. It reads each source's last-fetch time and
/// size, follows the download of its address in the pipeline, and re-fetches on
/// demand. The URLs are editable only through [setUrl], which always writes the
/// user's own group — a delivered group's addresses are read-only.
@riverpod
class GeoSettingsController extends _$GeoSettingsController {
  late GeoRepository _geo;
  late GeoDownloads _downloads;

  @override
  Future<GeoSettingsState> build({
    required int groupId,
    required String? geoipUrl,
    required String? geositeUrl,
  }) async {
    _geo = ref.watch(geoRepositoryProvider);
    _downloads = ref.watch(geoPipelineProvider).downloads;
    ref.onDispose(_downloads.changes.listen(_follow).cancel);
    final rules = ref.watch(ruleRepositoryProvider);
    ({String geoip, String geosite})? inheritedNow;
    final changes = rules.watchGroups().listen((groups) {
      if (inheritedNow != null && inheritedNow != _inheritedIn(groups)) {
        ref.invalidateSelf();
      }
    }, onError: (Object _) {});
    ref.onDispose(changes.cancel);
    final inherited =
        inheritedNow = _inheritedIn(await rules.watchGroups().first);
    final geoip = await _read(
      geoipUrl ?? inherited.geoip,
      inherited: geoipUrl == null,
    );
    final geosite = await _read(
      geositeUrl ?? inherited.geosite,
      inherited: geositeUrl == null,
    );
    return GeoSettingsState(
      geoip: _withDownload(geoip),
      geosite: _withDownload(geosite),
    );
  }

  /// The addresses a group that names none reads.
  static ({String geoip, String geosite}) _inheritedIn(
    List<RuleGroupWithRules> entries,
  ) {
    final groups = entries.map((entry) => entry.group);
    return (
      geoip: inheritedGeoAddress(groups, RuleKind.geoip),
      geosite: inheritedGeoAddress(groups, RuleKind.geosite),
    );
  }

  Future<GeoSourceView> _read(String url, {required bool inherited}) async {
    final source = await _geo.sourceByUrl(url);
    if (builtInGeoFileAt(url) case final file?) {
      if (source == null || !renewedIsNewer(source, file)) {
        return GeoSourceView.unread(url, inherited: inherited);
      }
      return GeoSourceView(
        inherited: inherited,
        url: url,
        fetchedAt: source.fetchedAt,
        bytes: source.bytes,
        refusedTooLarge: false,
      );
    }
    return GeoSourceView(
      inherited: inherited,
      url: url,
      fetchedAt: source?.heldAt,
      bytes: source?.upstreamBytes,
      refusedTooLarge: source?.refusedTooLarge ?? false,
    );
  }

  GeoSourceView _withDownload(GeoSourceView view) => GeoSourceView(
    inherited: view.inherited,
    url: view.url,
    fetchedAt: view.fetchedAt,
    bytes: view.bytes,
    refusedTooLarge: view.refusedTooLarge,
    download: _downloads.of(view.url),
  );

  /// Shows a change to the download of [url], and once it is over the file it
  /// left.
  void _follow(String url) {
    final current = state.value;
    if (current == null) return;
    for (final kind in GeoTagKind.values) {
      final card = _card(current, kind);
      if (card.url != url) continue;
      _show(kind, card);
      if (!_card(state.value!, kind).download.coming) {
        unawaited(_readSource(kind, url));
      }
    }
  }

  Future<void> _readSource(GeoTagKind kind, String url) async {
    if (!ref.mounted) return;
    final view = await _read(
      url,
      inherited: (kind == GeoTagKind.ip ? geoipUrl : geositeUrl) == null,
    );
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null || _card(current, kind).url != url) return;
    _show(kind, view);
  }

  void _show(GeoTagKind kind, GeoSourceView view) =>
      state = AsyncData(
        _replace(state.requireValue, kind, _withDownload(view)),
      );

  Future<Result<void, KillSwitchHolding>> refresh(GeoTagKind kind) async {
    if (await windowsHoldsPressedDownload(ref.container)) {
      return const Err(KillSwitchHolding());
    }
    final current = state.value;
    if (current == null) return const Ok(null);

    final target = _card(current, kind);
    // A download already comes for this address, this card's or a background
    // one: the second tap is dropped so it cannot queue another transfer behind
    // the one in flight.
    if (target.download.coming) return const Ok(null);

    // The file a group inherits is the user's.
    final owner =
        target.inherited
            ? const UserOwner()
            : await ref.read(ruleRepositoryProvider).downloadOwnerOf(groupId);
    if (owner == null) return const Ok(null);

    await ref
        .read(geoGroupFetcherProvider)
        .refresh(target.url, kind, owner: owner);
    await _readSource(kind, target.url);
    return const Ok(null);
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
  }) => ref
      .read(ruleRepositoryProvider)
      .setUserGeoUrls(geoipUrl: geoipUrl, geositeUrl: geositeUrl);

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
