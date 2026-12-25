// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/results.dart';

const _own = 'https://own.example/dns';
const _provider = 'https://provider.example/dns';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late RuleRepository rules;

  setUp(() {
    db = AppDatabase.inMemory();
    settings = SettingsRepository(db);
    rules = RuleRepository(db);
  });

  tearDown(() => db.close());

  Future<RuleGroupWithRules> defaultGroup() async =>
      (await rules.watchGroups().first).singleWhere(
        (group) => group.group.isDefault,
      );

  Future<void> type(String? json) async => valueOf(
    await rules.setGroupDnsServers((await defaultGroup()).group.id, json),
  );

  Future<void> advanced(bool on) async =>
      valueOf(await settings.setDesktopAdvanced(on));

  Future<int> addProvider({String? dnsServers, int position = 1}) async {
    final providerId = await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Example',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.ruleGroups)
        .insert(
          RuleGroupsCompanion.insert(
            providerId: Value(providerId),
            position: Value(position),
            dnsServers: Value(dnsServers),
          ),
        );
    return providerId;
  }

  Future<List<String>> asked(int providerId) async {
    final preferences = await settings.read();
    return planDns(
      groups: await rules.watchGroups().first,
      scope: ProviderServers(providerId),
      depth: routingDepthOf(preferences),
      preferences: preferences,
      engine: VpnEngine.mihomo,
    ).servers;
  }

  for (final (provider, providerServers) in [
    ('a provider that names DNS', '["$_provider"]'),
    ('a provider that names none', null),
  ]) {
    final fromProvider = [if (providerServers != null) _provider];

    group('beside $provider', () {
      late int providerId;

      setUp(() async {
        providerId = await addProvider(dnsServers: providerServers);
      });

      for (final (choice, standard, inAdvanced) in [
        (StandardDns.cloudflare, ['1.1.1.1'], ['1.1.1.1']),
        (StandardDns.custom, [_own], [_own]),
        (StandardDns.provider, fromProvider, fromProvider),
        (StandardDns.automatic, const <String>[], fromProvider),
      ]) {
        test('${choice.name} stays through Advanced and back', () async {
          await type('["$_own"]');
          valueOf(await settings.setStandardDns(choice));
          expect(await asked(providerId), standard);

          await advanced(true);
          expect(await asked(providerId), inAdvanced);

          await advanced(false);
          expect(await asked(providerId), standard);
          expect((await settings.read()).standardDns, choice);
        });
      }
    });
  }

  test('Advanced shows the chosen server, not one typed before it', () async {
    await type('["$_own"]');
    valueOf(await settings.setStandardDns(StandardDns.cloudflare));
    await advanced(true);
    expect((await defaultGroup()).group.dnsServers, '["1.1.1.1"]');

    await advanced(false);
    valueOf(await settings.setStandardDns(StandardDns.automatic));
    await advanced(true);
    expect((await defaultGroup()).group.dnsServers, isNull);
  });

  test('the order of the groups decides over the chosen server', () async {
    final providerId = await addProvider(
      dnsServers: '["$_provider"]',
      position: -1,
    );
    valueOf(await settings.setStandardDns(StandardDns.quad9));
    await advanced(true);

    expect(await asked(providerId), [_provider]);
    expect((await defaultGroup()).group.dnsServers, '["9.9.9.9"]');
  });

  test('a server typed in Advanced is the choice in Standard', () async {
    final providerId = await addProvider(dnsServers: '["$_provider"]');
    valueOf(await settings.setStandardDns(StandardDns.cloudflare));
    await advanced(true);

    await type('["$_own"]');
    expect(await asked(providerId), [_own]);
    expect((await settings.read()).standardDns, StandardDns.custom);

    await type('["8.8.8.8"]');
    expect((await settings.read()).standardDns, StandardDns.google);

    await type('["1.1.1.1","8.8.8.8"]');
    expect((await settings.read()).standardDns, StandardDns.custom);

    await type(null);
    expect(await asked(providerId), [_provider]);
    expect((await settings.read()).standardDns, StandardDns.automatic);
  });

  test('a server typed into a provider\'s group leaves the choice', () async {
    final providerId = await addProvider();
    valueOf(await settings.setStandardDns(StandardDns.quad9));
    await advanced(true);

    final group = (await rules.watchGroups().first).singleWhere(
      (group) => group.group.providerId == providerId,
    );
    valueOf(await rules.setGroupDnsServers(group.group.id, '["$_own"]'));

    expect((await settings.read()).standardDns, StandardDns.quad9);
  });

  test('a server typed for Custom in Standard leaves the choice', () async {
    valueOf(await settings.setStandardDns(StandardDns.quad9));
    await type('["$_own"]');

    expect((await settings.read()).standardDns, StandardDns.quad9);
  });

  group('someone in Advanced whose choice in Standard is another', () {
    late int providerId;

    setUp(() async {
      providerId = await addProvider(
        dnsServers: '["$_provider"]',
        position: -1,
      );
      await type('["$_own"]');
      await db
          .update(db.appSettings)
          .write(
            const AppSettingsCompanion(
              desktopAdvanced: Value(true),
              standardDns: Value(StandardDns.cloudflare),
            ),
          );
    });

    test('keeps the order of the groups', () async {
      expect(await asked(providerId), [_provider]);
    });

    test('keeps the typed server in Standard and back', () async {
      await advanced(false);
      expect((await settings.read()).standardDns, StandardDns.custom);
      expect(await asked(providerId), [_own]);

      await advanced(true);
      expect((await defaultGroup()).group.dnsServers, '["$_own"]');
    });
  });
}
