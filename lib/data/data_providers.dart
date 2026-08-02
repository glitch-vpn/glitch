import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'db/app_database.dart';
import 'repositories/config_repository.dart';

part 'data_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase(openEncryptedDatabase());
  ref.onDispose(database.close);
  return database;
}

@Riverpod(keepAlive: true)
ConfigRepository configRepository(Ref ref) =>
    ConfigRepository(ref.watch(appDatabaseProvider));

@riverpod
Stream<List<ProviderWithServers>> configGroups(Ref ref) =>
    ref.watch(configRepositoryProvider).watchProviders();
