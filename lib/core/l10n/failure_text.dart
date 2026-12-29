// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../data/connect_cause.dart';
import '../../data/geo/geo_pipeline.dart';
import '../../data/geo/geo_refresh_failure.dart';
import '../../data/net/response_policy.dart';
import '../../data/repositories/repository_failure.dart';
import '../../data/repositories/store_failure.dart';
import '../../data/sources/incoming_link.dart';
import '../../data/sources/parse_failure.dart';
import '../../data/sources/routing_link_import.dart';
import '../../data/sources/routing_profile.dart';
import '../../data/sources/rule_text.dart';
import '../../data/vpn/diagnostics.dart' show DiagnosticFailureKind;
import '../../data/vpn/installed_apps_source.dart';
import '../../data/vpn/session_records.dart' show EngineRefusalKind;
import '../../data/vpn/vpn_service.dart';
import '../../i18n/translations.g.dart';
import '../ui/glitch_toast.dart';
import '../utils/untrusted_input.dart';
import 'update_route_text.dart';

extension SubscriptionAddressWarningText on SubscriptionAddressWarning {
  String localized(Translations t) => switch (this) {
    SubscriptionAddressWarning.insecure => t.addConfig.insecureLink,
    SubscriptionAddressWarning.local => t.addConfig.localLink,
  };
}

extension FetchFailureText on FetchFailure {
  String localized(Translations t) {
    final labels = t.addConfig.failure;
    final code = status ?? 0;
    return switch (kind) {
      FetchFailureKind.serverUnavailable => labels.serverUnavailable(
        status: code,
      ),
      FetchFailureKind.tooManyRequests => labels.tooManyRequests(status: code),
      FetchFailureKind.timeout => labels.timeout,
      FetchFailureKind.tls => labels.tls,
      FetchFailureKind.notFound => labels.notFound(status: code),
      FetchFailureKind.rejected => labels.rejected(status: code),
      FetchFailureKind.insecureRedirect =>
        t.subscription.noServers.insecureRedirect,
      FetchFailureKind.tooLarge => t.subscription.noServers.tooLarge,
      FetchFailureKind.other => labels.other,
    };
  }
}

extension ParseFailureText on ParseFailure {
  String localized(Translations t) => switch (this) {
    UnsupportedScheme(:final scheme) when scheme.isEmpty =>
      t.configImport.notAConfigLink,
    UnsupportedScheme(:final scheme) => t.configImport.unsupportedScheme(
      scheme: scheme,
    ),
    FullAccessAmneziaKey() => t.configImport.fullAccessAmneziaKey,
    UnsupportedServer() => t.subscription.noServers.unsupportedFormat,
    MalformedLink() => t.configImport.malformedLink,
    MissingEndpoint() => t.configImport.missingEndpoint,
  };
}

List<String> configRejectionLines(
  List<ParseFailure> rejected,
  Translations t,
) => [
  if (rejected.isNotEmpty &&
      (rejected.length != 1 || rejected.single is! FullAccessAmneziaKey))
    t.addConfig.rejected(count: rejected.length),
  if (rejected.whereType<UnsupportedServer>().firstOrNull case final failure?)
    failure.localized(t),
];

extension IncomingRefusedText on IncomingRefused {
  String localized(Translations t) => switch (this) {
    IncomingRefused(encryptedFor: final app?) => t.addConfig.appLinks(app: app),
    IncomingRefused(:final rejected) when rejected.isNotEmpty =>
      configRejectionLines(rejected, t).join('\n'),
    IncomingRefused() => t.configImport.malformedLink,
  };
}

extension RepositoryFailureText on RepositoryFailure {
  String localized(Translations t) => switch (this) {
    KillSwitchHolding() => t.settings.killSwitch.connectFirst,
    ProviderIsPermanent(:final name) => t.providerGroup.permanent(name: name),
    ProviderIsManaged(:final name) => t.providerGroup.serverManaged(name: name),
    ProviderNameEmpty() => t.providerGroup.nameEmpty,
    ProviderMissing() => t.providerGroup.missing,
    ServerNameEmpty() => t.providerGroup.serverNameEmpty,
    ServerMissing() => t.providerGroup.serverMissing,
    ServerIsManaged(:final name) => t.providerGroup.serverManaged(name: name),
    ServerIsConnected(:final name) => t.providerGroup.serverConnected(
      name: name,
    ),
    ProviderIsConnected(:final name) => t.providerGroup.groupConnected(
      name: name,
    ),
    ServerGroupMissing(:final name) => t.providerGroup.serverGroupMissing(
      name: name,
    ),
    ServerAlreadyInGroup(:final name) => t.providerGroup.serverAlreadyInGroup(
      name: name,
    ),
    SubscriptionUrlInvalid() => t.subscription.urlInvalid,
    UrlSchemeUnsupported() => t.url.schemeUnsupported,
    GeoSourceMissing() => t.geo.sourceMissing,
    RuleGroupMissing() => t.routingRules.groupMissing,
    RuleGroupIsManaged(:final name) => t.routingRules.groupManaged(name: name),
    RuleGroupScopeFixed() ||
    RecordsNotInProviderGroup() => t.routingRules.groupMissing,
    RuleMissing() => t.routingRules.ruleMissing,
    RuleValueEmpty() => t.routingRules.valueEmpty,
    AppRuleCannotReject() => t.routingRules.appCannotReject,
    RuleEntryInvalid(:final value) => t.routingRules.entryInvalid(value: value),
    GeoAddressRefused() => t.routingLink.refused.geoAddress,
    ResolverListRefused() => t.routingLink.refused.resolvers,
    DomainStrategyRefused() => t.routingLink.refused.domainStrategy,
    RuleGroupIsDefault() => t.providerGroup.permanent(
      name: t.settings.routing.userRules,
    ),
    RuleGroupNameEmpty() => t.providerGroup.nameEmpty,
    RuleGroupNameTaken() => t.routingImport.nameTaken,
    StoreUnavailable(:final failure) => failure.localized(t),
  };

  /// A hold is a warning. Every other repository failure is an error.
  GlitchToastType get toastType => switch (this) {
    KillSwitchHolding() => GlitchToastType.warning,
    ProviderIsPermanent() ||
    ProviderIsManaged() ||
    ProviderNameEmpty() ||
    ProviderMissing() ||
    ServerNameEmpty() ||
    ServerMissing() ||
    ServerIsManaged() ||
    ServerIsConnected() ||
    ProviderIsConnected() ||
    ServerGroupMissing() ||
    ServerAlreadyInGroup() ||
    SubscriptionUrlInvalid() ||
    UrlSchemeUnsupported() ||
    GeoSourceMissing() ||
    RuleGroupMissing() ||
    RuleGroupIsManaged() ||
    RuleGroupScopeFixed() ||
    RecordsNotInProviderGroup() ||
    RuleMissing() ||
    RuleValueEmpty() ||
    AppRuleCannotReject() ||
    RuleEntryInvalid() ||
    GeoAddressRefused() ||
    ResolverListRefused() ||
    DomainStrategyRefused() ||
    RuleGroupIsDefault() ||
    RuleGroupNameEmpty() ||
    RuleGroupNameTaken() ||
    StoreUnavailable() => GlitchToastType.error,
  };
}

extension RoutingLinkRefusalText on RoutingLinkRefusal {
  String localized(Translations t) => switch (this) {
    RoutingLinkRuleRefused(:final entry) => t.routingRules.entryInvalid(
      value: entry,
    ),
    RoutingLinkProfileRefused(:final failure) => switch (failure) {
      RoutingRuleUnclassified(:final entry) => t.routingRules.entryInvalid(
        value: entry,
      ),
      RoutingProfileTooLarge() => t.subscription.noServers.tooLarge,
      RoutingProfileMalformed() ||
      RoutingProfileEmpty() => t.routingLink.refused.profile,
    },
    RoutingLinkGeoAddressRefused() => t.routingLink.refused.geoAddress,
  };
}

extension InstalledAppsFailureText on InstalledAppsFailure {
  String localized(Translations t) => switch (this) {
    InstalledAppsUnsupported() => t.settings.routing.appPicker.unsupported,
    InstalledAppsCoreError() => t.settings.routing.appPicker.loadFailed,
  };
}

extension RuleLineInvalidText on RuleLineInvalid {
  String localized(Translations t) {
    final labels = t.settings.routing.textView;
    return switch (fault) {
      RuleLineFault.unknownOutbound => labels.unknownAction(line: line),
      RuleLineFault.unknownKind => labels.unknownType(line: line),
      RuleLineFault.malformedValue => labels.malformed(line: line),
      RuleLineFault.appCannotReject => labels.appCannotBlock(line: line),
    };
  }
}

extension GeoStoringFailureText on GeoStoringFailure {
  String localized(Translations t) => switch (this) {
    GeoSourceUnavailable(:final failure) => failure.localized(t),
    GeoDatUnparseable() => t.geo.refresh.unparseable,
    GeoFileNotPrepared(fault: GeoPreparationFault.storage) =>
      t.connectFailure.notEnoughStorage,
    GeoFileNotPrepared(fault: GeoPreparationFault.installation) =>
      t.geo.filesDamaged,
  };
}

extension GeoRefreshFailureText on GeoRefreshFailure {
  String localized(Translations t) => switch (this) {
    GeoRefreshTooLarge() => t.geo.refresh.tooLarge,
    GeoRefreshUnreachable(:final chosenRoute) => [
      t.geo.refresh.unreachable,
      chosenUpdateRouteLabel(t, chosenRoute),
    ].nonNulls.join(' · '),
    GeoRefreshPipelineFailed(:final failure) => failure.localized(t),
  };
}

extension StoreFailureText on StoreFailure {
  String localized(Translations t) => switch (this) {
    StoreKeyUnavailable(reset: _?) ||
    StoreUnreadable(reset: _?) => t.storeFailure.unavailableHere,
    StoreKeyUnavailable() => t.storeFailure.keyUnavailable,
    StoreUnreadable() => t.storeFailure.unreadable,
    StoreUnwritable() => t.storeFailure.notSaved,
    StoreFull() => t.connectFailure.notEnoughStorage,
  };
}

extension ConnectFailureText on ConnectFailure {
  String localized(Translations t) => switch (this) {
    NothingSelected() => t.connectFailure.nothingSelected,
    VpnPermissionDenied() ||
    VpnConsentMissing() => t.connectFailure.permissionDenied,
    AdministratorRightsNeeded() => t.hotspot.reason.needsAdmin,
    ServiceNotRunning() => t.connectFailure.serviceNotRunning,
    AnotherVpnActive() => t.connectFailure.coreConflict,
    ConsentClosedAtOnce() => t.connectFailure.alwaysOnElsewhere,
    ProxyPortInUse(:final port) => t.connectFailure.portInUse(port: port),
    KillSwitchBlocksProxy() => t.proxy.warning.killSwitch,
    AlwaysOnRequiresTunnel() => t.connectFailure.alwaysOnBlocksProxy,
    SystemProxyRefused() => t.connectFailure.systemProxyRefused,
    NoEngineCarriesGroup(:final pinnedEngine) => _serverNotSupported(
      t,
      pinnedEngine,
    ),
    RuleUnbuildable() ||
    RouteTargetsNotInBuild() => t.connectFailure.invalidRule,
    EngineRefused(:final kind, :final pinnedEngine) => switch (kind) {
      EngineRefusalKind.invalidOptions ||
      EngineRefusalKind.invalidConfig => _serverNotSupported(t, pinnedEngine),
      EngineRefusalKind.coreConflict ||
      EngineRefusalKind.anotherVpnActive => t.connectFailure.coreConflict,
      EngineRefusalKind.adapterHeld => t.connectFailure.appAlreadyRunning,
      EngineRefusalKind.administratorRightsNeeded =>
        t.hotspot.reason.needsAdmin,
      EngineRefusalKind.tunnelLost => t.connectFailure.tunnelLost,
      EngineRefusalKind.startFailed ||
      EngineRefusalKind.tunnelNotPrepared ||
      EngineRefusalKind.other => t.connectFailure.other,
    },
    TunnelSetupFailed() ||
    EngineStartFailed() ||
    CoreRefusedStart() ||
    StartCancelled() ||
    SwitchSessionEnded() ||
    ReplaceRefused() ||
    RulesWouldBeLost() ||
    LinkCheckFailed() ||
    CoreUnavailable() ||
    ConfigsUnreadable() => t.connectFailure.other,
    SwitchFailed(server: final server?) => t.connectFailure.couldNotSwitch(
      server: server,
    ),
    SwitchFailed() ||
    SwitchUnconfirmed() ||
    SwitchSuperseded() => t.connectFailure.switchUnconfirmed,
    SwitchRecordNotSaved() => t.storeFailure.notSaved,
    SelectionNotSaved() => t.connectFailure.selectionNotSaved,
  };
}

String _serverNotSupported(
  Translations t,
  VpnEngine? pinnedEngine,
) => switch (pinnedEngine) {
  null => t.connectFailure.serverNotSupported,
  VpnEngine.xray => t.connectFailure.notSupportedInEngine(engine: 'Xray'),
  VpnEngine.mihomo => t.connectFailure.notSupportedInEngine(engine: 'Mihomo'),
};

extension ConnectCauseText on ConnectCause {
  String localized(Translations t) => switch (this) {
    NoNetwork() => t.common.noInternet,
    FailedConnect(:final failure) => failure.localized(t),
  };
}

extension ConnectStepText on ConnectStep {
  String localized(Translations t) => switch (this) {
    ConnectStep.changeServer => t.home.action.changeServer,
    ConnectStep.updateSubscription => t.serverSelection.update,
    ConnectStep.addConfiguration => t.home.empty.action,
    ConnectStep.vpnSettings => t.vpnConsent.vpnSettings,
    ConnectStep.openInstalledCopy || ConnectStep.openRule => t.linkWarning.open,
    ConnectStep.changePort => t.home.action.changePort,
    ConnectStep.vpnMode => t.home.action.vpnMode,
    ConnectStep.proxyMode => t.home.action.proxyMode,
  };
}

extension ExternalAddressText on ExternalAddress {
  String localized(Translations t) => switch (this) {
    ExternalAddressReported(:final value) => value,
    ExternalAddressPending() => t.connectionInfo.address.pending,
    ExternalAddressDisabled() => t.connectionInfo.address.disabled,
    ExternalAddressAbsent() => t.connectionInfo.address.absent,
    ExternalAddressFailed() => t.connectionInfo.address.failed,
  };
}

/// The words for a failure of one server in a diagnostics run; a timeout reads
/// as the subscription fetch's does.
String diagnosticFailureText(DiagnosticFailureKind kind, Translations t) {
  final labels = t.diagnostics.failure;
  return switch (kind) {
    DiagnosticFailureKind.timedOut => t.addConfig.failure.timeout,
    DiagnosticFailureKind.refused => labels.refused,
    DiagnosticFailureKind.unreachable => labels.unreachable,
    DiagnosticFailureKind.tlsHandshake => labels.tlsHandshake,
    DiagnosticFailureKind.nameNotResolved => labels.nameNotResolved,
    DiagnosticFailureKind.closed => labels.closed,
    DiagnosticFailureKind.notCarried => labels.notCarried,
    DiagnosticFailureKind.engineRefused => labels.engineRefused,
    DiagnosticFailureKind.other => labels.other,
  };
}
