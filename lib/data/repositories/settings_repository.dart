// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/theme/theme_variant.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../vpn/engine_support.dart';
import 'repository_failure.dart';
import 'server_selection.dart';
import 'store_failure.dart';

class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.lightPalette,
    required this.interfaceScale,
    required this.engineMode,
    required this.catchAll,
    required this.overrideProviderRules,
    required this.shareHwid,
    required this.disableIpv6,
    required this.disableUdp,
    required this.fakeIp,
    required this.allowProviderDnsSettings,
    required this.desktopAdvanced,
    this.localeCode,
    this.selection,
    this.dnsServers,
    this.dnsDirectServers,
    this.dnsHosts,
    this.domainStrategy,
    this.xrayBalancerStrategy,
    this.mihomoBalancerStrategy,
  });

  final AppThemeMode themeMode;
  final LightPalette lightPalette;
  final double interfaceScale;
  final EngineMode engineMode;
  final CatchAll catchAll;
  final bool overrideProviderRules;
  final bool shareHwid;
  final bool disableIpv6;
  final bool disableUdp;
  final bool fakeIp;
  final bool allowProviderDnsSettings;
  final bool desktopAdvanced;
  final String? localeCode;
  final ServerSelection? selection;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;
  final String? domainStrategy;

  final String? xrayBalancerStrategy;
  final String? mihomoBalancerStrategy;

  ThemeVariant get themeVariant => ThemeVariant.of(themeMode, lightPalette);
}

class SettingsRepository {
  SettingsRepository(this._db);

  static const minimumScale = 0.75;
  static const maximumScale = 1.5;

  final AppDatabase _db;

  Stream<AppPreferences> watch() =>
      _snapshot().watchSingle().map(_preferences).reportingReadFailures();

  /// A one-shot read of the same row [watch] streams, for a caller that needs
  /// the current preferences once — a connect assembling its settings — rather
  /// than a subscription. Raises the typed failure the stream reports by
  /// erroring.
  Future<AppPreferences> read() =>
      guardedRead(() async => _preferences(await _snapshot().getSingle()));

  Future<ServerSelection?> readSelection() =>
      guardedRead(() async => _selection(await _row().getSingle()));

  Future<List<int>?> readConnectedServerIds() => guardedRead(
    () async => _serverIds((await _row().getSingle()).connectedServerIds),
  );

  Future<Result<void, RepositoryFailure>> setConnectedServerIds(
    List<int>? serverIds,
  ) => _write(
    AppSettingsCompanion(
      connectedServerIds: Value(
        serverIds == null ? null : jsonEncode(serverIds),
      ),
    ),
  );

  Future<Result<void, RepositoryFailure>> setSelection(
    ServerSelection? selection,
  ) => _write(
    AppSettingsCompanion(
      selectedServerId: Value(switch (selection) {
        SelectedServer(:final serverId) => serverId,
        _ => null,
      }),
      selectedBalancerProviderId: Value(switch (selection) {
        SelectedBalancer(:final providerId) => providerId,
        _ => null,
      }),
      selectedAllProviders: Value(selection?.choosesEveryProvider ?? false),
    ),
  );

  Future<Result<void, RepositoryFailure>> setXrayBalancerStrategy(
    String? strategy,
  ) => _write(AppSettingsCompanion(xrayBalancerStrategy: Value(strategy)));

  Future<Result<void, RepositoryFailure>> setMihomoBalancerStrategy(
    String? strategy,
  ) => _write(AppSettingsCompanion(mihomoBalancerStrategy: Value(strategy)));

  Future<Result<void, RepositoryFailure>> setThemeMode(AppThemeMode mode) =>
      _write(AppSettingsCompanion(themeMode: Value(mode)));

  Future<Result<void, RepositoryFailure>> setLightPalette(
    LightPalette palette,
  ) => _write(AppSettingsCompanion(lightPalette: Value(palette)));

  Future<Result<void, RepositoryFailure>> setInterfaceScale(double scale) =>
      _write(
        AppSettingsCompanion(
          interfaceScale: Value(scale.clamp(minimumScale, maximumScale)),
        ),
      );

  Future<Result<void, RepositoryFailure>> setDesktopAdvanced(bool advanced) =>
      _write(AppSettingsCompanion(desktopAdvanced: Value(advanced)));

  /// Null follows the device locale — the app applies whatever slang resolves
  /// from the platform — so it is stored as null rather than a sentinel code.
  Future<Result<void, RepositoryFailure>> setLocaleCode(String? code) =>
      _write(AppSettingsCompanion(localeCode: Value(code)));

  Future<Result<void, RepositoryFailure>> setCatchAll(CatchAll catchAll) =>
      _write(AppSettingsCompanion(catchAll: Value(catchAll)));

  /// Puts the user's groups ahead of the providers' or behind them, keeping the
  /// order inside each side.
  Future<Result<void, RepositoryFailure>> setOverrideProviderRules(
    bool override,
  ) => guardedWrite(() async {
    await _db.customStatement(
      'UPDATE rule_groups SET position = ('
      'SELECT numbered.place FROM ('
      'SELECT id, ROW_NUMBER() OVER (ORDER BY '
      'CASE WHEN provider_id IS NULL THEN ? ELSE ? END, position, id) - 1 '
      'AS place FROM rule_groups) AS numbered '
      'WHERE numbered.id = rule_groups.id)',
      [override ? 0 : 1, override ? 1 : 0],
    );
    return const Ok(null);
  });

  Future<Result<void, RepositoryFailure>> setShareHwid(bool share) =>
      _write(AppSettingsCompanion(shareHwid: Value(share)));

  Future<Result<void, RepositoryFailure>> setDisableIpv6(bool disable) =>
      _write(AppSettingsCompanion(disableIpv6: Value(disable)));

  Future<Result<void, RepositoryFailure>> setDisableUdp(bool disable) =>
      _write(AppSettingsCompanion(disableUdp: Value(disable)));

  Future<Result<void, RepositoryFailure>> setDnsServers(String? json) =>
      _writeDefaultGroup(RuleGroupsCompanion(dnsServers: Value(json)));

  Future<Result<void, RepositoryFailure>> setDnsDirectServers(String? json) =>
      _writeDefaultGroup(RuleGroupsCompanion(dnsDirectServers: Value(json)));

  Future<Result<void, RepositoryFailure>> setDnsHosts(String? json) =>
      _writeDefaultGroup(RuleGroupsCompanion(dnsHosts: Value(json)));

  Future<Result<void, RepositoryFailure>> setFakeIp(bool enabled) =>
      _write(AppSettingsCompanion(fakeIp: Value(enabled)));

  Future<Result<void, RepositoryFailure>> setDomainStrategy(String? strategy) =>
      _writeDefaultGroup(RuleGroupsCompanion(domainStrategy: Value(strategy)));

  Future<Result<void, RepositoryFailure>> setAllowProviderDnsSettings(
    bool allow,
  ) => guardedWrite(() async {
    final row = await _row().getSingle();
    final next =
        allow
            ? StandardDns.provider
            : row.standardDns == StandardDns.provider
            ? StandardDns.automatic
            : row.standardDns;
    await (_db.update(_db.appSettings)..where(
      (s) => s.id.equals(settingsRowId),
    )).write(AppSettingsCompanion(standardDns: Value(next)));
    return const Ok(null);
  });

  /// Raises rather than answering with a [Result]: the identifier is always
  /// there to be read, and minting it is what the first read does with a column
  /// still null.
  ///
  /// Reading, minting and storing share a transaction: two first callers would
  /// otherwise each mint an identifier and one of them would walk away with a
  /// value the row does not hold.
  Future<String> hwid() => guardedRead(
    () => _db.transaction(() async {
      final stored = (await _row().getSingle()).hwid;
      return stored ?? await _storeMintedHwid();
    }),
  );

  /// The rotation the settings screen offers: a panel that binds a session to
  /// the identifier sees the next one start from a value nothing has met.
  /// Unlike [hwid], this is a mutation the user asks for by name, so a refusal
  /// comes back as a value the caller can show rather than as a raise.
  Future<Result<String, RepositoryFailure>> regenerateHwid() =>
      guardedWrite(() async => Ok(await _db.transaction(_storeMintedHwid)));

  /// The write is caught on its own so a store that refuses it is reported as
  /// a refused write, which is what it was.
  Future<String> _storeMintedHwid() async {
    final minted = mintHwid();
    try {
      await (_db.update(_db.appSettings)..where(
        (s) => s.id.equals(settingsRowId),
      )).write(AppSettingsCompanion(hwid: Value(minted)));
    } on Object catch (error, stackTrace) {
      throw reportWriteFailure(error, stackTrace);
    }
    return minted;
  }

  SimpleSelectStatement<$AppSettingsTable, Settings> _row() =>
      _db.select(_db.appSettings)..where((s) => s.id.equals(settingsRowId));

  /// The settings row with what the connect still reads of the default group:
  /// its DNS fields, and whether the user's groups are read ahead of the
  /// providers'.
  Selectable<_SettingsSnapshot> _snapshot() => _db
      .customSelect(
        'SELECT s.*, d.dns_servers AS default_dns_servers, '
        'd.dns_direct_servers AS default_dns_direct_servers, '
        'd.dns_hosts AS default_dns_hosts, '
        'd.domain_strategy AS default_domain_strategy, '
        'COALESCE(d.position < (SELECT MIN(position) FROM rule_groups '
        'WHERE provider_id IS NOT NULL), 0) AS user_groups_first '
        'FROM app_settings s LEFT JOIN rule_groups d ON d.is_default = 1 '
        'WHERE s.id = ?',
        variables: [const Variable<int>(settingsRowId)],
        readsFrom: {_db.appSettings, _db.ruleGroups},
      )
      .map(
        (row) => _SettingsSnapshot(
          settings: _db.appSettings.map(row.data),
          dnsServers: row.readNullable<String>('default_dns_servers'),
          dnsDirectServers: row.readNullable<String>(
            'default_dns_direct_servers',
          ),
          dnsHosts: row.readNullable<String>('default_dns_hosts'),
          domainStrategy: row.readNullable<String>('default_domain_strategy'),
          userGroupsFirst: row.read<bool>('user_groups_first'),
        ),
      );

  Future<Result<void, RepositoryFailure>> _writeDefaultGroup(
    RuleGroupsCompanion values,
  ) => guardedWrite(() async {
    await (_db.update(_db.ruleGroups)
      ..where((g) => g.isDefault.equals(true))).write(values);
    return const Ok(null);
  });

  AppPreferences _preferences(_SettingsSnapshot snapshot) {
    final row = snapshot.settings;
    return AppPreferences(
      themeMode: row.themeMode,
      lightPalette: row.lightPalette,
      interfaceScale: row.interfaceScale,
      engineMode: row.engineMode,
      catchAll: row.catchAll,
      overrideProviderRules: snapshot.userGroupsFirst,
      shareHwid: row.shareHwid,
      disableIpv6: row.disableIpv6,
      disableUdp: row.disableUdp,
      fakeIp: row.fakeIp,
      allowProviderDnsSettings: row.standardDns == StandardDns.provider,
      desktopAdvanced: row.desktopAdvanced,
      localeCode: row.localeCode,
      selection: _selection(row),
      dnsServers: snapshot.dnsServers,
      dnsDirectServers: snapshot.dnsDirectServers,
      dnsHosts: snapshot.dnsHosts,
      domainStrategy: snapshot.domainStrategy,
      xrayBalancerStrategy: row.xrayBalancerStrategy,
      mihomoBalancerStrategy: row.mihomoBalancerStrategy,
    );
  }

  /// A value that is not a list of integers reads as no record: it names no
  /// row, and the next connect writes a fresh one.
  List<int>? _serverIds(String? stored) {
    if (stored == null) return null;

    try {
      final decoded = jsonDecode(stored);
      if (decoded is List && decoded.every((id) => id is int)) {
        return decoded.cast<int>();
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  ServerSelection? _selection(Settings row) => switch (row) {
    Settings(selectedServerId: final id?) => SelectedServer(id),
    Settings(selectedBalancerProviderId: final id?) => SelectedBalancer(id),
    Settings(selectedAllProviders: true) => const SelectedAllProviders(),
    _ => null,
  };

  Future<Result<void, RepositoryFailure>> _write(AppSettingsCompanion values) =>
      guardedWrite(() async {
        await (_db.update(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).write(values);
        return const Ok(null);
      });

  /// Not validated here: a pinned engine the build lacks is answered at connect.
  Future<Result<void, RepositoryFailure>> setEngineMode(EngineMode mode) =>
      _write(AppSettingsCompanion(engineMode: Value(mode)));
}

class _SettingsSnapshot {
  const _SettingsSnapshot({
    required this.settings,
    required this.dnsServers,
    required this.dnsDirectServers,
    required this.dnsHosts,
    required this.domainStrategy,
    required this.userGroupsFirst,
  });

  final Settings settings;
  final String? dnsServers;
  final String? dnsDirectServers;
  final String? dnsHosts;
  final String? domainStrategy;
  final bool userGroupsFirst;
}

/// A UUID v4 is sixteen random bytes with the version and the variant written
/// over six of their bits, which is the whole of the format.
String mintHwid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
