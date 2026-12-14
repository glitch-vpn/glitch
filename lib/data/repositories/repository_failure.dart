// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/utils/untrusted_input.dart';
import '../sources/routing_link_import.dart';
import 'store_failure.dart';

sealed class RepositoryFailure {
  const RepositoryFailure();
}

final class KillSwitchHolding extends RepositoryFailure {
  const KillSwitchHolding();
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

/// A subscription's name is its `profile-title`, set again by every refresh,
/// so a name typed over it would silently disappear.
final class ProviderIsManaged extends RepositoryFailure {
  const ProviderIsManaged(this.name);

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

/// Carries nothing: the address is what authorises the fetch, so it is treated
/// as key material and never rides on a failure.
final class SubscriptionUrlInvalid extends RepositoryFailure {
  const SubscriptionUrlInvalid();
}

/// The address parses but names a scheme the app will not dial. Carries nothing
/// for the same reason [SubscriptionUrlInvalid] does.
final class UrlSchemeUnsupported extends RepositoryFailure {
  const UrlSchemeUnsupported();
}

/// A download outlives the row it was started for: the source it writes back to
/// can be pruned while the request is still in flight.
final class GeoSourceMissing extends RepositoryFailure {
  const GeoSourceMissing(this.id);

  final int id;
}

final class RuleGroupMissing extends RepositoryFailure {
  const RuleGroupMissing(this.id);

  final int id;
}

/// A provider's group is replaced whole on every refresh, so an edit inside it
/// would be gone at the next update.
final class RuleGroupIsManaged extends RepositoryFailure {
  const RuleGroupIsManaged(this.name);

  final String name;
}

/// A provider's group applies to its own provider's servers only, so the user
/// has no scope to choose for it.
final class RuleGroupScopeFixed extends RepositoryFailure {
  const RuleGroupScopeFixed();
}

/// Records are the user's own, so only the default group holds them.
final class RecordsOnlyInDefaultGroup extends RepositoryFailure {
  const RecordsOnlyInDefaultGroup();
}

final class RuleMissing extends RepositoryFailure {
  const RuleMissing(this.id);

  final int id;
}

final class RuleValueEmpty extends RepositoryFailure {
  const RuleValueEmpty();
}

final class AppRuleCannotReject extends RepositoryFailure {
  const AppRuleCannotReject();
}

/// One entry of a group delivered by a provider. Rule values are matchers
/// rather than credentials, so the refused one is named — clamped on the way
/// in, because it arrives over the wire and lands in a toast.
final class RuleEntryInvalid extends RepositoryFailure {
  RuleEntryInvalid(String value)
    : value = clampedForDisplay(value, maximum: valueLimit);

  static const valueLimit = 64;

  final String value;
}

/// A geo address a routing link named that the app would not dial. Names which,
/// never the address: it is key material.
final class GeoAddressRefused extends RepositoryFailure {
  const GeoAddressRefused(this.kind);

  final GeoAddressKind kind;
}

/// A resolver list a routing link named that holds an entry the app would not
/// take.
final class ResolverListRefused extends RepositoryFailure {
  const ResolverListRefused(this.role);

  final ResolverRole role;
}

/// A domain strategy the engine does not list. Carries nothing: it arrived over
/// the wire.
final class DomainStrategyRefused extends RepositoryFailure {
  const DomainStrategyRefused();
}

/// The user's default group is permanent and is not named by them.
final class RuleGroupIsDefault extends RepositoryFailure {
  const RuleGroupIsDefault();
}

final class RuleGroupNameEmpty extends RepositoryFailure {
  const RuleGroupNameEmpty();
}

/// Another group, a provider's included, already answers to the name.
final class RuleGroupNameTaken extends RepositoryFailure {
  const RuleGroupNameTaken();
}
