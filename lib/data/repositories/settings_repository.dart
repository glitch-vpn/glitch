import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../core/theme/theme_variant.dart';
import '../db/app_database.dart';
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
    this.localeCode,
    this.selection,
  });

  final AppThemeMode themeMode;
  final LightPalette lightPalette;
  final double interfaceScale;
  final EngineMode engineMode;
  final String? localeCode;
  final ServerSelection? selection;

  ThemeVariant get themeVariant => ThemeVariant.of(themeMode, lightPalette);
}

class SettingsRepository {
  SettingsRepository(this._db);

  static const minimumScale = 0.8;
  static const maximumScale = 1.6;

  final AppDatabase _db;

  Stream<AppPreferences> watch() => _row()
      .watchSingle()
      .map(_preferences)
      .transform(
        StreamTransformer<AppPreferences, AppPreferences>.fromHandlers(
          handleError:
              (error, stackTrace, sink) => sink.addError(
                reportReadFailure(error, stackTrace),
                stackTrace,
              ),
        ),
      );

  /// The stream form of this row reports a failure by erroring, and this is the
  /// same row, so it raises the typed failure rather than returning it.
  Future<ServerSelection?> readSelection() async {
    try {
      return _selection(await _row().getSingle());
    } on Object catch (error, stackTrace) {
      throw reportReadFailure(error, stackTrace);
    }
  }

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
    ),
  );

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

  SimpleSelectStatement<$AppSettingsTable, Settings> _row() =>
      _db.select(_db.appSettings)..where((s) => s.id.equals(settingsRowId));

  AppPreferences _preferences(Settings row) => AppPreferences(
    themeMode: row.themeMode,
    lightPalette: row.lightPalette,
    interfaceScale: row.interfaceScale,
    engineMode: row.engineMode,
    localeCode: row.localeCode,
    selection: _selection(row),
  );

  ServerSelection? _selection(Settings row) => switch (row) {
    Settings(selectedServerId: final id?) => SelectedServer(id),
    Settings(selectedBalancerProviderId: final id?) => SelectedBalancer(id),
    _ => null,
  };

  Future<Result<void, RepositoryFailure>> _write(
    AppSettingsCompanion values,
  ) async {
    try {
      await (_db.update(_db.appSettings)
        ..where((s) => s.id.equals(settingsRowId))).write(values);
      return const Ok(null);
    } on Object catch (error, stackTrace) {
      return Err(StoreUnavailable(reportWriteFailure(error, stackTrace)));
    }
  }
}
