// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show Database, SqlError, SqliteException;

import '../../core/theme/theme_variant.dart';
import '../app_folders.dart';
import '../geo/country_rules.dart';
import '../geo/geo_defaults.dart';
import '../geo/geo_rule_validation.dart';
import '../sources/parsed_server.dart';
import '../sources/rule_values.dart' show matcherKey;
import '../vpn/engine_support.dart';
import 'database_key.dart';
import 'key_protection.dart';
import 'store_lock.dart';
import 'schema_versions.dart'
    show
        Schema14,
        Schema2,
        Schema20,
        Schema24,
        Schema25,
        Schema29,
        Schema3,
        Schema30,
        Schema33,
        Schema34,
        Schema38,
        Schema40,
        Schema43,
        Schema44,
        Schema47,
        Schema49,
        Schema5,
        Schema6;
import 'tables.dart';

export 'database_key.dart' show databaseKeyReadTimeout;

part 'app_database.g.dart';

const manualProviderDefaultName = 'My configs';
const settingsRowId = 0;

@DriftDatabase(
  tables: [
    Providers,
    Servers,
    AppSettings,
    Subscriptions,
    RuleGroups,
    RuleGroupScopes,
    Rules,
    RuleTargets,
    RuleTargetHops,
    GeoSources,
    GeoTags,
    HotspotBlockedDevices,
    Notices,
    AutomaticStarts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// An empty database. A query stream closes in the same turn its last
  /// listener leaves, so a widget test does not end on drift's cache timer.
  AppDatabase.inMemory()
    : super(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );

  static const latestSchemaVersion = 56;

  /// SQLite's count of commits made by other connections: it moves for none of
  /// this connection's own.
  Future<int> dataVersion() async {
    final row = await customSelect('PRAGMA data_version').getSingle();
    return row.read<int>('data_version');
  }

  /// Runs [write] and names the rows it changed. Drift names only a table, so
  /// the notice sent with the write's own table updates is what tells it from a
  /// write that named nothing, which is read whole. The write has a transaction
  /// of its own because a nested one leaves its updates apart from the outer
  /// transaction's: a statement beside it is never taken for part of it, and
  /// every row [write] changes must be among [rows].
  Future<T> writeConfigRows<T>(
    ConfigRowsChanged rows,
    Future<T> Function() write,
  ) => transaction(() async {
    final result = await write();
    notifyUpdates({rows});
    return result;
  });

  // Synchronous dispatch queues the read before the writing future returns.
  // The listener only queues work, so it cannot re-enter Drift during dispatch.
  Stream<Set<TableUpdate>> get configRowUpdates {
    return streamQueries.updatesForSync(_configUpdates).map((updates) {
      final hints = updates.where(_isConfigHint).toSet();
      return hints.isEmpty ? {_unknownConfigRows} : hints;
    });
  }

  TableUpdateQuery get _configUpdates => TableUpdateQuery.allOf([
    TableUpdateQuery.onTable(providers),
    TableUpdateQuery.onTable(servers),
    const TableUpdateQuery.onTableName(_configRowsNotification),
  ]);

  @override
  int get schemaVersion => latestSchemaVersion;

  Future<void> _step(String step, Future<void> Function() run) async {
    try {
      await run();
    } on SqliteException catch (error) {
      throw DatabaseStepFailed(step, error.extendedResultCode);
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await _step('create', () async {
        await m.createAll();
        await into(providers).insert(
          ProvidersCompanion.insert(
            name: manualProviderDefaultName,
            kind: ProviderKind.manual,
            deletable: const Value(false),
          ),
        );
        await into(
          appSettings,
        ).insert(const AppSettingsCompanion(id: Value(settingsRowId)));
        await customStatement('INSERT INTO rule_groups DEFAULT VALUES');
        await customStatement('UPDATE rule_groups SET is_default = 1');
      });
    },
    // `alterTable` and `createTable` emit whatever shape they are handed, so a
    // step naming a live table silently starts writing a later version's
    // columns. Both name the schema they were written against; `addColumn` and
    // `createIndex` emit one fixed fragment and cannot drift.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _step('upgrade-to-2', () async {
          await _addColumnOnce(
            m,
            Schema2(database: this).providers,
            Schema2(database: this).providers.balancerStrategy,
          );
        });
      }
      if (from < 3) {
        await _step('upgrade-to-3', () async {
          final settings = Schema3(database: this).appSettings;
          await m.alterTable(
            TableMigration(
              settings,
              newColumns: [settings.selectedBalancerProviderId],
            ),
          );
        });
      }
      if (from < 4) {
        await _step('upgrade-to-4', () async {
          // Moving the selection first: `selected_server_id` is ON DELETE SET
          // NULL, so a pick landing on a discarded copy would be cleared instead.
          await customStatement(
            'UPDATE app_settings SET selected_server_id = (SELECT MIN(kept.id) '
            'FROM servers picked JOIN servers kept '
            'ON kept.provider_id = picked.provider_id '
            'AND kept.raw_link = picked.raw_link '
            'WHERE picked.id = app_settings.selected_server_id) '
            'WHERE selected_server_id IS NOT NULL',
          );
          await customStatement(
            'DELETE FROM servers WHERE id NOT IN '
            '(SELECT MIN(id) FROM servers GROUP BY provider_id, raw_link)',
          );
          await m.createIndex(serversProviderLink);
        });
      }
      if (from < 5) {
        await _step('upgrade-to-5', () async {
          final schema = Schema5(database: this);
          final settingsAtV5 = schema.appSettings;
          await m.createTable(schema.subscriptions);
          await m.createTable(schema.ruleGroups);
          await m.createTable(schema.rules);
          await m.createTable(schema.geoSources);
          await m.createTable(schema.geoTags);
          await m.createIndex(geoTagsSourceKindTag);
          await m.addColumn(servers, servers.pendingRemoval);
          await m.addColumn(appSettings, appSettings.catchAll);
          await m.addColumn(settingsAtV5, settingsAtV5.overrideProviderRules);
          await m.addColumn(appSettings, appSettings.shareHwid);
          await m.addColumn(appSettings, appSettings.hwid);
          await m.addColumn(appSettings, appSettings.disableIpv6);
          await m.addColumn(appSettings, appSettings.disableUdp);
          await _seedUserRuleGroup();
        });
      }
      if (from < 6) {
        await _step('upgrade-to-6', () async {
          final settingsAtV6 = Schema6(database: this).appSettings;
          await m.addColumn(settingsAtV6, settingsAtV6.dnsServers);
          await m.addColumn(settingsAtV6, settingsAtV6.dnsDirectServers);
          await m.addColumn(settingsAtV6, settingsAtV6.dnsHosts);
          await m.addColumn(appSettings, appSettings.fakeIp);
          await m.addColumn(settingsAtV6, settingsAtV6.domainStrategy);
          await m.addColumn(
            settingsAtV6,
            settingsAtV6.allowProviderDnsSettings,
          );
        });
      }
      if (from < 7) {
        await _step('upgrade-to-7', () async {
          await m.addColumn(subscriptions, subscriptions.refillAt);
        });
      }
      if (from < 8) {
        await _step('upgrade-to-8', () async {
          await _addColumnOnce(m, appSettings, appSettings.desktopAdvanced);
        });
      }
      if (from < 9) {
        await _step('upgrade-to-9', () async {
          await _addColumnOnce(m, providers, providers.lastUsedAt);
        });
      }
      if (from < 10) {
        await _step('upgrade-to-10', () async {
          await _addColumnOnce(m, providers, providers.fingerprint);
          await _addColumnOnce(m, subscriptions, subscriptions.autoroutingUrl);
          await _addColumnOnce(m, appSettings, appSettings.connectedServerIds);
        });
      }
      if (from < 11) {
        await _step('upgrade-to-11', () async {
          final subscriptionsAtV43 = Schema43(database: this).subscriptions;
          await _addColumnOnce(
            m,
            subscriptionsAtV43,
            subscriptionsAtV43.announce,
          );
          await _addColumnOnce(
            m,
            subscriptionsAtV43,
            subscriptionsAtV43.announceEnabled,
          );
        });
      }
      if (from < 27) {
        await _step('upgrade-to-27', () async {
          await _addColumnOnce(m, appSettings, appSettings.updateRoute);
          await _addColumnOnce(m, appSettings, appSettings.updateProxy);
          await _addColumnOnce(m, appSettings, appSettings.backgroundWifiOnly);
        });
      }
      if (from < 28) {
        await _step('upgrade-to-28', () async {
          final subscriptionsAtV43 = Schema43(database: this).subscriptions;
          await _addColumnOnce(
            m,
            subscriptionsAtV43,
            subscriptionsAtV43.announceReceivedAt,
          );
          await _addColumnOnce(
            m,
            subscriptionsAtV43,
            subscriptionsAtV43.announceReading,
          );
          // An announcement kept before the centre existed arrived with the
          // last response, and nobody has seen it.
          await customStatement(
            'UPDATE subscriptions SET announce_received_at = last_success_at '
            'WHERE announce IS NOT NULL AND announce_received_at IS NULL',
          );
        });
      }
      if (from < 29) {
        await _step('upgrade-to-29', () async {
          final schema = Schema29(database: this);
          await m.createTable(schema.ruleTargets);
          await m.createTable(schema.ruleTargetHops);
        });
      }
      if (from < 12) {
        await _step('upgrade-to-12', () async {
          await _addColumnOnce(m, rules, rules.geoTagPresent);
        });
      }
      if (from < 13) {
        await _step('upgrade-to-13', () async {
          await _addColumnOnce(m, providers, providers.folded);
        });
      }
      if (from < 14) {
        await _step('upgrade-to-14', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.selectedAllProviders,
          );
          final settings = Schema14(database: this).appSettings;
          await _addColumnOnce(
            m,
            settings,
            settings.allProvidersBalancerStrategy,
          );
        });
      }
      if (from < 15) {
        await _step('upgrade-to-15', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.xrayBalancerStrategy,
          );
          final settings = Schema14(database: this).appSettings;
          final providersAtV14 = Schema14(database: this).providers;
          // The update reads the column the drop below removes, so a run
          // killed between the two finds it gone and has nothing left to copy.
          if (await _hasColumn(
            settings.actualTableName,
            settings.allProvidersBalancerStrategy.name,
          )) {
            // Providers carrying equally many strategies tie to the lower name.
            await customStatement(
              'UPDATE app_settings SET balancer_strategy = COALESCE('
              'all_providers_balancer_strategy, '
              '(SELECT balancer_strategy FROM providers '
              'WHERE balancer_strategy IS NOT NULL '
              'GROUP BY balancer_strategy '
              'ORDER BY COUNT(*) DESC, balancer_strategy LIMIT 1))',
            );
          }
          await _dropColumnOnce(
            m,
            settings,
            settings.allProvidersBalancerStrategy,
          );
          await _dropColumnOnce(
            m,
            providersAtV14,
            providersAtV14.balancerStrategy,
          );
        });
      }
      if (from < 16) {
        await _step('upgrade-to-16', () async {
          await _addColumnOnce(m, ruleGroups, ruleGroups.isDefault);
          // A v15 database has one group with no provider: the user's own.
          await customStatement(
            'UPDATE rule_groups SET is_default = 1 WHERE provider_id IS NULL',
          );
        });
      }
      if (from < 17) {
        await _step('upgrade-to-17', () async {
          // A `304` leaves stored rows as they are; with no validators the next
          // refresh fetches and re-reads the whole body.
          await customStatement(
            'UPDATE subscriptions SET etag = NULL, last_modified = NULL',
          );
        });
      }
      if (from < 18) {
        await _step('upgrade-to-18', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.mihomoBalancerStrategy,
          );
        });
      }
      if (from < 19) {
        await _step('upgrade-to-19', () async {
          await _addColumnOnce(
            m,
            subscriptions,
            subscriptions.refreshIntervalHours,
          );
        });
      }
      if (from < 20) {
        await _step('upgrade-to-20', () async {
          await _addColumnOnce(m, rules, rules.fromAppList);
        });
      }
      if (from < 21) {
        await _step('upgrade-to-21', () async {
          final subscriptionsAtV20 = Schema20(database: this).subscriptions;
          await _dropColumnOnce(
            m,
            subscriptionsAtV20,
            subscriptionsAtV20.rejectedSince,
          );
        });
      }
      if (from < 22) {
        await _step('upgrade-to-22', () async {
          await _addColumnOnce(m, ruleGroups, ruleGroups.droppedEntryCount);
        });
      }
      if (from < 23) {
        await _step('upgrade-to-23', () async {
          // EnumNameConverter throws on a name EngineMode does not have.
          await customStatement(
            "UPDATE app_settings SET engine_mode = 'auto' "
            "WHERE engine_mode = 'awg'",
          );
        });
      }
      if (from < 24) {
        await _step('upgrade-to-24', () async {
          await _addColumnOnce(m, geoSources, geoSources.upstreamSha256);
          await _addColumnOnce(m, geoSources, geoSources.upstreamBytes);
          await _addColumnOnce(m, geoSources, geoSources.heldAt);
          await _addColumnOnce(m, geoTags, geoTags.held);
          // A file stored before the cut is whole, so it is its own upstream and
          // every one of its tags is held. A refusal wrote the size that
          // refused it where the held file's goes, so that size moves to the
          // upstream and the held size is left unknown.
          await customStatement(
            'UPDATE geo_sources SET upstream_sha256 = sha256, '
            'upstream_bytes = bytes WHERE refused_too_large = 0 '
            'AND sha256 IS NOT NULL AND upstream_sha256 IS NULL',
          );
          await customStatement(
            'UPDATE geo_sources SET held_at = fetched_at '
            'WHERE sha256 IS NOT NULL AND held_at IS NULL',
          );
          await customStatement(
            'UPDATE geo_sources SET upstream_sha256 = sha256, '
            'upstream_bytes = bytes, bytes = NULL '
            'WHERE refused_too_large = 1 AND upstream_bytes IS NULL',
          );
        });
      }
      if (from < 25) {
        await _step('upgrade-to-25', () async {
          final groupsAtV25 = Schema25(database: this).ruleGroups;
          await _addColumnOnce(m, groupsAtV25, groupsAtV25.appliesToAllServers);
          await _addColumnOnce(m, ruleGroups, ruleGroups.position);
          await _addColumnOnce(m, appSettings, appSettings.standardDns);

          // A copy runs only while the first column below to be dropped among
          // those it reads is still there, and the columns are dropped after
          // every copy: a run killed part way finds a column gone only once
          // each copy that read it is done, so it repeats the copies that were
          // not and skips the rest.
          final settingsAtV24 = Schema24(database: this).appSettings;
          if (await _hasColumn('app_settings', 'override_provider_rules')) {
            await _numberGroupsByOverrideSwitch();
          }
          if (await _hasColumn('app_settings', 'dns_direct_servers')) {
            await customStatement(
              'UPDATE rule_groups SET '
              'dns_servers = (SELECT dns_servers FROM app_settings), '
              'dns_direct_servers = (SELECT dns_direct_servers FROM app_settings), '
              'dns_hosts = (SELECT dns_hosts FROM app_settings), '
              'domain_strategy = (SELECT domain_strategy FROM app_settings) '
              'WHERE is_default = 1',
            );
          }
          if (await _hasColumn('app_settings', 'allow_provider_dns_settings')) {
            await _chooseStandardDns();
          }
          await _dropColumnOnce(
            m,
            settingsAtV24,
            settingsAtV24.overrideProviderRules,
          );
          await _dropColumnOnce(
            m,
            settingsAtV24,
            settingsAtV24.allowProviderDnsSettings,
          );
          await _dropColumnOnce(
            m,
            settingsAtV24,
            settingsAtV24.dnsDirectServers,
          );
          await _dropColumnOnce(m, settingsAtV24, settingsAtV24.dnsHosts);
          await _dropColumnOnce(m, settingsAtV24, settingsAtV24.domainStrategy);
          await _dropColumnOnce(m, settingsAtV24, settingsAtV24.dnsServers);
        });
      }
      if (from < 26) {
        await _step('upgrade-to-26', () async {
          await _addColumnOnce(m, appSettings, appSettings.tlsFingerprint);
        });
      }
      // Rebuilds `app_settings` for its new check, copying every column the
      // earlier steps added, so it runs after the last of them.
      if (from < 30) {
        await _step('upgrade-to-30', () async {
          final settings = Schema30(database: this).appSettings;
          await m.alterTable(
            TableMigration(
              settings,
              newColumns: [
                settings.updateServerId,
                settings.updateBalancerProviderId,
                settings.updateAllProviders,
                settings.updateServerProviderId,
              ],
            ),
          );
        });
      }
      // A database between v25 and v30 holds profiles parked for a tap that no
      // longer exists. They are applied as parked, then the columns go.
      if (from < 31) {
        await _step('upgrade-to-31', () async {
          final groupsAtV30 = Schema30(database: this).ruleGroups;
          if (await _hasColumn('rule_groups', 'pending_profile')) {
            await _applyParkedProfiles();
          }
          await _dropColumnOnce(m, groupsAtV30, groupsAtV30.pendingProfile);
          await _dropColumnOnce(m, groupsAtV30, groupsAtV30.profileSha256);
        });
      }
      if (from < 32) {
        await _step('upgrade-to-32', () async {
          await _addColumnOnce(m, appSettings, appSettings.checkAddresses);
        });
      }
      if (from < 33) {
        await _step('upgrade-to-33', () async {
          await _addColumnOnce(m, appSettings, appSettings.probeAddress);
        });
      }
      if (from < 34) {
        await _step('upgrade-to-34', () async {
          final groupsAtV33 = Schema33(database: this).ruleGroups;
          await _dropColumnOnce(
            m,
            groupsAtV33,
            groupsAtV33.appliesToAllServers,
          );
          await _addColumnOnce(m, ruleGroups, ruleGroups.scopedToServerGroups);
          await m.createTable(Schema34(database: this).ruleGroupScopes);
        });
      }
      if (from < 35) {
        await _step('upgrade-to-35', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.serversTableColumnWidths,
          );
        });
      }
      if (from < 36) {
        await _step('upgrade-to-36', () async {
          await _addColumnOnce(m, servers, servers.favourite);
        });
      }
      if (from < 37) {
        await _step('upgrade-to-37', () async {
          await _addColumnOnce(m, appSettings, appSettings.selectedFavourites);
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.selectedServerFromFavourites,
          );
        });
      }
      if (from < 38) {
        await _step('upgrade-to-38', () async {
          await _addColumnOnce(m, appSettings, appSettings.hotspotEnabled);
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.hotspotBlockWhileVpnOff,
          );
          await _addColumnOnce(m, appSettings, appSettings.hotspotName);
          await _addColumnOnce(m, appSettings, appSettings.hotspotPassphrase);
          await _addColumnOnce(m, appSettings, appSettings.hotspotBand);
          await m.createTable(Schema38(database: this).hotspotBlockedDevices);
        });
      }
      if (from < 39) {
        await _step('upgrade-to-39', () async {
          await _addColumnOnce(m, appSettings, appSettings.reduceMotion);
        });
      }
      if (from < 40) {
        await _step('upgrade-to-40', () async {
          final settingsAtV40 = Schema40(database: this).appSettings;
          await _addColumnOnce(m, settingsAtV40, settingsAtV40.playHome);
        });
      }
      if (from < 41) {
        await _step('upgrade-to-41', () async {
          final settingsAtV40 = Schema40(database: this).appSettings;
          await _addColumnOnce(m, appSettings, appSettings.homeStyle);
          await _addColumnOnce(m, appSettings, appSettings.connectLook);
          await _dropColumnOnce(m, settingsAtV40, settingsAtV40.playHome);
        });
      }
      if (from < 42) {
        await _step('upgrade-to-42', () async {
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.inspectorColumnWidths,
          );
        });
      }
      if (from < 43) {
        await _step('upgrade-to-43', () async {
          await _addColumnOnce(m, appSettings, appSettings.firstRunDone);
          final settingsAtV43 = Schema43(database: this).appSettings;
          await _addColumnOnce(
            m,
            settingsAtV43,
            settingsAtV43.vpnConsentGranted,
          );
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.notificationRationaleShownCount,
          );
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.notificationRationaleDeclined,
          );
          await customStatement(
            'UPDATE app_settings SET first_run_done = 1 WHERE '
            'EXISTS (SELECT 1 FROM servers) OR '
            'EXISTS (SELECT 1 FROM subscriptions)',
          );
        });
      }
      if (from < 44) {
        await _step('upgrade-to-44', () async {
          final schema = Schema44(database: this);
          await m.createTable(schema.notices);
          await _createIndexOnce(m, schema.noticesStanding);
          await _createIndexOnce(m, schema.noticesProviderArrived);
          await _addColumnOnce(m, subscriptions, subscriptions.expiresAtSeenAt);
          await _carryAnnouncements(m);
        });
      }
      if (from < 45) {
        await _step('upgrade-to-45', () async {
          await _addColumnOnce(m, appSettings, appSettings.appUpdateChecks);
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.lastAppUpdateCheckAt,
          );
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.appUpdateShownVersion,
          );
        });
      }
      if (from < 46) {
        await _step('upgrade-to-46', () async {
          await _addColumnOnce(m, appSettings, appSettings.endingNotices);
          await _addColumnOnce(
            m,
            appSettings,
            appSettings.announcementsEnabled,
          );
        });
      }
      if (from < 47) {
        await _step('upgrade-to-47', () async {
          await _addColumnOnce(m, appSettings, appSettings.startWithSystem);
          await _addColumnOnce(m, appSettings, appSettings.connectOnLaunch);
          final settingsAtV47 = Schema47(database: this).appSettings;
          await _addColumnOnce(m, settingsAtV47, settingsAtV47.tunnelLeftUp);
        });
      }
      if (from < 48) {
        await _step('upgrade-to-48', () async {
          final settingsAtV47 = Schema47(database: this).appSettings;
          await _dropColumnOnce(m, settingsAtV47, settingsAtV47.tunnelLeftUp);
        });
      }
      if (from < 49) {
        await _step('upgrade-to-49', () async {
          final starts = Schema49(database: this).automaticStarts;
          await _createTableOnce(m, starts);
        });
      }
      if (from < 50) {
        await _step('upgrade-to-50', () async {
          final settingsAtV49 = Schema49(database: this).appSettings;
          await _dropColumnOnce(
            m,
            settingsAtV49,
            settingsAtV49.vpnConsentGranted,
          );
        });
      }
      if (from < 51) {
        await _step('upgrade-to-51', () async {
          await _addColumnOnce(m, appSettings, appSettings.connectionMode);
          await _addColumnOnce(m, appSettings, appSettings.proxyPort);
          await _addColumnOnce(m, appSettings, appSettings.proxyAuth);
          await _addColumnOnce(m, appSettings, appSettings.proxyLogin);
          await _addColumnOnce(m, appSettings, appSettings.proxyPassword);
          await _addColumnOnce(m, appSettings, appSettings.connectedProxy);
        });
      }
      if (from < 52) {
        await _step('upgrade-to-52', () async {
          await _addColumnOnce(m, geoSources, geoSources.nextTryAt);
          await _blankSeededGeoAddresses();
          await _forgetGeoFilesAtBuiltInAddresses();
          await transaction(_nameCountrySitesByWhatExists);
        });
      }
      if (from < 53) {
        await _step('ask-for-whole-servers', () async {
          // A 304 would keep the links stored without options they now carry.
          await customStatement(
            'UPDATE subscriptions SET etag = NULL, last_modified = NULL',
          );
        });
      }
      if (from < 54) {
        await _step('upgrade-to-54', () async {
          await _addColumnOnce(m, appSettings, appSettings.favouritesFolded);
        });
      }
      if (from < 55) {
        await _step('upgrade-to-55', () async {
          await _addColumnOnce(m, subscriptions, subscriptions.keptListReason);
          await _addColumnOnce(
            m,
            subscriptions,
            subscriptions.refusalExpiresAt,
          );
          await _addColumnOnce(m, subscriptions, subscriptions.refusalRefillAt);
          await _addColumnOnce(m, notices, notices.refusalReason);
          await _addColumnOnce(m, subscriptions, subscriptions.moveUrl);
          await _addColumnOnce(m, subscriptions, subscriptions.revision);
          await _addColumnOnce(
            m,
            ruleGroups,
            ruleGroups.deliveredByCurrentAddress,
          );
          await _addColumnOnce(m, ruleGroups, ruleGroups.providerContentEdited);
          // Neither fact is known of a stored group, so until a profile arrives
          // it counts as edited and as delivered elsewhere: no join takes it.
          await customStatement(
            'UPDATE rule_groups SET delivered_by_current_address = 0, '
            'provider_content_edited = 1 WHERE provider_id IS NOT NULL',
          );
        });
      }
      if (from < 56) {
        await _step('upgrade-to-56', () async {
          await _addColumnOnce(m, appSettings, appSettings.testVersions);
        });
      }
      if (from < 52) {
        // What the rules of the default group, and of every group that reads its
        // files, find in the file they read now: another one from v52 on. A
        // database older than v12 never had these marks, and v31 wrote rules
        // without them. This reads the tables as the latest schema has them, so
        // it runs after the last step.
        await _step('record-geo-tag-checks', () => recordGeoTagChecks(this));
      }
    },
    beforeOpen:
        (details) => _step('open', () async {
          await customStatement('PRAGMA foreign_keys = ON');
          // The stored notices of kinds outside [NoticeKind] go.
          if (details.versionNow >= 44) {
            try {
              await customStatement(
                'DELETE FROM notices WHERE kind IN '
                "('subscriptionEnding', 'subscriptionEnded')",
              );
            } on SqliteException catch (error) {
              // The rows can stay: damage among the notices must not close a
              // store whose servers can be read.
              if (error.resultCode != SqlError.SQLITE_CORRUPT) rethrow;
            }
          }
        }),
  );

  /// The read order `override_provider_rules` stood for, as positions: with the
  /// user's groups first they lead, the default one ahead of the rest, and the
  /// providers follow by their own order; otherwise the providers lead.
  Future<void> _numberGroupsByOverrideSwitch() => customStatement(
    'UPDATE rule_groups SET position = ('
    'SELECT numbered.place FROM ('
    'SELECT g.id AS id, ROW_NUMBER() OVER (ORDER BY '
    'CASE WHEN g.provider_id IS NULL THEN '
    '(SELECT override_provider_rules FROM app_settings) * -1 + 1 '
    'ELSE (SELECT override_provider_rules FROM app_settings) END, '
    'g.is_default DESC, COALESCE(p.sort_index, 0), g.id) - 1 AS place '
    'FROM rule_groups g LEFT JOIN providers p ON p.id = g.provider_id'
    ') AS numbered WHERE numbered.id = rule_groups.id)',
  );

  static const _standardPresets = {
    '1.1.1.1': StandardDns.cloudflare,
    '9.9.9.9': StandardDns.quad9,
    '94.140.14.14': StandardDns.adguard,
    '8.8.8.8': StandardDns.google,
  };

  /// What Standard shows for the resolvers a database already holds: a consent
  /// to the provider's own, else the preset the one address is, else Custom.
  Future<void> _chooseStandardDns() async {
    final row =
        await customSelect(
          'SELECT allow_provider_dns_settings AS allowed, '
          'dns_servers AS servers FROM app_settings',
        ).getSingleOrNull();
    if (row == null) return;

    final StandardDns choice;
    if (row.read<bool>('allowed')) {
      choice = StandardDns.provider;
    } else {
      final stored = row.readNullable<String>('servers');
      final addresses = _decodedAddresses(stored);
      if (addresses.isEmpty) {
        choice = StandardDns.automatic;
      } else if (addresses.length == 1 &&
          _standardPresets.containsKey(addresses.single)) {
        choice = _standardPresets[addresses.single]!;
      } else {
        choice = StandardDns.custom;
      }
    }
    await customStatement('UPDATE app_settings SET standard_dns = ?', [
      choice.name,
    ]);
  }

  List<String> _decodedAddresses(String? stored) {
    if (stored == null) return const [];
    try {
      final decoded = jsonDecode(stored);
      if (decoded is List) return [for (final item in decoded) '$item'.trim()];
    } on FormatException {
      return const [];
    }
    return const [];
  }

  /// Writes each profile a v25 to v30 database parked into its group, as the
  /// repository writes a delivered one: the group's own columns and its profile
  /// rules are replaced by the parked content, and the rules of a per-app list
  /// only when the parked text carries one. The text is `{name, geoipUrl,
  /// geositeUrl, domainStrategy, dnsServers, dnsDirectServers,
  /// droppedEntryCount, rules, appRules?}`, each rule `{kind, value, outcome}`.
  /// It is read here, not through a content class, so a later change to that
  /// class cannot change what this step reads. Text that is not that object is
  /// dropped with the column.
  Future<void> _applyParkedProfiles() async {
    final parkedRows =
        await customSelect(
          'SELECT id, pending_profile FROM rule_groups '
          'WHERE pending_profile IS NOT NULL',
        ).get();

    for (final row in parkedRows) {
      final groupId = row.read<int>('id');
      final parked = _parkedProfile(row.read<String>('pending_profile'));
      if (parked == null) continue;

      await transaction(() async {
        await customStatement(
          'UPDATE rule_groups SET name = ?, geoip_url = ?, geosite_url = ?, '
          'domain_strategy = ?, dns_servers = ?, dns_direct_servers = ?, '
          'dropped_entry_count = ? WHERE id = ?',
          [
            parked.name,
            parked.geoipUrl,
            parked.geositeUrl,
            parked.domainStrategy,
            parked.dnsServers,
            parked.dnsDirectServers,
            parked.droppedEntryCount,
            groupId,
          ],
        );
        await customStatement(
          'DELETE FROM rules WHERE group_id = ? AND from_app_list = 0',
          [groupId],
        );
        await _insertParkedRules(groupId, parked.rules, 0, fromAppList: false);
        if (parked.appRules case final listed?) {
          await customStatement(
            'DELETE FROM rules WHERE group_id = ? AND from_app_list = 1',
            [groupId],
          );
          await _insertParkedRules(
            groupId,
            listed,
            _appListSortOffset,
            fromAppList: true,
          );
        }
      });
    }
  }

  Future<void> _insertParkedRules(
    int groupId,
    List<Map<String, String>> listed,
    int firstSortIndex, {
    required bool fromAppList,
  }) async {
    for (final (index, rule) in listed.indexed) {
      await customStatement(
        'INSERT INTO rules (group_id, kind, value, outcome, sort_index, '
        'from_app_list) VALUES (?, ?, ?, ?, ?, ?)',
        [
          groupId,
          rule['kind'],
          rule['value'],
          rule['outcome'],
          firstSortIndex + index,
          fromAppList ? 1 : 0,
        ],
      );
    }
  }

  _ParkedProfile? _parkedProfile(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      final count = decoded['droppedEntryCount'];
      final profileRules = _parkedRules(decoded['rules']);
      if (count is! int || profileRules == null) return null;
      final listedApps = decoded['appRules'];
      final appRules = listedApps == null ? null : _parkedRules(listedApps);
      if (listedApps != null && appRules == null) return null;

      String? optional(String key) {
        final value = decoded[key];
        if (value != null && value is! String) throw const FormatException();
        return value as String?;
      }

      return _ParkedProfile(
        name: optional('name'),
        geoipUrl: optional('geoipUrl'),
        geositeUrl: optional('geositeUrl'),
        domainStrategy: optional('domainStrategy'),
        dnsServers: optional('dnsServers'),
        dnsDirectServers: optional('dnsDirectServers'),
        droppedEntryCount: count,
        rules: profileRules,
        appRules: appRules,
      );
    } on FormatException {
      return null;
    }
  }

  List<Map<String, String>>? _parkedRules(Object? listed) {
    if (listed is! List) return null;
    final kinds = {for (final kind in RuleKind.values) kind.name};
    final outcomes = {
      for (final outcome in RuleOutcome.values)
        if (outcome != RuleOutcome.route) outcome.name,
    };
    final parsed = <Map<String, String>>[];
    for (final entry in listed) {
      if (entry is! Map<String, dynamic>) return null;
      final kind = entry['kind'];
      final outcome = entry['outcome'];
      final value = entry['value'];
      if (!kinds.contains(kind) ||
          !outcomes.contains(outcome) ||
          value is! String) {
        return null;
      }
      parsed.add({
        'kind': kind as String,
        'value': value,
        'outcome': outcome as String,
      });
    }
    return parsed;
  }

  Future<bool> _hasColumn(String table, String column) async {
    final rows =
        await customSelect(
          'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
          variables: [Variable<String>(table), Variable<String>(column)],
        ).get();
    return rows.isNotEmpty;
  }

  /// `CREATE TABLE` and the version bump after it are not one write, so a run
  /// killed between them leaves the table in place at the older version, and
  /// sqlite refuses the second attempt. The end state is the same either way.
  Future<void> _createTableOnce(
    Migrator migrator,
    TableInfo<Table, Object?> table,
  ) async {
    final existing =
        await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
          variables: [Variable<String>(table.actualTableName)],
        ).get();
    if (existing.isEmpty) await migrator.createTable(table);
  }

  /// `ALTER TABLE ... ADD COLUMN` and the version bump after it are not one
  /// write on every build, so a run killed between them leaves the column in
  /// place at the older version — and sqlite refuses the second attempt. The
  /// end state is the same either way.
  Future<void> _addColumnOnce(
    Migrator migrator,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    if (!await _hasColumn(table.actualTableName, column.name)) {
      await migrator.addColumn(table, column);
    }
  }

  /// [_addColumnOnce] for an index, which `createIndex` refuses to make twice.
  Future<void> _createIndexOnce(Migrator migrator, Index index) async {
    final existing =
        await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
          variables: [Variable<String>(index.entityName)],
        ).get();
    if (existing.isEmpty) await migrator.createIndex(index);
  }

  /// [_addColumnOnce] for a drop: a run killed after it leaves the column gone
  /// at the older version, and sqlite refuses to drop it again.
  Future<void> _dropColumnOnce(
    Migrator migrator,
    TableInfo<Table, Object?> table,
    GeneratedColumn<Object> column,
  ) async {
    if (await _hasColumn(table.actualTableName, column.name)) {
      await migrator.dropColumn(table, column.name);
    }
  }

  /// Moves the one announcement each subscription held into `notices`, with
  /// what the user had done with it, then drops the columns that held it. The
  /// notice counts as already pushed and every expiry as already judged, so the
  /// upgrade posts nothing. Read from the columns while they are there: a run
  /// killed after the drop has nothing left to carry.
  Future<void> _carryAnnouncements(Migrator migrator) async {
    if (await _hasColumn('subscriptions', 'announce')) {
      const now = "CAST(strftime('%s', 'now') AS INTEGER)";
      await customStatement(
        'INSERT OR IGNORE INTO notices (kind, provider_id, body, dedupe_key, '
        'arrived_at, read_at, dismissed_at, pushed_at) '
        "SELECT 'announcement', provider_id, announce, announce, "
        'COALESCE(announce_received_at, last_success_at, $now), '
        "CASE WHEN announce_reading IN ('read', 'dismissed') THEN $now END, "
        "CASE WHEN announce_reading = 'dismissed' THEN $now END, "
        'COALESCE(announce_received_at, last_success_at, $now) '
        'FROM subscriptions WHERE announce IS NOT NULL',
      );
      await customStatement(
        'UPDATE subscriptions SET expires_at_seen_at = $now',
      );
    }
    final subscriptionsAtV43 = Schema43(database: this).subscriptions;
    for (final column in [
      subscriptionsAtV43.announce,
      subscriptionsAtV43.announceReceivedAt,
      subscriptionsAtV43.announceReading,
    ]) {
      await _dropColumnOnce(migrator, subscriptionsAtV43, column);
    }
  }

  /// The default group of a v5 database, with the addresses it began with then.
  /// Raw SQL rather than a companion, for the same reason the upgrade steps
  /// name a schema: a companion always spells the latest version's columns,
  /// which the v5 database being migrated does not have yet.
  Future<void> _seedUserRuleGroup() => customStatement(
    'INSERT INTO rule_groups (geoip_url, geosite_url) VALUES (?, ?)',
    [_seededGeoipUrl, _seededGeositeUrl],
  );

  /// The default group's seeded text becomes blank, which always means the app's
  /// own files, or it would read as addresses the user typed. Each address is
  /// judged alone: the user can have replaced one of the two.
  Future<void> _blankSeededGeoAddresses() async {
    for (final (column, seeded) in [
      ('geoip_url', _seededGeoipUrl),
      ('geosite_url', _seededGeositeUrl),
    ]) {
      await customStatement(
        'UPDATE rule_groups SET $column = NULL '
        'WHERE is_default = 1 AND trim($column) = ?',
        [seeded],
      );
    }
  }

  /// Standard wrote a country as `geoip:ru` beside `geosite:ru`, a category the
  /// app's own file does not have. Each such pair of the default group gets what
  /// [countrySiteRules] says instead, in the list it is in. A rule whose file has
  /// the category stays, and so does one whose file of the user's own was not
  /// read. A name the user already typed stays theirs alone, in whichever list,
  /// and the empty category goes.
  Future<void> _nameCountrySitesByWhatExists() async {
    final stored =
        await customSelect(
          'SELECT s.id, s.group_id, s.kind, s.value, s.outcome, '
          "trim(coalesce(g.geosite_url, '')) IN ('', ?) AS reads_own_file, "
          's.geo_tag_present FROM "rules" s '
          'JOIN rule_groups g ON g.id = s.group_id '
          "WHERE g.is_default = 1 AND s.kind IN ('geoip', 'geosite', 'domain') "
          'ORDER BY s.sort_index, s.id',
          variables: [Variable<String>(builtInGeosite.url)],
        ).get();
    String keyOf(QueryRow rule) => matcherKey(
      RuleKind.values.byName(rule.read<String>('kind')),
      rule.read<String>('value'),
    );
    final typed = {for (final rule in stored) keyOf(rule)};
    final filed = {
      for (final rule in stored) (rule.read<String>('outcome'), keyOf(rule)),
    };

    for (final rule in stored) {
      final code = rule.read<String>('value').trim().toLowerCase();
      final outcome = rule.read<String>('outcome');
      final names = countrySiteRules[code];
      final categoryPresent = rule.readNullable<bool>('geo_tag_present');
      final fileLacksCategory =
          categoryPresent == false ||
          categoryPresent == null &&
              rule.read<bool>('reads_own_file') &&
              !builtInGeosite.codes.contains(code);
      if (rule.read<String>('kind') != RuleKind.geosite.name ||
          outcome == RuleOutcome.route.name ||
          names == null ||
          names.contains((RuleKind.geosite, code)) ||
          !fileLacksCategory ||
          !filed.contains((outcome, matcherKey(RuleKind.geoip, code)))) {
        continue;
      }

      final groupId = rule.read<int>('group_id');
      await customStatement('DELETE FROM "rules" WHERE id = ?', [
        rule.read<int>('id'),
      ]);
      for (final (kind, value) in names) {
        final key = matcherKey(kind, value);
        if (typed.contains(key) || !filed.add((outcome, key))) continue;
        await customStatement(
          'INSERT INTO "rules" (group_id, kind, value, outcome, sort_index) '
          'SELECT ?, ?, ?, ?, coalesce(max(sort_index), -1) + 1 '
          'FROM "rules" WHERE group_id = ?',
          [groupId, kind.name, value, outcome, groupId],
        );
      }
    }
  }

  /// A row at an address of the app's own files can be of a user who typed it,
  /// and names a cut where the whole release belongs from v52 on.
  Future<void> _forgetGeoFilesAtBuiltInAddresses() async {
    for (final file in builtInGeoFiles) {
      await customStatement(
        'DELETE FROM geo_tags WHERE source_id IN '
        '(SELECT id FROM geo_sources WHERE url = ?)',
        [file.url],
      );
      await customStatement('DELETE FROM geo_sources WHERE url = ?', [
        file.url,
      ]);
    }
  }
}

/// The addresses of the app's own geo files that the default group held as text
/// up to v51. They are history and stay as they are.
const _seededGeoipUrl =
    'https://github.com/v2fly/geoip/releases/download/202607050337/geoip.dat';
const _seededGeositeUrl =
    'https://github.com/v2fly/domain-list-community/releases/download/20260711103457/dlc.dat';

const _configRowsNotification = 'glitch:config-rows';
const _unknownConfigRows = TableUpdate(
  _configRowsNotification,
  kind: UpdateKind.update,
);

bool _isConfigHint(TableUpdate update) =>
    update.table == _configRowsNotification;

typedef AppendedServers = ({int after, int through});

/// In-process notification payload, using a name outside the SQL schema.
/// Each write sends its own, through [AppDatabase.writeConfigRows].
final class ConfigRowsChanged extends TableUpdate {
  ConfigRowsChanged({
    this.providerIds = const [],
    this.serverIds = const [],
    this.appended = const [],
    this.pingWrite,
  }) : super(_configRowsNotification);

  final List<int> providerIds;
  final List<int> serverIds;
  final List<AppendedServers> appended;
  final int? pingWrite;

  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => identityHashCode(this);
}

QueryExecutor openEncryptedDatabase({
  AppFolders folders = const AppFolders(),
  @visibleForTesting KeyProtection? keyProtection,
}) {
  return LazyDatabase(() async {
    final directory = await folders.supportDirectory();
    final file = File(p.join(directory.path, 'glitch.db'));
    // A portable copy's database has no key, so anyone with the drive can read it.
    final portable = folders.portableDataDirectory != null;

    StoreLock? lock;
    try {
      lock = StoreLock(file);
    } on SqliteException catch (error) {
      if (error.resultCode == SqlError.SQLITE_BUSY) {
        if (portable) rethrow;
        throw const DatabaseKeyUnavailable('busy');
      }
    }
    try {
      final databaseKey = DatabaseKey(keyProtection ?? defaultKeyProtection());
      final key = portable ? null : await databaseKey.obtain(database: file);

      // Opened on this isolate rather than a background one: the sqlite3mc build
      // arrives as a native asset, and resolving it from a spawned isolate races
      // with the embedder's own initialisation, so the open succeeds only some of
      // the time. The workload here is a few hundred rows.
      final store = _openStore(file, key);
      final watched = store.interceptWith(
        _DamageWatch(
          (readAgain) => databaseKey.resetDamaged(
            file,
            closeStore: () async {
              try {
                await store.close();
              } finally {
                lock?.release();
              }
            },
            stillDamaged:
                (sealed) async => readAgain(
                  _openStore(
                    file,
                    portable
                        ? null
                        : await databaseKey
                            .open(sealed!)
                            .timeout(databaseKeyReadTimeout),
                  ),
                ),
          ),
        ),
      );
      return lock == null ? watched : watched.interceptWith(lock);
    } catch (_) {
      lock?.release();
      rethrow;
    }
  });
}

NativeDatabase _openStore(File file, String? key) => NativeDatabase(
  file,
  setup: key == null ? _portableDatabaseSetup() : encryptedDatabaseSetup(key),
);

/// Turns SQLite's word that the file is damaged, on opening, migrating or
/// reading, into a [DatabaseDamaged] whose reset first repeats what failed.
class _DamageWatch extends QueryInterceptor {
  _DamageWatch(this._resetFor);

  final Future<Future<bool> Function()> Function(
    Future<bool> Function(QueryExecutor store) readAgain,
  )
  _resetFor;

  /// The reset closes the store first; a read that meets it closed still
  /// answers with the damage.
  DatabaseDamaged? _beingReset;

  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      _watch(() => executor.ensureOpen(user), (_) async {});

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _watch(
    () => executor.runSelect(statement, args),
    (store) => store.runSelect(statement, args),
  );

  Future<T> _watch<T>(
    Future<T> Function() run,
    Future<void> Function(QueryExecutor store) repeat,
  ) async {
    if (_beingReset case final damaged?) throw damaged;
    try {
      return await run();
    } on Object catch (error, stackTrace) {
      final code = _damageCode(error);
      if (code == null) rethrow;
      final Future<bool> Function() reset;
      try {
        reset = await _resetFor((store) async {
          final again = AppDatabase(store);
          try {
            await store.ensureOpen(again);
            await repeat(store);
            return false;
          } on Object catch (error) {
            return _damageCode(error) == code;
          } finally {
            await again.close();
          }
        });
      } on Object {
        // Files that cannot be looked at are not offered for deletion.
        Error.throwWithStackTrace(error, stackTrace);
      }
      late final DatabaseDamaged damaged;
      damaged = DatabaseDamaged(code, () {
        _beingReset = damaged;
        return reset();
      });
      Error.throwWithStackTrace(damaged, stackTrace);
    }
  }

  /// The extended code of `SQLITE_CORRUPT` or `SQLITE_NOTADB`; null for every
  /// other error, under which the servers may still be there.
  static int? _damageCode(Object error) {
    final code = switch (error) {
      SqliteException(:final extendedResultCode) => extendedResultCode,
      DatabaseStepFailed(:final resultCode) => resultCode,
      DatabaseKeyRejected(:final resultCode) => resultCode,
      _ => null,
    };
    return switch (code) {
      final code?
          when const {
            SqlError.SQLITE_CORRUPT,
            SqlError.SQLITE_NOTADB,
          }.contains(code & 0xff) =>
        code,
      _ => null,
    };
  }
}

DatabaseSetup _portableDatabaseSetup() => (database) {
  requireCipher(database);
  database.execute('PRAGMA secure_delete = ON');
  _waitForTheOtherConnection(database);
};

DatabaseSetup encryptedDatabaseSetup(String key) => (database) {
  requireCipher(database);
  try {
    database.execute("PRAGMA key = '$key'");
  } on SqliteException catch (error) {
    throw DatabaseKeyRejected(error.extendedResultCode);
  }
  _waitForTheOtherConnection(database);
};

void _waitForTheOtherConnection(Database database) {
  // The background refresh holds a second connection to the file; a write that
  // meets the other's waits for it instead of failing with SQLITE_BUSY.
  database.execute('PRAGMA busy_timeout = 5000');
}

/// A sqlite3 without the cipher layer accepts `PRAGMA key` and ignores it, so
/// the key alone proves nothing. `PRAGMA cipher` exists only in
/// SQLite3MultipleCiphers, and sqlite answers an unrecognised pragma with no
/// rows — an empty answer is exactly what a plaintext build looks like. The
/// scheme name arrives as the only column of the only row, under itself as the
/// column name, so it is read by position.
void requireCipher(Database database) {
  final rows = database.select('PRAGMA cipher').rows;
  final scheme = rows.isEmpty || rows.first.isEmpty ? null : rows.first.first;
  if (scheme is! String || scheme.isEmpty) throw const DatabaseCipherMissing();
}

/// Where the rules made from a provider's per-app list start in a group's
/// order: `RuleRepository` holds the same number (`_appListSortOffset`), and
/// the step that applies a parked profile writes the list where it was.
const _appListSortOffset = 1000000;

class _ParkedProfile {
  const _ParkedProfile({
    required this.name,
    required this.geoipUrl,
    required this.geositeUrl,
    required this.domainStrategy,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.droppedEntryCount,
    required this.rules,
    required this.appRules,
  });

  final String? name;
  final String? geoipUrl;
  final String? geositeUrl;
  final String? domainStrategy;
  final String? dnsServers;
  final String? dnsDirectServers;
  final int droppedEntryCount;
  final List<Map<String, String>> rules;
  final List<Map<String, String>>? appRules;
}
