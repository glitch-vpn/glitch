// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSessionMark;

import '../../core/result.dart';
import '../../core/theme/theme_variant.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../net/check_addresses.dart';
import '../sources/dns_editor_text.dart';
import '../vpn/engine_support.dart';
import '../vpn/session_routing.dart';
import 'proxy_settings.dart';
import 'repository_failure.dart';
import 'server_group.dart';
import 'server_selection.dart';
import 'table_column_widths.dart';
import 'store_failure.dart';

/// [routing] is null in a record that says nothing of it, and [mark], the core's
/// name for this very session, where none was heard or nothing needs it.
typedef ConnectedSession =
    ({
      List<int> serverIds,
      ServerSelection? selection,
      SessionProxy? proxy,
      SessionRouting? routing,
      VpnSessionMark? mark,
    });

class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.lightPalette,
    required this.interfaceScale,
    required this.engineMode,
    required this.catchAll,
    required this.shareHwid,
    this.hwid,
    required this.disableIpv6,
    required this.disableUdp,
    required this.fakeIp,
    required this.standardDns,
    required this.desktopAdvanced,
    required this.updateRoute,
    required this.backgroundWifiOnly,
    this.homeStyle = HomeStyle.button,
    this.connectionMode = ConnectionMode.vpn,
    this.proxy = const ProxySettings(),
    this.firstRunDone = false,
    this.notificationRationaleShownCount = 0,
    this.notificationRationaleDeclined = false,
    this.appUpdateChecks = true,
    this.testVersions,
    this.announcementsEnabled = true,
    this.startWithSystem = false,
    this.connectOnLaunch = false,
    this.lastAppUpdateCheckAt,
    this.appUpdateShownVersion,
    this.connectLook,
    this.reduceMotion,
    this.localeCode,
    this.selection,
    this.xrayBalancerStrategy,
    this.mihomoBalancerStrategy,
    this.tlsFingerprint,
    this.updateProxy,
    this.updateServer,
    this.checkAddresses = defaultCheckAddresses,
    this.probeAddress,
  });

  final AppThemeMode themeMode;
  final LightPalette lightPalette;
  final double interfaceScale;
  final bool? reduceMotion;
  final HomeStyle homeStyle;

  /// What a connect starts.
  final ConnectionMode connectionMode;

  SessionProxy? get sessionProxy =>
      connectionMode == ConnectionMode.vpn
          ? null
          : SessionProxy(mode: connectionMode, port: proxy.port);

  /// What the proxy modes listen with.
  final ProxySettings proxy;

  /// The first-run stepper was finished or skipped.
  final bool firstRunDone;

  /// How many times the notifications' rationale was shown.
  final int notificationRationaleShownCount;

  /// «Don't ask again» on the notifications' rationale.
  final bool notificationRationaleDeclined;

  /// The daily check of the app's release, and its notice (Settings ›
  /// Notifications › App updates).
  final bool appUpdateChecks;

  /// Whether the check offers pre-releases; null follows the version that runs.
  final bool? testVersions;

  /// Settings › Notifications › Announcements › All providers.
  final bool announcementsEnabled;

  /// Start automatically. Off until the user turns it on.
  final bool startWithSystem;

  /// Connect on launch. Off until the user turns it on.
  final bool connectOnLaunch;

  /// When the release was last reached; null before the first time.
  final DateTime? lastAppUpdateCheckAt;

  /// The version whose window has been shown.
  final String? appUpdateShownVersion;

  /// Null leaves the platform's default look.
  final ConnectLookChoice? connectLook;
  final EngineMode engineMode;
  final CatchAll catchAll;
  final bool shareHwid;

  /// Null until the first read of [SettingsRepository.hwid] makes one.
  final String? hwid;
  final bool disableIpv6;
  final bool disableUdp;
  final bool fakeIp;
  final StandardDns standardDns;
  final bool desktopAdvanced;
  final UpdateRouteChoice updateRoute;
  final bool backgroundWifiOnly;
  final String? localeCode;
  final ServerSelection? selection;

  final String? xrayBalancerStrategy;
  final String? mihomoBalancerStrategy;

  /// Null leaves each server's own fingerprint.
  final String? tlsFingerprint;

  /// The address [updateRoute] `proxy` dials; kept while another choice stands.
  final String? updateProxy;

  /// What [updateRoute] `server` goes through, and null under every other
  /// choice. The writers that take the server away move the choice in the same
  /// transaction, so a reader never sees `server` without it.
  final ServerSelection? updateServer;

  /// What a diagnostics run requests through each server under test; empty when
  /// the user removed every address.
  final List<String> checkAddresses;

  /// The user's own address for the core's probes; null is [defaultProbeAddress].
  final String? probeAddress;

  /// What the core's liveness probe, a balancer's health check and every ping
  /// request through a server.
  String get effectiveProbeAddress => probeAddress ?? defaultProbeAddress;

  ThemeVariant get themeVariant => ThemeVariant.of(themeMode, lightPalette);
}

class SettingsRepository {
  SettingsRepository(this._db, {bool television = false})
    : _television = television;

  static const minimumScale = 0.75;
  static const maximumScale = 1.5;

  final AppDatabase _db;

  /// A television offers the VPN alone, whatever mode its store holds.
  final bool _television;

  Stream<AppPreferences> watch() =>
      _row().watchSingle().map(_preferences).reportingReadFailures();

  /// A one-shot read of the same row [watch] streams, for a caller that needs
  /// the current preferences once — a connect assembling its settings — rather
  /// than a subscription. Raises the typed failure the stream reports by
  /// erroring.
  Future<AppPreferences> read() =>
      guardedRead(() async => _preferences(await _row().getSingle()));

  Stream<bool> watchFavouritesFolded() =>
      _row()
          .watchSingle()
          .map((row) => row.favouritesFolded)
          .distinct()
          .reportingReadFailures();

  Future<bool> readFavouritesFolded() =>
      guardedRead(() async => (await _row().getSingle()).favouritesFolded);

  Future<Result<void, RepositoryFailure>> setFavouritesFolded(bool folded) =>
      _write(AppSettingsCompanion(favouritesFolded: Value(folded)));

  Stream<TableColumnWidths> watchTableColumnWidths(StoredTable table) =>
      _row()
          .watchSingle()
          .map((row) => _tableColumnWidths(row, table))
          .distinct()
          .reportingReadFailures();

  Future<TableColumnWidths> readTableColumnWidths(StoredTable table) =>
      guardedRead(
        () async => _tableColumnWidths(await _row().getSingle(), table),
      );

  /// An empty set returns every column of [table] to its default.
  Future<Result<void, RepositoryFailure>> setTableColumnWidths(
    StoredTable table,
    TableColumnWidths widths,
  ) => _write(switch (table) {
    StoredTable.servers => AppSettingsCompanion(
      serversTableColumnWidths: Value(widths.encode()),
    ),
    StoredTable.inspector => AppSettingsCompanion(
      inspectorColumnWidths: Value(widths.encode()),
    ),
  });

  TableColumnWidths _tableColumnWidths(Settings row, StoredTable table) =>
      TableColumnWidths.decode(switch (table) {
        StoredTable.servers => row.serversTableColumnWidths,
        StoredTable.inspector => row.inspectorColumnWidths,
      }, table);

  Future<ServerSelection?> readSelection() =>
      guardedRead(() async => _selection(await _row().getSingle()));

  Future<ConnectedSession?> readConnectedSession() => guardedRead(() async {
    final row = await _row().getSingle();
    return _connectedSession(row.connectedServerIds, row.connectedProxy);
  });

  Future<List<int>?> readConnectedServerIds() async =>
      (await readConnectedSession())?.serverIds;

  Future<SessionProxy?> readConnectedProxy() async =>
      (await readConnectedSession())?.proxy;

  /// Writes the running session's servers, choice, proxy, routing and mark
  /// together.
  Future<Result<void, RepositoryFailure>> setConnectedServerIds(
    List<int>? serverIds, {
    ServerSelection? selection,
    SessionProxy? proxy,
    SessionRouting? routing,
    VpnSessionMark? mark,
  }) => _write(
    AppSettingsCompanion(
      connectedServerIds: Value(
        serverIds == null
            ? null
            : jsonEncode({
              'servers': serverIds,
              'selection': switch (selection) {
                SelectedServer(:final serverId, :final pickedFromFavourites) =>
                  {'server': serverId, 'fromFavourites': pickedFromFavourites},
                SelectedBalancer(group: ProviderGroupKey(:final providerId)) =>
                  {'provider': providerId},
                SelectedBalancer(group: FavouritesGroupKey()) => {
                  'favourites': true,
                },
                SelectedAllProviders() => {'allProviders': true},
                null => null,
              },
              if (routing != null) 'routing': routing.toJson(),
              if (mark != null) 'mark': mark.value,
            }),
      ),
      connectedProxy: Value(serverIds == null ? null : proxy?.encode()),
    ),
  );

  /// The first choice of a proxy mode mints the login and the password, in the
  /// same transaction, so a reader never sees a proxy mode without them.
  Future<Result<void, RepositoryFailure>> setConnectionMode(
    ConnectionMode mode,
  ) => guardedWrite(() async {
    await _db.transaction(() async {
      final row = await _row().getSingle();
      final mint =
          mode != ConnectionMode.vpn &&
          !storedProxyCredentials(
            row.proxyLogin?.trim(),
            row.proxyPassword?.trim(),
          );
      await (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(
        AppSettingsCompanion(
          connectionMode: Value(mode),
          proxyLogin: mint ? Value(mintProxyLogin()) : const Value.absent(),
          proxyPassword:
              mint ? Value(mintProxyPassword()) : const Value.absent(),
        ),
      );
    });
    return const Ok(null);
  });

  /// A proxy start with Auth on and no login the app knows mints one and stores
  /// it before anything is asked of the core. A store that refuses is [Err].
  Future<Result<ProxySettings, RepositoryFailure>> ensureProxyCredentials() =>
      guardedWrite(() async {
        final settings = await _db.transaction(() async {
          final row = await _row().getSingle();
          if (storedProxyCredentials(
            row.proxyLogin?.trim(),
            row.proxyPassword?.trim(),
          )) {
            return _proxyOf(row);
          }
          final login = mintProxyLogin();
          final password = mintProxyPassword();
          await (_db.update(_db.appSettings)
            ..where((s) => s.id.equals(settingsRowId))).write(
            AppSettingsCompanion(
              proxyLogin: Value(login),
              proxyPassword: Value(password),
            ),
          );
          return _proxyOf(await _row().getSingle());
        });
        return Ok(settings);
      });

  /// Throws [ArgumentError] for a port [isValidProxyPort] refuses: the field
  /// checks before it writes.
  Future<Result<void, RepositoryFailure>> setProxyPort(int port) {
    if (!isValidProxyPort(port)) {
      throw ArgumentError.value(port, 'port', 'not a port to listen on');
    }
    return _write(AppSettingsCompanion(proxyPort: Value(port)));
  }

  Future<Result<void, RepositoryFailure>> setProxyAuth(bool auth) =>
      _write(AppSettingsCompanion(proxyAuth: Value(auth)));

  /// Stores what is given, trimmed, and leaves the stored other half as it is,
  /// or mints it where none is stored. Throws [ArgumentError] for a login or a
  /// password that [isValidProxyCredential] refuses, the
  /// empty ones included: the fields check before they write.
  Future<Result<void, RepositoryFailure>> setProxyCredentials({
    String? login,
    String? password,
  }) {
    final trimmedLogin = login?.trim();
    final trimmedPassword = password?.trim();
    // The values stay out of the message: an error is logged and reported.
    if (trimmedLogin != null && !isValidProxyCredential(trimmedLogin)) {
      throw ArgumentError('not a proxy login', 'login');
    }
    if (trimmedPassword != null && !isValidProxyCredential(trimmedPassword)) {
      throw ArgumentError('not a proxy password', 'password');
    }
    return guardedWrite(() async {
      await _db.transaction(() async {
        final stored = _proxyOf(await _row().getSingle()).credentials;
        await (_db.update(_db.appSettings)
          ..where((s) => s.id.equals(settingsRowId))).write(
          AppSettingsCompanion(
            proxyLogin: Value(
              trimmedLogin ?? stored?.login ?? mintProxyLogin(),
            ),
            proxyPassword: Value(
              trimmedPassword ?? stored?.password ?? mintProxyPassword(),
            ),
          ),
        );
      });
      return const Ok(null);
    });
  }

  /// A start with the device that does not connect does nothing anybody can
  /// see, so Start automatically turns Connect on launch on with it.
  Future<Result<void, RepositoryFailure>> setStartWithSystem(bool enabled) =>
      _write(
        AppSettingsCompanion(
          startWithSystem: Value(enabled),
          connectOnLaunch: enabled ? const Value(true) : const Value.absent(),
        ),
      );

  /// Turning Connect on launch off turns Start automatically off too. Windows
  /// has its own launch at sign-in, which this leaves alone.
  Future<Result<void, RepositoryFailure>> setConnectOnLaunch(bool enabled) =>
      _write(
        AppSettingsCompanion(
          connectOnLaunch: Value(enabled),
          startWithSystem: enabled ? const Value.absent() : const Value(false),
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
        SelectedBalancer(group: ProviderGroupKey(:final providerId)) =>
          providerId,
        _ => null,
      }),
      selectedFavourites: Value(switch (selection) {
        SelectedBalancer(group: FavouritesGroupKey()) => true,
        _ => false,
      }),
      selectedServerFromFavourites: Value(switch (selection) {
        SelectedServer(:final pickedFromFavourites) => pickedFromFavourites,
        _ => false,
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

  /// Stored as given, with no check of the name: the engine that carries the
  /// connect decides whether it lists it.
  Future<Result<void, RepositoryFailure>> setTlsFingerprint(
    String? fingerprint,
  ) => _write(AppSettingsCompanion(tlsFingerprint: Value(fingerprint)));

  /// [proxy] is stored as given: the interface checks the address before it
  /// writes it, and a stored one that no longer reads dials nothing. An empty
  /// one clears the stored address, and null leaves it as it was. The server of
  /// a [setUpdateServer] choice is dropped: only that call writes `server`.
  ///
  /// Throws [ArgumentError] for `server`, which only [setUpdateServer] stores: a
  /// `server` with no selection to go through is not a state to write.
  Future<Result<void, RepositoryFailure>> setUpdateRoute(
    UpdateRouteChoice choice, {
    String? proxy,
  }) {
    if (choice == UpdateRouteChoice.server) {
      throw ArgumentError.value(choice, 'choice', 'use setUpdateServer');
    }
    return _write(
      AppSettingsCompanion(
        updateRoute: Value(choice),
        updateProxy:
            proxy == null
                ? const Value.absent()
                : Value(proxy.isEmpty ? null : proxy),
        updateServerId: const Value(null),
        updateBalancerProviderId: const Value(null),
        updateAllProviders: const Value(false),
        updateServerProviderId: const Value(null),
      ),
    );
  }

  /// Goes through [selection] for every download, in one write, so the choice is
  /// never stored without a server to go through. A server or a provider the
  /// store does not hold is refused and nothing changes.
  ///
  /// Throws [ArgumentError] for the Auto of a group that is not offered as a
  /// route (`ServerGroupKind.isOfferedAsRouteTarget`).
  Future<Result<void, RepositoryFailure>> setUpdateServer(
    ServerSelection selection,
  ) {
    if (selection case SelectedBalancer(
      :final group,
    ) when !group.isOfferedAsRouteTarget) {
      throw ArgumentError.value(
        selection,
        'selection',
        'the group is not offered as a route',
      );
    }
    return _setUpdateServer(selection);
  }

  Future<Result<void, RepositoryFailure>> _setUpdateServer(
    ServerSelection selection,
  ) => guardedWrite(
    () => _db.transaction<Result<void, RepositoryFailure>>(() async {
      int? serverProviderId;
      switch (selection) {
        case SelectedServer(:final serverId):
          final server =
              await (_db.select(_db.servers)
                ..where((s) => s.id.equals(serverId))).getSingleOrNull();
          if (server == null) return Err(ServerMissing(serverId));
          serverProviderId = server.providerId;
        case SelectedBalancer(group: ProviderGroupKey(:final providerId)):
          final provider =
              await (_db.select(_db.providers)
                ..where((p) => p.id.equals(providerId))).getSingleOrNull();
          if (provider == null) return Err(ProviderMissing(providerId));
        case SelectedAllProviders() || SelectedBalancer():
          break;
      }
      await (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(
        AppSettingsCompanion(
          updateRoute: const Value(UpdateRouteChoice.server),
          updateServerId: Value(switch (selection) {
            SelectedServer(:final serverId) => serverId,
            _ => null,
          }),
          updateBalancerProviderId: Value(switch (selection) {
            SelectedBalancer(group: ProviderGroupKey(:final providerId)) =>
              providerId,
            _ => null,
          }),
          updateAllProviders: Value(selection.choosesEveryProvider),
          updateServerProviderId: Value(serverProviderId),
        ),
      );
      return const Ok(null);
    }),
  );

  /// Null returns the list to the defaults. Throws [ArgumentError] for an
  /// address `isValidCheckAddress` refuses: the editor checks before it writes.
  Future<Result<void, RepositoryFailure>> setCheckAddresses(
    List<String>? addresses,
  ) => _write(
    AppSettingsCompanion(
      checkAddresses: Value(
        addresses == null ? null : encodeCheckAddresses(addresses),
      ),
    ),
  );

  /// Null returns the address to the default. Throws [ArgumentError] for an
  /// address `isValidCheckAddress` refuses: the editor checks before it writes.
  Future<Result<void, RepositoryFailure>> setProbeAddress(String? address) {
    final trimmed = address?.trim();
    final own = trimmed == null || trimmed.isEmpty ? null : trimmed;
    if (own != null && !isValidCheckAddress(own)) {
      throw ArgumentError.value(address, 'address', 'not a check address');
    }
    return _write(AppSettingsCompanion(probeAddress: Value(own)));
  }

  Future<Result<void, RepositoryFailure>> setBackgroundWifiOnly(bool on) =>
      _write(AppSettingsCompanion(backgroundWifiOnly: Value(on)));

  Future<Result<void, RepositoryFailure>> setThemeMode(AppThemeMode mode) =>
      _write(AppSettingsCompanion(themeMode: Value(mode)));

  /// The light theme in [palette]: one write, so it is never half in force.
  Future<Result<void, RepositoryFailure>> setLightTheme(LightPalette palette) =>
      _write(
        AppSettingsCompanion(
          themeMode: const Value(AppThemeMode.light),
          lightPalette: Value(palette),
        ),
      );

  Future<Result<void, RepositoryFailure>> setInterfaceScale(double scale) =>
      _write(
        AppSettingsCompanion(
          interfaceScale: Value(scale.clamp(minimumScale, maximumScale)),
        ),
      );

  Future<Result<void, RepositoryFailure>> setReduceMotion(bool on) =>
      _write(AppSettingsCompanion(reduceMotion: Value(on)));

  Future<Result<void, RepositoryFailure>> setHomeStyle(HomeStyle style) =>
      _write(AppSettingsCompanion(homeStyle: Value(style)));

  Future<Result<void, RepositoryFailure>> markFirstRunDone() =>
      _write(const AppSettingsCompanion(firstRunDone: Value(true)));

  /// Counted in the store rather than from a value the caller read, so two
  /// asks cannot both write the same count.
  Future<Result<void, RepositoryFailure>> countNotificationRationaleShown() =>
      guardedWrite(() async {
        await _db.customUpdate(
          'UPDATE app_settings SET notification_rationale_shown_count = '
          'notification_rationale_shown_count + 1 WHERE id = ?',
          variables: [Variable<int>(settingsRowId)],
          updates: {_db.appSettings},
        );
        return const Ok(null);
      });

  Future<Result<void, RepositoryFailure>> declineNotificationRationale() =>
      _write(
        const AppSettingsCompanion(notificationRationaleDeclined: Value(true)),
      );

  Future<Result<void, RepositoryFailure>> setAppUpdateChecks(bool enabled) =>
      _write(AppSettingsCompanion(appUpdateChecks: Value(enabled)));

  Future<Result<void, RepositoryFailure>> setTestVersions(bool enabled) =>
      _write(AppSettingsCompanion(testVersions: Value(enabled)));

  Future<Result<void, RepositoryFailure>> setAnnouncementsEnabled(bool on) =>
      _write(AppSettingsCompanion(announcementsEnabled: Value(on)));

  Future<Result<void, RepositoryFailure>> markAppUpdateChecked(DateTime at) =>
      _write(AppSettingsCompanion(lastAppUpdateCheckAt: Value(at)));

  Future<Result<void, RepositoryFailure>> markAppUpdateShown(String version) =>
      _write(AppSettingsCompanion(appUpdateShownVersion: Value(version)));

  Future<Result<void, RepositoryFailure>> setConnectLook(
    ConnectLookChoice look,
  ) => _write(AppSettingsCompanion(connectLook: Value(look)));

  /// Advanced shows and asks the default group's resolvers, so the server chosen
  /// in Standard is put there on the way in, and one the group holds by the way
  /// out is the choice.
  Future<Result<void, RepositoryFailure>> setDesktopAdvanced(bool advanced) =>
      guardedWrite(
        () => _db.transaction<Result<void, RepositoryFailure>>(() async {
          final settings = await _row().getSingle();
          if (settings.desktopAdvanced == advanced) return const Ok(null);

          final choice = settings.standardDns;
          final isDefaultGroup = _db.ruleGroups.isDefault.equals(true);
          var kept = choice;
          if (!advanced) {
            final group =
                await (_db.select(_db.ruleGroups)
                  ..where((_) => isDefaultGroup)).getSingleOrNull();
            final servers = dnsResolvers(group?.dnsServers);
            if (servers.isNotEmpty && choice != StandardDns.custom) {
              kept = standardDnsOf(servers);
            }
          } else if (choice != StandardDns.custom) {
            final address = standardDnsPresets[choice];
            await (_db.update(_db.ruleGroups)
              ..where((_) => isDefaultGroup)).write(
              RuleGroupsCompanion(
                dnsServers: Value(
                  address == null ? null : encodeDnsResolvers(address),
                ),
              ),
            );
          }
          await (_db.update(_db.appSettings)
            ..where((s) => s.id.equals(settingsRowId))).write(
            AppSettingsCompanion(
              desktopAdvanced: Value(advanced),
              standardDns: Value(kept),
            ),
          );
          return const Ok(null);
        }),
      );

  /// Null follows the device locale — the app applies whatever slang resolves
  /// from the platform — so it is stored as null rather than a sentinel code.
  Future<Result<void, RepositoryFailure>> setLocaleCode(String? code) =>
      _write(AppSettingsCompanion(localeCode: Value(code)));

  Future<Result<void, RepositoryFailure>> setCatchAll(CatchAll catchAll) =>
      _write(AppSettingsCompanion(catchAll: Value(catchAll)));

  Future<Result<void, RepositoryFailure>> setShareHwid(bool share) =>
      _write(AppSettingsCompanion(shareHwid: Value(share)));

  Future<Result<void, RepositoryFailure>> setDisableIpv6(bool disable) =>
      _write(AppSettingsCompanion(disableIpv6: Value(disable)));

  Future<Result<void, RepositoryFailure>> setDisableUdp(bool disable) =>
      _write(AppSettingsCompanion(disableUdp: Value(disable)));

  Future<Result<void, RepositoryFailure>> setFakeIp(bool enabled) =>
      _write(AppSettingsCompanion(fakeIp: Value(enabled)));

  /// Where Standard takes its resolvers from. Custom's addresses are the default
  /// group's, written through `RuleRepository.setGroupDnsServers`.
  Future<Result<void, RepositoryFailure>> setStandardDns(StandardDns choice) =>
      _write(AppSettingsCompanion(standardDns: Value(choice)));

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

  /// System proxy is a Windows setting. Anywhere else the stored value is the
  /// proxy mode, and its login applies.
  ConnectionMode _connectionModeOnThisDevice(ConnectionMode stored) {
    if (_television) return ConnectionMode.vpn;
    return stored == ConnectionMode.systemProxy &&
            defaultTargetPlatform != TargetPlatform.windows
        ? ConnectionMode.proxy
        : stored;
  }

  ProxySettings _proxyOf(Settings row) => ProxySettings(
    port: row.proxyPort,
    auth: row.proxyAuth,
    login: row.proxyLogin,
    password: row.proxyPassword,
  );

  SimpleSelectStatement<$AppSettingsTable, Settings> _row() =>
      _db.select(_db.appSettings)..where((s) => s.id.equals(settingsRowId));

  AppPreferences _preferences(Settings row) {
    return AppPreferences(
      themeMode: row.themeMode,
      lightPalette: row.lightPalette,
      interfaceScale: row.interfaceScale,
      reduceMotion: row.reduceMotion,
      homeStyle: row.homeStyle,
      connectionMode: _connectionModeOnThisDevice(row.connectionMode),
      proxy: _proxyOf(row),
      firstRunDone: row.firstRunDone,
      notificationRationaleShownCount: row.notificationRationaleShownCount,
      notificationRationaleDeclined: row.notificationRationaleDeclined,
      appUpdateChecks: row.appUpdateChecks,
      testVersions: row.testVersions,
      announcementsEnabled: row.announcementsEnabled,
      startWithSystem: row.startWithSystem,
      connectOnLaunch: row.connectOnLaunch,
      lastAppUpdateCheckAt: row.lastAppUpdateCheckAt,
      appUpdateShownVersion: row.appUpdateShownVersion,
      connectLook: row.connectLook,
      engineMode: row.engineMode,
      catchAll: row.catchAll,
      shareHwid: row.shareHwid,
      hwid: row.hwid,
      disableIpv6: row.disableIpv6,
      disableUdp: row.disableUdp,
      fakeIp: row.fakeIp,
      standardDns: row.standardDns,
      desktopAdvanced: row.desktopAdvanced,
      localeCode: row.localeCode,
      selection: _selection(row),
      xrayBalancerStrategy: row.xrayBalancerStrategy,
      mihomoBalancerStrategy: row.mihomoBalancerStrategy,
      tlsFingerprint: row.tlsFingerprint,
      updateRoute: row.updateRoute,
      updateProxy: row.updateProxy,
      updateServer:
          row.updateRoute == UpdateRouteChoice.server
              ? updateSelectionOf(row)
              : null,
      backgroundWifiOnly: row.backgroundWifiOnly,
      checkAddresses: decodeCheckAddresses(row.checkAddresses),
      probeAddress: decodeProbeAddress(row.probeAddress),
    );
  }

  ConnectedSession? _connectedSession(String? stored, String? proxy) {
    if (stored == null) return null;

    try {
      final decoded = jsonDecode(stored);
      final servers = decoded is Map ? decoded['servers'] : decoded;
      if (servers is! List || !servers.every((id) => id is int)) return null;

      final selection = switch (decoded) {
        {
          'selection': {
            'server': final int id,
            'fromFavourites': final bool favourite,
          },
        } =>
          SelectedServer(
            id,
            pickedFrom: favourite ? GroupKey.favourites : null,
          ),
        {'selection': {'provider': final int id}} =>
          SelectedBalancer.ofProvider(id),
        {'selection': {'favourites': true}} => const SelectedBalancer(
          GroupKey.favourites,
        ),
        {'selection': {'allProviders': true}} => const SelectedAllProviders(),
        // Older records only identify a single running node when the pool has
        // one member. A pool's origin cannot be recovered from its members.
        [final int id] => SelectedServer(id),
        _ => null,
      };
      return (
        serverIds: servers.cast<int>(),
        selection: selection,
        proxy: SessionProxy.decode(proxy),
        routing:
            decoded is Map ? SessionRouting.fromJson(decoded['routing']) : null,
        mark: switch (decoded) {
          {'mark': final String mark} => VpnSessionMark(mark),
          _ => null,
        },
      );
    } on FormatException {
      return null;
    }
  }

  ServerSelection? _selection(Settings row) => switch (row) {
    Settings(selectedServerId: final id?) => SelectedServer(
      id,
      pickedFrom: row.selectedServerFromFavourites ? GroupKey.favourites : null,
    ),
    Settings(selectedBalancerProviderId: final id?) =>
      SelectedBalancer.ofProvider(id),
    Settings(selectedFavourites: true) => const SelectedBalancer(
      GroupKey.favourites,
    ),
    Settings(selectedAllProviders: true) => const SelectedAllProviders(),
    _ => null,
  };

  /// What the `update_*` columns name; null when they name nothing, which under
  /// `server` is a row an earlier run left, settled at launch by
  /// `UpdateRouteResetter`.
  static ServerSelection? updateSelectionOf(Settings row) => switch (row) {
    Settings(updateServerId: final id?) => SelectedServer(id),
    Settings(updateBalancerProviderId: final id?) =>
      SelectedBalancer.ofProvider(id),
    Settings(updateAllProviders: true) => const SelectedAllProviders(),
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

/// Sixteen random bytes as hex. No dashes: a provider's own filter can refuse a
/// UUID with them.
String mintHwid() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
