// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../db/tables.dart' show UpdateRouteChoice;
import 'update_route.dart';

/// Whose download it is, which decides whose servers may carry it when it
/// falls back through a server: a provider's token goes only through that same
/// provider's servers.
sealed class UpdateOwner {
  const UpdateOwner();
}

/// A provider's subscription, and the routing profile and geo files it names.
final class ProviderOwner extends UpdateOwner {
  const ProviderOwner(this.providerId, {this.throughItsServers});

  final int providerId;

  /// The person pressed for this download, and while the Windows kill switch
  /// holds the direct way the provider's own servers may carry it, all its
  /// addresses within this time. Null where nobody pressed.
  final ServerSearch? throughItsServers;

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
/// A route is produced only when the one before it failed, so the
/// rest cost nothing when the first carries the download. The stream yields at
/// least one route.
abstract class UpdateRoutes {
  const UpdateRoutes();

  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url);

  /// The last route a download of [url] took answered, but not with the file: a
  /// refusing status or a page in its place. Nothing for routes that never
  /// change.
  void broughtNoFile(Uri url) {}
}

/// One route for every download.
class FixedUpdateRoute extends UpdateRoutes {
  const FixedUpdateRoute(this.route);

  final UpdateRoute route;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) =>
      Stream.value(route);
}

/// How one attempt ended. [refused] is an HTTP error in place of what was asked
/// for: the provider's word when the device asked it directly, while a host may
/// turn a server or a proxy away for its address alone. [failed] did not bring
/// the whole answer.
enum AttemptEnd { answered, refused, failed }

typedef RouteAttempt<T> = ({T outcome, AttemptEnd end});

/// Whether a download may go on: the network the user allows for it can be gone,
/// or the VPN it was to go through.
typedef DownloadPermission = Future<bool> Function();

/// Runs [attempt] on each of [routes] until one is answered or refused directly.
/// Without either the result is the last failure, and a refusal only where every
/// route tried brought one. [permission] is asked before each route is produced,
/// which can start a server, and again once it stands, since that takes time.
/// Once it is refused the result is of the routes tried, [refused] where none
/// was.
Future<T> attemptAcross<T>(
  Stream<UpdateRoute> routes,
  Future<RouteAttempt<T>> Function(
    UpdateRoute route,
    UpdateRouteChoice? chosenRoute,
  )
  attempt, {
  DownloadPermission? permission,
  T Function()? refused,
}) async {
  Future<bool> allowed() async => await permission?.call() ?? true;

  UpdateRouteChoice? chosenRoute;
  RouteAttempt<T>? last;
  if (await allowed()) {
    await for (final route in routes) {
      if (!await allowed()) break;
      // The first route tells a chosen server from an automatic fallback.
      if (last == null) {
        chosenRoute = switch (route) {
          DirectUpdates() => null,
          ProxiedUpdates() => UpdateRouteChoice.proxy,
          RelayedUpdates() => UpdateRouteChoice.server,
          UnusableUpdateRoute(:final choice) => choice,
        };
      }
      final tried = await attempt(route, chosenRoute);
      if (tried.end == AttemptEnd.answered ||
          tried.end == AttemptEnd.refused && route is DirectUpdates) {
        return tried.outcome;
      }
      if (last == null || tried.end == AttemptEnd.failed) last = tried;
      if (!await allowed()) break;
    }
  }
  return last == null ? refused!() : last.outcome;
}
