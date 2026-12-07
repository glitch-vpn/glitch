// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch_vpn/data/vpn/link_verdicts.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

String _wireOf(LinkCheckCode code) => switch (code) {
  LinkCheckCode.none => '',
  LinkCheckCode.notInBuild => 'not_in_build',
  LinkCheckCode.protocol => 'protocol',
  LinkCheckCode.malformed => 'malformed',
  LinkCheckCode.unsupported => 'unsupported',
  LinkCheckCode.unsafe => 'unsafe',
  LinkCheckCode.invalid => 'invalid',
  LinkCheckCode.engine => 'engine',
  LinkCheckCode.unknown => 'unknown',
};

/// One engine's stub verdict. [laterHop] defaults to [carried] so a caller sets
/// it explicitly only when testing the two apart.
LinkEngineVerdict engineVerdict({
  required bool carried,
  bool? laterHop,
  LinkCheckCode? code,
  String detail = '',
}) {
  final resolvedCode =
      carried ? LinkCheckCode.none : (code ?? LinkCheckCode.unsupported);
  return LinkEngineVerdict(
    carried: carried,
    laterHop: laterHop ?? carried,
    code: resolvedCode,
    wire: _wireOf(resolvedCode),
    detail: carried ? '' : (detail.isEmpty ? 'refused' : detail),
  );
}

LinkCheckResult linkVerdictResult({
  bool xray = true,
  bool mihomo = true,
  bool? xrayLaterHop,
  bool? mihomoLaterHop,
  LinkCheckCode? xrayCode,
  LinkCheckCode? mihomoCode,
}) => LinkCheckResult(
  xray: engineVerdict(carried: xray, laterHop: xrayLaterHop, code: xrayCode),
  mihomo: engineVerdict(
    carried: mihomo,
    laterHop: mihomoLaterHop,
    code: mihomoCode,
  ),
);

Map<String, Object?> _verdictToJson(LinkEngineVerdict verdict) => {
  'carried': verdict.carried,
  'laterHop': verdict.laterHop,
  'code': verdict.wire,
  'detail': verdict.detail,
};

/// Encodes [results] in the wire shape `GlitchVpnCore.checkLinks` parses.
String checkLinksResponseJson(List<LinkCheckResult> results) => jsonEncode({
  'results': [
    for (final result in results)
      {
        'xray': _verdictToJson(result.xray),
        'mihomo': _verdictToJson(result.mihomo),
      },
  ],
});

/// A `GlitchVpnCore.debugCheckLinksJsonProvider` answering each input link with
/// [answer], preserving order.
Future<String> Function(String requestJson) stubCheckLinksJson(
  LinkCheckResult Function(String link, String fingerprint) answer,
) => (requestJson) async {
  final decoded = jsonDecode(requestJson) as Map<String, Object?>;
  final links = (decoded['links'] as List).cast<String>();
  final fingerprint = (decoded['fingerprint'] as String?) ?? '';
  return checkLinksResponseJson([
    for (final link in links) answer(link, fingerprint),
  ]);
};

/// Scheme-level stub verdict for fakes in UI and golden tests that do not test
/// engine refusal rules themselves.
LinkCheckResult defaultStubVerdict(String rawLink) {
  final lower = rawLink.trimLeft().toLowerCase();
  if (lower.startsWith('vless://') ||
      lower.startsWith('vmess://') ||
      lower.startsWith('ss://') ||
      lower.startsWith('trojan://')) {
    return linkVerdictResult(xray: true, mihomo: true);
  }
  if (lower.startsWith('socks://') ||
      lower.startsWith('socks5://') ||
      lower.startsWith('socks5h://')) {
    return linkVerdictResult(
      xray: true,
      xrayLaterHop: false,
      mihomo: true,
      mihomoLaterHop: true,
    );
  }
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return linkVerdictResult(
      xray: true,
      xrayLaterHop: false,
      mihomo: false,
      mihomoCode: LinkCheckCode.protocol,
    );
  }
  return linkVerdictResult(
    xray: false,
    xrayCode: LinkCheckCode.protocol,
    mihomo: true,
  );
}

/// Verdicts for [results] under one fingerprint. Tests build these directly;
/// the app's cache keys the same pairs.
LinkVerdicts verdictsForLinks(
  Map<String, LinkCheckResult> results, {
  String fingerprint = '',
}) {
  final normalized = fingerprint.trim();
  return LinkVerdicts.of({
    for (final MapEntry(:key, :value) in results.entries)
      (key, normalized): value,
  });
}

/// Builds a [LinkVerdicts] over [links], using [overrides] first and
/// [defaultStubVerdict] for the rest.
LinkVerdicts stubLinkVerdicts(
  Iterable<String> links, {
  Map<String, LinkCheckResult> overrides = const {},
  String fingerprint = '',
}) => verdictsForLinks({
  for (final link in links) link: overrides[link] ?? defaultStubVerdict(link),
  ...overrides,
}, fingerprint: fingerprint);
