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
///
/// Each event is an object of its own and equals no other, so two moves of the
/// same kind in a row are two events to whoever listens, never one.
sealed class UpdateRouteReset {
  const UpdateRouteReset();

  /// A provider's server that its refresh no longer lists: the choice moves to
  /// that provider's Auto.
  factory UpdateRouteReset.providerAuto(String providerName) =>
      ResetToProviderAuto(providerName);

  /// A server of the user's own that was deleted, or a provider that was.
  static UpdateRouteReset get directly => ResetToDirectly();
}

final class ResetToProviderAuto extends UpdateRouteReset {
  ResetToProviderAuto(this.providerName);

  final String providerName;
}

final class ResetToDirectly extends UpdateRouteReset {
  ResetToDirectly();
}

/// Moves a download choice whose server is gone, and says where it went; null
/// when the choice names something or is not «Through a server».
///
/// A server that is deleted, that a refresh stops listing or whose provider is
/// deleted clears its column through the foreign key and leaves the choice
/// `server` with nothing to go through. Run inside the transaction of the write
/// that removed it, so no reader sees that state: a provider's server moves to
/// that provider's Auto, a server of the user's own and a provider that is gone
/// to downloading directly.
Future<UpdateRouteReset?> moveAbandonedUpdateRoute(AppDatabase db) async {
  final row =
      await (db.select(db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).getSingle();
  if (!_namesNothing(row)) return null;

  final providerId = row.updateServerProviderId;
  final provider =
      providerId == null
          ? null
          : await (db.select(db.providers)
            ..where((p) => p.id.equals(providerId))).getSingleOrNull();
  final settings = db.update(db.appSettings)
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
}

bool _namesNothing(Settings row) =>
    row.updateRoute == UpdateRouteChoice.server &&
    SettingsRepository.updateSelectionOf(row) == null;

/// Delivers the moves of the download choice to the interface, and settles a
/// row an earlier run left behind.
///
/// The writers that remove a server or a provider make the move themselves, in
/// their own transaction, and announce it through [announced]; this hands each
/// one on. [start] settles, once, a choice an earlier run left naming nothing,
/// and [launched] completes when that is done.
///
/// [events] has one listener and holds what happened before it arrived.
class UpdateRouteResetter {
  UpdateRouteResetter(
    this._db, {
    Stream<UpdateRouteReset> announced = const Stream.empty(),
  }) : _announced = announced;

  final AppDatabase _db;
  final Stream<UpdateRouteReset> _announced;
  final _events = StreamController<UpdateRouteReset>();
  StreamSubscription<UpdateRouteReset>? _listening;

  Stream<UpdateRouteReset> get events => _events.stream;

  /// Completes once the choice an earlier run left has been settled; already
  /// complete before [start].
  Future<void> launched = Future.value();

  void start() {
    if (_listening != null) return;
    _listening = _announced.listen(_deliver);
    launched = reconcile().then((_) {});
  }

  /// Moves a choice whose server is gone. A store that refuses the write leaves
  /// the choice as it was.
  Future<Result<void, RepositoryFailure>> reconcile() => guardedWrite(() async {
    final reset = await _db.transaction(() => moveAbandonedUpdateRoute(_db));
    if (reset != null) _deliver(reset);
    return const Ok(null);
  });

  void _deliver(UpdateRouteReset reset) {
    if (!_events.isClosed) _events.add(reset);
  }

  /// Not awaited past the subscription: a stream nobody listens to never
  /// reports its close.
  Future<void> close() async {
    await _listening?.cancel();
    _listening = null;
    unawaited(_events.close());
  }
}
