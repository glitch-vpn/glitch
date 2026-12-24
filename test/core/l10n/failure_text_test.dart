// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';
import 'package:glitch/data/sources/rule_text.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

const _failures = <ConnectFailure>[
  NothingSelected(),
  NoEngineCarriesGroup(
    protocols: {ServerProtocol.vless, ServerProtocol.amneziaWg},
    available: {VpnEngine.xray},
  ),
  VpnPermissionDenied(),
  AdministratorRightsNeeded(),
  ConsentClosedAtOnce(),
  TunnelSetupFailed(),
  RouteTargetsNotInBuild(),
  CoreRefusedStart(),
  AnotherVpnActive(),
  EngineStartFailed(VpnEngine.mihomo),
  SystemProxyRefused(),
];

const _addresses = <ExternalAddress>[
  ExternalAddressPending(),
  ExternalAddressDisabled(),
  ExternalAddressAbsent(),
  ExternalAddressFailed(),
];

const _storeFailures = <StoreFailure>[
  StoreKeyUnavailable(),
  StoreUnreadable(),
  StoreUnwritable(),
  StoreFull(),
];

const _geoStoringFailures = <GeoStoringFailure>[
  GeoSourceUnavailable(GeoSourceMissing(1)),
  GeoDatUnparseable(1),
];

const _geoRefreshFailures = <GeoRefreshFailure>[
  GeoRefreshTooLarge(),
  GeoRefreshUnreachable(),
  GeoRefreshPipelineFailed(GeoDatUnparseable(1)),
];

final _repositoryFailures = <RepositoryFailure>[
  const ProviderIsPermanent('Remote'),
  const ProviderIsManaged('Remote'),
  const ProviderNameEmpty(),
  const ProviderMissing(1),
  const ServerNameEmpty(),
  const ServerMissing(1),
  const ServerIsManaged('Remote'),
  const ServerIsConnected('Tokyo'),
  const ProviderIsConnected('Remote'),
  const ServerGroupMissing('Tokyo'),
  const ServerAlreadyInGroup('Tokyo'),
  const SubscriptionUrlInvalid(),
  const UrlSchemeUnsupported(),
  const GeoSourceMissing(1),
  const RuleGroupMissing(1),
  const RuleGroupIsManaged('Remote'),
  const RuleMissing(1),
  const RuleValueEmpty(),
  const AppRuleCannotReject(),
  RuleEntryInvalid('org.example.browser'),
  const GeoAddressRefused(GeoAddressKind.geoip),
  const ResolverListRefused(ResolverRole.servers),
  const DomainStrategyRefused(),
  const RuleGroupIsDefault(),
  const RuleGroupNameEmpty(),
  const RuleGroupNameTaken(),
];

final _routingLinkRefusals = <RoutingLinkRefusal>[
  RoutingLinkRuleRefused('org.example.browser'),
  RoutingLinkProfileRefused(RoutingRuleUnclassified('bad:entry')),
  const RoutingLinkProfileRefused(RoutingProfileMalformed()),
  const RoutingLinkProfileRefused(RoutingProfileEmpty()),
  const RoutingLinkGeoAddressRefused(GeoAddressKind.geoip),
];

final _redactor = RecordRedactor(
  serverHosts: {},
  subscriptionHosts: {},
  proxyNames: {},
  poolProxyNames: {},
);

EngineRefused _refusal(EngineRefusalKind kind, {VpnEngine? engine}) =>
    EngineRefused(kind: kind, detail: _redactor.text('reason'), engine: engine);

void main() {
  test('a refused start reads by its kind', () async {
    final t = await AppLocale.en.build();
    final labels = t.connectFailure;
    final expected = {
      EngineRefusalKind.invalidOptions: labels.invalidOptions,
      EngineRefusalKind.invalidConfig: labels.invalidConfig,
      EngineRefusalKind.coreConflict: labels.coreConflict,
      EngineRefusalKind.adapterHeld: labels.adapterHeld,
      EngineRefusalKind.administratorRightsNeeded:
          labels.administratorRightsNeeded,
      EngineRefusalKind.tunnelNotPrepared: labels.tunnelNotPrepared,
      EngineRefusalKind.tunnelLost: labels.tunnelLost,
      EngineRefusalKind.anotherVpnActive: t.vpnConsent.taken,
      EngineRefusalKind.other: labels.other,
      EngineRefusalKind.startFailed: labels.other,
    };
    expect(expected.keys, unorderedEquals(EngineRefusalKind.values));
    expect(
      const AdministratorRightsNeeded().localized(t),
      labels.administratorRightsNeeded,
    );
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(_refusal(key).localized(t), value, reason: key.name);
    }
  });

  test('a start the engine did not make names the engine', () async {
    final t = await AppLocale.en.build();
    expect(
      _refusal(
        EngineRefusalKind.startFailed,
        engine: VpnEngine.mihomo,
      ).localized(t),
      t.connectFailure.engineStartFailed(engine: 'mihomo'),
    );
  });

  test('every connect failure has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _failures) {
        expect(
          failure.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${failure.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
    }
  });

  test('no two connect failures read the same', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages = _failures.map((f) => f.localized(translations)).toSet();
      expect(
        messages,
        hasLength(_failures.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test('a rule to a single server says it is not supported', () async {
    final t = await AppLocale.en.build();

    expect(
      const RouteTargetsNotInBuild().localized(t),
      "Rules to a single server aren't supported",
    );
  });

  test('an unknown action is not worded as an unknown rule type', () async {
    final t = await AppLocale.en.build();

    expect(
      RuleLineInvalid('prxy', RuleLineFault.unknownOutbound).localized(t),
      '"prxy" is not an action',
    );
    expect(
      RuleLineInvalid('prxy', RuleLineFault.unknownKind).localized(t),
      '"prxy" is not a rule type',
    );
  });

  test('the engine failure names the protocols it could not carry', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final message = const NoEngineCarriesGroup(
        protocols: {ServerProtocol.vless, ServerProtocol.amneziaWg},
        available: {VpnEngine.xray},
      ).localized(translations);

      expect(
        message,
        contains(ServerProtocol.vless.label),
        reason: '${locale.languageCode} drops the protocols',
      );
      expect(message, contains(ServerProtocol.amneziaWg.label));
      expect(message, isNot(contains('ServerProtocol')));
      expect(message, isNot(contains('amneziaWg')));
    }
  });

  test('the engine failure names the engines this build does have', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final message = const NoEngineCarriesGroup(
        protocols: {ServerProtocol.hysteria2},
        available: {VpnEngine.xray},
      ).localized(translations);

      expect(
        message,
        contains(VpnEngine.xray.name),
        reason: '${locale.languageCode} hides which engines are present',
      );
      expect(message, isNot(contains(VpnEngine.mihomo.name)));
    }
  });

  test('a refused pin names the selected engine in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final message = const NoEngineCarriesGroup(
        protocols: {ServerProtocol.hysteria2},
        available: {VpnEngine.xray, VpnEngine.mihomo},
        pinnedEngine: VpnEngine.xray,
      ).localized(translations);

      expect(message, contains(VpnEngine.xray.name));
      expect(message, isNot(contains(VpnEngine.mihomo.name)));
    }
  });

  test('a refused delete names what it refused, in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final server = const ServerIsConnected('Tokyo').localized(translations);
      final group = const ProviderIsConnected('Remote').localized(translations);

      expect(
        server,
        contains('Tokyo'),
        reason: '${locale.languageCode} drops the server name',
      );
      expect(
        group,
        contains('Remote'),
        reason: '${locale.languageCode} drops the group name',
      );
      expect(
        server,
        isNot(group),
        reason: '${locale.languageCode} cannot tell the two refusals apart',
      );
    }
  });

  test('a row that cannot come back names it, in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final message = const ServerGroupMissing('Tokyo').localized(translations);

      expect(
        message,
        contains('Tokyo'),
        reason: '${locale.languageCode} drops the server name',
      );
      expect(
        message,
        isNot(const ServerMissing(1).localized(translations)),
        reason:
            '${locale.languageCode} cannot tell a row that is gone from one '
            'whose group is',
      );
    }
  });

  test('nothing selected does not repeat the pick-a-server warning', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      expect(
        const NothingSelected().localized(translations),
        isNot(translations.connectionInfo.notSelected),
        reason: '${locale.languageCode} would show the same words twice',
      );
    }
  });

  test('an absent exit address says which reason, in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages = _addresses.map((a) => a.localized(translations)).toSet();

      expect(
        messages.every((message) => message.trim().isNotEmpty),
        isTrue,
        reason: '${locale.languageCode} leaves an absent address blank',
      );
      expect(
        messages,
        hasLength(_addresses.length),
        reason: '${locale.languageCode} cannot tell the reasons apart',
      );
    }
  });

  test('a reported exit address is shown as it came', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();

      expect(
        const ExternalAddressReported('203.0.113.7').localized(translations),
        '203.0.113.7',
      );
    }
  });

  test('every repository failure has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _repositoryFailures) {
        expect(
          failure.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${failure.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
    }
  });

  test('a refused rule names the entry it refused, in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final entry = RuleEntryInvalid(
        'org.example.browser',
      ).localized(translations);
      final group = const RuleGroupIsManaged('Remote').localized(translations);

      expect(
        entry,
        contains('org.example.browser'),
        reason: '${locale.languageCode} drops the entry',
      );
      expect(
        group,
        contains('Remote'),
        reason: '${locale.languageCode} drops the group name',
      );
    }
  });

  test('no two rule refusals read the same', () async {
    final refusals = <RepositoryFailure>[
      const RuleGroupMissing(1),
      const RuleGroupIsManaged('Remote'),
      const RuleMissing(1),
      const RuleValueEmpty(),
      const AppRuleCannotReject(),
      RuleEntryInvalid('org.example.browser'),
    ];

    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages = refusals.map((f) => f.localized(translations)).toSet();

      expect(
        messages,
        hasLength(refusals.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test('no two routing-link refusals read the same', () async {
    final refusals = [
      for (final failure in _repositoryFailures)
        if (failure is GeoAddressRefused ||
            failure is ResolverListRefused ||
            failure is DomainStrategyRefused)
          failure,
    ];

    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages = refusals.map((f) => f.localized(translations)).toSet();

      expect(
        messages,
        hasLength(refusals.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test('every routing-link refusal has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final refusal in _routingLinkRefusals) {
        expect(
          refusal.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${refusal.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
      expect(
        RoutingLinkProfileRefused(
          RoutingRuleUnclassified('bad:entry'),
        ).localized(translations),
        contains('bad:entry'),
      );
    }
  });

  test('every store failure has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _storeFailures) {
        expect(
          failure.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${failure.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
    }
  });

  test('no two store failures read the same', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages =
          _storeFailures.map((f) => f.localized(translations)).toSet();
      expect(
        messages,
        hasLength(_storeFailures.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test('no store failure repeats the heading it is shown under', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _storeFailures) {
        expect(
          failure.localized(translations),
          isNot(translations.storeFailure.title),
          reason: '${locale.languageCode} would show the same words twice',
        );
      }
    }
  });

  test('every geo storing failure has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _geoStoringFailures) {
        expect(
          failure.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${failure.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
    }
  });

  test('no two geo storing failures read the same', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages =
          _geoStoringFailures.map((f) => f.localized(translations)).toSet();
      expect(
        messages,
        hasLength(_geoStoringFailures.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test('every geo refresh failure has a message in every locale', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      for (final failure in _geoRefreshFailures) {
        expect(
          failure.localized(translations).trim(),
          isNotEmpty,
          reason:
              '${failure.runtimeType} says nothing in ${locale.languageCode}',
        );
      }
    }
  });

  test('no two geo refresh failures read the same', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      final messages =
          _geoRefreshFailures.map((f) => f.localized(translations)).toSet();
      expect(
        messages,
        hasLength(_geoRefreshFailures.length),
        reason: '${locale.languageCode} reuses a message across variants',
      );
    }
  });

  test(
    'every diagnostic failure kind reads distinctly in every locale',
    () async {
      for (final locale in AppLocale.values) {
        final translations = await locale.build();
        final messages = {
          for (final kind in DiagnosticFailureKind.values)
            kind: diagnosticFailureText(kind, translations),
        };
        expect(messages.values.every((m) => m.trim().isNotEmpty), isTrue);
        expect(
          messages.values.toSet(),
          hasLength(DiagnosticFailureKind.values.length),
          reason: '${locale.languageCode} reuses a message across kinds',
        );
      }
    },
  );
}
