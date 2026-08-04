import 'store_failure.dart';

sealed class RepositoryFailure {
  const RepositoryFailure();
}

/// The store refused the change. The exception behind it stringifies with the
/// statement and every value bound to it — for `servers`, whole config links —
/// so only the reported kind crosses the boundary.
final class StoreUnavailable extends RepositoryFailure {
  const StoreUnavailable(this.failure);

  final StoreFailure failure;
}

final class ProviderIsPermanent extends RepositoryFailure {
  const ProviderIsPermanent(this.name);

  final String name;
}

final class ProviderNameEmpty extends RepositoryFailure {
  const ProviderNameEmpty();
}

final class ProviderMissing extends RepositoryFailure {
  const ProviderMissing(this.id);

  final int id;
}

final class ServerNameEmpty extends RepositoryFailure {
  const ServerNameEmpty();
}

final class ServerMissing extends RepositoryFailure {
  const ServerMissing(this.id);

  final int id;
}

/// A subscription rewrites its servers on every refresh, so a name typed over
/// one would silently disappear.
final class ServerIsManaged extends RepositoryFailure {
  const ServerIsManaged(this.name);

  final String name;
}

/// The tunnel is running against this server. Removing it would leave a
/// connection the app can no longer name, stop cleanly or reconnect to.
final class ServerIsConnected extends RepositoryFailure {
  const ServerIsConnected(this.name);

  final String name;
}

/// Deleting a group takes its servers with it, so a live one inside refuses the
/// whole group.
final class ProviderIsConnected extends RepositoryFailure {
  const ProviderIsConnected(this.name);

  final String name;
}

/// An undo outlives the row it puts back, so the group that row belonged to can
/// be gone by the time the user takes it.
final class ServerGroupMissing extends RepositoryFailure {
  const ServerGroupMissing(this.name);

  final String name;
}

/// A group holds one row per link, and the same link can be pasted again while
/// the undo of its deletion is still standing.
final class ServerAlreadyInGroup extends RepositoryFailure {
  const ServerAlreadyInGroup(this.name);

  final String name;
}
