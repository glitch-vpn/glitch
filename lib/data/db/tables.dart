import 'package:drift/drift.dart';

import '../../core/theme/theme_variant.dart';
import '../sources/parsed_server.dart';
import '../vpn/engine_support.dart';

enum ProviderKind { manual, subscription }

@DataClassName('ConfigProvider')
class Providers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 128)();
  TextColumn get kind => textEnum<ProviderKind>()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get deletable => boolean().withDefault(const Constant(true))();
}

@DataClassName('SavedServer')
class Servers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get providerId =>
      integer().references(Providers, #id, onDelete: KeyAction.cascade)();
  TextColumn get rawLink => text()();
  TextColumn get protocol => textEnum<ServerProtocol>()();
  TextColumn get transport => text().nullable()();
  TextColumn get name => text()();
  TextColumn get host => text()();
  IntColumn get port => integer()();
  TextColumn get countryCode => text().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get addedAt => dateTime()();
  IntColumn get lastPingMs => integer().nullable()();
  DateTimeColumn get lastPingAt => dateTime().nullable()();
  BoolColumn get alive => boolean().nullable()();
}

@DataClassName('Settings')
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode =>
      textEnum<AppThemeMode>().withDefault(const Constant('dark'))();
  TextColumn get lightPalette =>
      textEnum<LightPalette>().withDefault(const Constant('neutral'))();
  RealColumn get interfaceScale => real().withDefault(const Constant(1))();
  TextColumn get localeCode => text().nullable()();
  TextColumn get engineMode =>
      textEnum<EngineMode>().withDefault(const Constant('auto'))();
  IntColumn get selectedServerId =>
      integer().nullable().references(
        Servers,
        #id,
        onDelete: KeyAction.setNull,
      )();
  BoolColumn get balancerEnabled =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
