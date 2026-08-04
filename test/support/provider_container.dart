import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';

ProviderContainer makeContainer(
  AppDatabase db, {
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(
    overrides: [appDatabaseProvider.overrideWithValue(db), ...overrides],
  );
  addTearDown(container.dispose);
  return container;
}
