// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../sources/parsed_server.dart';
import 'link_verdicts.dart';

enum EngineMode { auto, xray, mihomo }

/// The DNS server schemes xray and mihomo read; a resolver with no scheme is a
/// plain address and always read.
/// mihomo's are `parseNameServer`'s (v1.19.33). xray's are its `NewServer`'s
/// together with what the core's `toXrayServer` hands it. `tls` stays in
/// xray's list though the core drops it: the app never drops DoT itself. A
/// scheme neither engine reads is taken by xray for a host name that never
/// resolves.
const _supportedResolverSchemes = <VpnEngine, Set<String>>{
  VpnEngine.xray: {
    'https',
    'h2c',
    'https+local',
    'h2c+local',
    'tcp',
    'tcp+local',
    'tls',
    'quic',
    'quic+local',
  },
  VpnEngine.mihomo: {
    'udp',
    'tcp',
    'tls',
    'http',
    'https',
    'quic',
    'system',
    'ts',
    'tailscale',
    'et',
    'easytier',
    'dhcp',
    'rcode',
  },
};

/// Whether [engine] reads [resolver] as a DNS server. One it cannot read fails
/// the whole connect on mihomo and never resolves on xray, so the session
/// leaves it out.
bool supportsResolver(VpnEngine engine, String resolver) {
  final schemes = _supportedResolverSchemes[engine]!;
  final separator = resolver.indexOf('://');
  if (separator < 0) return true;
  return schemes.contains(resolver.substring(0, separator).toLowerCase());
}

VpnEngine? engineFor(EngineMode mode) => switch (mode) {
  EngineMode.auto => null,
  EngineMode.xray => VpnEngine.xray,
  EngineMode.mihomo => VpnEngine.mihomo,
};

/// Picks the engine for a group: the pinned one when [mode] pins an engine
/// [available] links; under [EngineMode.auto], the engine where [carriesAll]
/// holds, preferring xray then mihomo.
VpnEngine? selectEngine({
  required Set<VpnEngine> available,
  required bool Function(VpnEngine engine) carriesAll,
  EngineMode mode = EngineMode.auto,
}) {
  if (available.isEmpty) return null;

  if (engineFor(mode) case final pinned?) {
    return available.contains(pinned) ? pinned : null;
  }

  if (available.contains(VpnEngine.xray) && carriesAll(VpnEngine.xray)) {
    return VpnEngine.xray;
  }
  if (available.contains(VpnEngine.mihomo) && carriesAll(VpnEngine.mihomo)) {
    return VpnEngine.mihomo;
  }

  for (final engine in available) {
    if (carriesAll(engine)) return engine;
  }
  return null;
}

/// An unknown capability set reaches us as an empty one, so empty means every
/// engine is still a candidate rather than none. Getting this backwards turns
/// one failed capabilities read into a permanent refusal to connect.
Set<VpnEngine> candidateEngines(Set<VpnEngine> available) =>
    available.isEmpty ? VpnEngine.values.toSet() : available;

/// The engine that runs [servers] whole according to [verdicts], null when none
/// does. Under [EngineMode.auto] an engine counts only when it carries every
/// link, since each refuses a link it cannot build rather than skipping it.
VpnEngine? engineForServers(
  List<ParsedServer> servers,
  Set<VpnEngine> available,
  EngineMode mode, {
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  if (servers.isEmpty) return null;
  return selectEngine(
    available: candidateEngines(available),
    carriesAll:
        (engine) => engineCarriesAll(
          engine,
          servers,
          verdicts,
          fingerprint: fingerprint,
        ),
    mode: mode,
  );
}

/// The engine [mode] pins when the pin alone keeps [servers] from starting: it
/// carries none of them and another engine carries one. Null under
/// [EngineMode.auto], and where no engine carries any.
VpnEngine? pinRefusing(
  Iterable<ParsedServer> servers,
  Set<VpnEngine> available,
  EngineMode mode, {
  required LinkVerdicts verdicts,
  String? fingerprint,
}) {
  final pinned = engineFor(mode);
  if (pinned == null) return null;
  final candidates = candidateEngines(available);
  bool carriesAny(VpnEngine engine) =>
      candidates.contains(engine) &&
      servers.any(
        (server) =>
            engineCarries(engine, server, verdicts, fingerprint: fingerprint),
      );
  return !carriesAny(pinned) && VpnEngine.values.any(carriesAny)
      ? pinned
      : null;
}

bool engineCarries(
  VpnEngine engine,
  ParsedServer server,
  LinkVerdicts verdicts, {
  String? fingerprint,
}) =>
    verdicts.carries(engine, server.rawLink, fingerprint: fingerprint) ?? false;

bool engineCarriesAll(
  VpnEngine engine,
  Iterable<ParsedServer> servers,
  LinkVerdicts verdicts, {
  String? fingerprint,
}) => servers.every(
  (server) => engineCarries(engine, server, verdicts, fingerprint: fingerprint),
);

bool engineCarriesLaterHop(
  VpnEngine engine,
  ParsedServer server,
  LinkVerdicts verdicts, {
  String? fingerprint,
}) =>
    verdicts.carriesLaterHop(
      engine,
      server.rawLink,
      fingerprint: fingerprint,
    ) ??
    false;

/// Whether [engine] carries [server] as the first hop of a chain.
///
/// xray builds a chain only when every hop, the first included, is one it can
/// chain, and that is `laterHop` as well as `carried`. A first hop it would
/// dial alone but not chain — an ECH lookup, a browser dialer — is left out,
/// so the connect is never handed a chain xray refuses. mihomo counts the
/// first hop by the single-outbound verdict.
bool engineCarriesFirstHop(
  VpnEngine engine,
  ParsedServer server,
  LinkVerdicts verdicts, {
  String? fingerprint,
}) {
  final carried = engineCarries(
    engine,
    server,
    verdicts,
    fingerprint: fingerprint,
  );
  if (engine != VpnEngine.xray) return carried;
  return carried &&
      engineCarriesLaterHop(engine, server, verdicts, fingerprint: fingerprint);
}

/// mihomo has no `leastping`; `url-test` is its least-ping equivalent.
String balancerStrategyFor(VpnEngine engine) => switch (engine) {
  VpnEngine.xray => 'leastping',
  VpnEngine.mihomo => 'url-test',
};

String? storedBalancerStrategy(
  VpnEngine engine, {
  required String? xray,
  required String? mihomo,
}) => switch (engine) {
  VpnEngine.mihomo => mihomo,
  VpnEngine.xray => xray,
};

/// The engine whose strategies a setting under [mode] lists first: the pinned
/// one, xray's under Auto.
VpnEngine strategyEngineFor(EngineMode mode) =>
    engineFor(mode) ?? VpnEngine.xray;

/// The engines whose strategy rows the setting shows under [mode]: both under
/// Auto, the pinned engine's alone otherwise.
List<VpnEngine> strategyEnginesShown(EngineMode mode) => switch (mode) {
  EngineMode.auto => const [VpnEngine.xray, VpnEngine.mihomo],
  _ => [strategyEngineFor(mode)],
};

/// What the strategy setting of [engine] offers: null is the engine's own,
/// offered wherever the engine has a default that is not one of its names.
List<String?> balancerStrategyChoices(VpnEngine engine) {
  return [
    if (engine != VpnEngine.mihomo) null,
    ...balancerStrategiesFor(engine),
  ];
}

/// The choice of [balancerStrategyChoices] that [stored] stands for: a stored
/// name the engine does not list is replaced by the engine's own at connect, so
/// the setting shows that instead.
String? balancerStrategyInForce(VpnEngine engine, String? stored) {
  final choices = balancerStrategyChoices(engine);
  if (choices.contains(stored)) return stored;
  return choices.contains(null) ? null : balancerStrategyFor(engine);
}

/// The strategy a connect on [engine] runs, always a name.
String balancerStrategyRunning(VpnEngine engine, String? stored) =>
    balancerStrategyInForce(engine, stored) ?? balancerStrategyFor(engine);

/// The uTLS fingerprints [engine] lists, which a provider's own choice is held
/// to at connect.
List<String> fingerprintNames(VpnEngine engine) =>
    fingerprintsFor(engine).toList();

/// The names the TLS fingerprint setting offers under [mode]: the pinned
/// engine's own list, and under Auto the names both engines list, since either
/// may carry the connect.
List<String> tlsFingerprintChoices(EngineMode mode) {
  final pinned = engineFor(mode);
  if (pinned != null) return fingerprintNames(pinned);
  final mihomo = fingerprintNames(VpnEngine.mihomo).toSet();
  return [
    for (final name in fingerprintNames(VpnEngine.xray))
      if (mihomo.contains(name)) name,
  ];
}

/// The choice of [tlsFingerprintChoices] that [stored] stands for: a name the
/// engine does not list is not passed at connect, so the setting shows «From
/// the server», null, instead.
String? tlsFingerprintInForce(EngineMode mode, String? stored) =>
    tlsFingerprintChoices(mode).contains(stored) ? stored : null;
