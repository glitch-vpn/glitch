// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import 'repository_failure.dart';
import 'settings_repository.dart';
import 'store_failure.dart';

/// Where «Through a server» went back to, because the server it named is gone.
sealed class UpdateRouteReset {
  const UpdateRouteReset();

  /// A provider's server that its refresh no longer lists: the choice moves to
  /// that provider's Auto.
  const factory UpdateRouteReset.providerAuto(String providerName) =
      ResetToProviderAuto;

  /// A server of the user's own that was deleted, or a provider that was.
  static const UpdateRouteReset directly = ResetToDirectly();
}

final class ResetToProviderAuto extends UpdateRouteReset {
  const ResetToProviderAuto(this.providerName);

  final String providerName;

  @override
  bool operator ==(Object other) =>
      other is ResetToProviderAuto && other.providerName == providerName;

  @override
  int get hashCode => Object.hash(ResetToProviderAuto, providerName);
}

final class ResetToDirectly extends UpdateRouteReset {
  const ResetToDirectly();

  @override
  bool operator ==(Object other) => other is ResetToDirectly;

  @override
  int get hashCode => (ResetToDirectly).hashCode;
}

/// Keeps the stored download route from naming what is not there.
///
/// The store clears the server of a download choice when the row goes, and
/// whichever write removed it — a refresh, a delete, a provider's deletion —
/// leaves the choice `server` with nothing to go through. This reads that
/// shape and moves the choice on, so it needs no hook in the writers.
///
/// [events] has one listener and holds what happened before it arrived.
class UpdateRouteResetter {
  UpdateRouteResetter(this._db);

  final AppDatabase _db;
  final _events = StreamController<UpdateRouteReset>();
  StreamSubscription<Settings>? _watching;

  Stream<UpdateRouteReset> get events => _events.stream;

  /// Answers every change of the stored choice, the first read included, until
  /// [close].
  void start() {
    _watching ??= (_db.select(_db.appSettings)
      ..where((s) => s.id.equals(settingsRowId))).watchSingle().listen((row) {
      if (_namesNothing(row)) unawaited(reconcile());
    }, onError: (Object _) {});
  }

  /// Moves a choice whose server is gone: to its provider's Auto when that is
  /// a provider's server, to downloading directly otherwise. A store that
  /// refuses the write leaves the choice as it was.
  Future<Result<void, RepositoryFailure>> reconcile() => guardedWrite(() async {
    final reset = await _db.transaction<UpdateRouteReset?>(() async {
      final row =
          await (_db.select(_db.appSettings)
            ..where((s) => s.id.equals(settingsRowId))).getSingle();
      if (!_namesNothing(row)) return null;

      final providerId = row.updateServerProviderId;
      final provider =
          providerId == null
              ? null
              : await (_db.select(_db.providers)
                ..where((p) => p.id.equals(providerId))).getSingleOrNull();
      final settings = _db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId));

      if (provider != null && provider.kind != ProviderKind.manual) {
        await settings.write(
          AppSettingsCompanion(
            updateBalancerProviderId: Value(provider.id),
            updateServerProviderId: const Value(null),
          ),
        );
        return UpdateRouteReset.providerAuto(provider.name);
      }
      await settings.write(
        const AppSettingsCompanion(
          updateRoute: Value(UpdateRouteChoice.directly),
          updateServerProviderId: Value(null),
        ),
      );
      return UpdateRouteReset.directly;
    });
    if (reset != null && !_events.isClosed) _events.add(reset);
    return const Ok(null);
  });

  /// Not awaited past the watch: a stream nobody listens to never reports its
  /// close.
  Future<void> close() async {
    await _watching?.cancel();
    _watching = null;
    unawaited(_events.close());
  }

  bool _namesNothing(Settings row) =>
      row.updateRoute == UpdateRouteChoice.server &&
      SettingsRepository.updateSelectionOf(row) == null;
}
