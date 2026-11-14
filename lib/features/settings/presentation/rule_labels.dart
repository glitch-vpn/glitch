// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/ui/glitch_segmented.dart' show GlitchOutboundTone;
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';

/// An engine as the About tab and the engine notes write it.
String engineName(VpnEngine engine) => switch (engine) {
  VpnEngine.xray => 'Xray-Core',
  VpnEngine.mihomo => 'Mihomo',
};

/// The design labels the address matcher `ip/cidr` and shows every kind and
/// outcome as words, so the enum name never reaches the screen directly.
String ruleKindLabel(Translations t, RuleKind kind) {
  final labels = t.settings.routing.ruleKind;
  return switch (kind) {
    RuleKind.domain => labels.domain,
    RuleKind.full => labels.full,
    RuleKind.keyword => labels.keyword,
    RuleKind.regexp => labels.regexp,
    RuleKind.geosite => labels.geosite,
    RuleKind.geoip => labels.geoip,
    RuleKind.app => labels.app,
    RuleKind.process => labels.process,
    RuleKind.ip => labels.ip,
  };
}

String ruleOutcomeLabel(Translations t, RuleOutcome outcome) {
  final labels = t.settings.routing.ruleOutcome;
  return switch (outcome) {
    RuleOutcome.proxy => labels.proxy,
    RuleOutcome.direct => labels.direct,
    RuleOutcome.reject => labels.reject,
    RuleOutcome.route => labels.route,
  };
}

/// The words of a stored domain strategy, in the engine's own spelling; null is
/// the default, AsIs.
String domainStrategyLabel(Translations t, String? stored) {
  final labels = t.settings.routing.domainStrategy;
  return switch (stored) {
    'ipifnonmatch' => labels.ifNonMatch,
    'ipondemand' => labels.onDemand,
    _ => labels.asis,
  };
}

GlitchOutboundTone outboundToneOf(RuleOutcome outcome) => switch (outcome) {
  RuleOutcome.proxy => GlitchOutboundTone.proxy,
  RuleOutcome.direct => GlitchOutboundTone.direct,
  RuleOutcome.reject => GlitchOutboundTone.reject,
  // The «server» segment alone takes proxy's colours: the traffic still goes
  // through the VPN.
  RuleOutcome.route => GlitchOutboundTone.proxy,
};
