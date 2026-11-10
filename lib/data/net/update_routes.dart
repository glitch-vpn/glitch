// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart' show isLocalHost;
import 'update_route.dart';

/// Whose download it is, which decides whose servers may carry it when it
/// falls back through a server: a provider's token goes only through that same
/// provider's servers.
sealed class UpdateOwner {
  const UpdateOwner();
}

/// A provider's subscription, and the routing profile and geo files it names.
final class ProviderOwner extends UpdateOwner {
  const ProviderOwner(this.providerId);

  final int providerId;

  @override
  bool operator ==(Object other) =>
      other is ProviderOwner && other.providerId == providerId;

  @override
  int get hashCode => Object.hash(ProviderOwner, providerId);
}

/// What the user added themselves: their own configs and the geo addresses
/// they set.
final class UserOwner extends UpdateOwner {
  const UserOwner();

  @override
  bool operator ==(Object other) => other is UserOwner;

  @override
  int get hashCode => (UserOwner).hashCode;
}

/// The owner of what a group of rules names: its provider's, or the user's for
/// a group with no provider.
UpdateOwner updateOwnerOf(int? providerId) => switch (providerId) {
  final providerId? => ProviderOwner(providerId),
  null => const UserOwner(),
};

/// Whether [route] may carry a request to [url]. A relayed route never carries an
/// address on the user's network: the server behind it would dial that address
/// on its own network.
bool routeMayCarry(UpdateRoute route, Uri url) =>
    route is! RelayedUpdates || !isLocalHost(url.host);

/// Whether a response that came by [route] may be judged as coming from the
/// user's own network. Only a download the device made itself can: a proxy or a
/// server dials the address from its own network, so what answers there is not
/// what the user's network holds.
bool routeAnswersFromUsersNetwork(UpdateRoute route) => switch (route) {
  DirectUpdates() => true,
  ProxiedUpdates() || RelayedUpdates() || UnusableUpdateRoute() => false,
};

/// The routes one download of [url] tries for [UpdateOwner], one after another.
///
/// A route is produced only when the one before it failed to connect, so the
/// rest cost nothing when the first carries the download. The stream yields at
/// least one route.
abstract interface class UpdateRoutes {
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url);
}

/// One route for every download.
class FixedUpdateRoute implements UpdateRoutes {
  const FixedUpdateRoute(this.route);

  final UpdateRoute route;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) =>
      Stream.value(route);
}

/// What one attempt came to. [failedToConnect] is true only when no response
/// arrived over the route; once a server answered, whatever the answer and
/// however the body ended, the next route is not tried.
typedef RouteAttempt<T> = ({T outcome, bool failedToConnect});

/// Runs [attempt] on each of [routes] until one connects, and returns what the
/// last one came to.
Future<T> attemptAcross<T>(
  Stream<UpdateRoute> routes,
  Future<RouteAttempt<T>> Function(UpdateRoute route) attempt,
) async {
  RouteAttempt<T>? last;
  await for (final route in routes) {
    last = await attempt(route);
    if (!last.failedToConnect) break;
  }
  return last!.outcome;
}
