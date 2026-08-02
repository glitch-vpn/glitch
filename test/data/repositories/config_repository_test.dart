import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/sources/parse_failure.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

const _vless = 'vless://uuid@one.example.com:443?type=xhttp#One';
const _trojan = 'trojan://pass@two.example.com:443#Two';

void main() {
  late AppDatabase db;
  late ConfigRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = ConfigRepository(db);
  });

  tearDown(() => db.close());

  group('addConfigs', () {
    test('stores parsed servers in the manual group by default', () async {
      final result = await repository.addConfigs('$_vless\n$_trojan');

      expect(result.added, hasLength(2));
      expect(result.rejected, isEmpty);
      expect(result.duplicates, 0);

      final manualId = await repository.manualProviderId();
      expect(result.added.every((s) => s.providerId == manualId), isTrue);
      expect(result.added.first.protocol, ServerProtocol.vless);
      expect(result.added.first.transport, 'xhttp');
    });

    test('keeps good entries and reports the bad one', () async {
      final result = await repository.addConfigs(
        '$_vless\nvmess://unsupported\n$_trojan',
      );

      expect(result.added, hasLength(2));
      expect(result.rejected, hasLength(1));
      expect(result.rejected.single, isA<UnsupportedScheme>());
    });

    test(
      'reports failures without storing anything when all entries fail',
      () async {
        final result = await repository.addConfigs('nonsense\nvmess://x');

        expect(result.added, isEmpty);
        expect(result.rejected, hasLength(2));
        expect(await db.select(db.servers).get(), isEmpty);
      },
    );

    test('skips links already present in the group', () async {
      await repository.addConfigs(_vless);
      final result = await repository.addConfigs('$_vless\n$_trojan');

      expect(result.added, hasLength(1));
      expect(result.duplicates, 1);
      expect(await db.select(db.servers).get(), hasLength(2));
    });

    test('appends rather than reordering existing servers', () async {
      await repository.addConfigs(_vless);
      final second = await repository.addConfigs(_trojan);

      expect(second.added.single.sortIndex, 1);
    });
  });

  group('providers', () {
    Future<int> insertSubscriptionProvider() => db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            name: 'Remote',
            kind: ProviderKind.subscription,
          ),
        );

    test('refuses to delete the permanent manual group', () async {
      final manualId = await repository.manualProviderId();

      final result = await repository.deleteProvider(manualId);

      expect(result, isA<Err<void>>());
      expect((result as Err<void>).failure, isA<ProviderIsPermanent>());
      expect(await db.select(db.providers).get(), hasLength(1));
    });

    test('deletes a subscription group with its servers', () async {
      final id = await insertSubscriptionProvider();
      await repository.addConfigs(_vless, providerId: id);

      expect(await repository.deleteProvider(id), isA<Ok<void>>());
      expect(await db.select(db.servers).get(), isEmpty);
    });

    test('reports a missing group instead of failing silently', () async {
      final result = await repository.deleteProvider(4242);
      expect((result as Err<void>).failure, isA<ProviderMissing>());
    });

    test('renames, trimming the input', () async {
      final manualId = await repository.manualProviderId();

      expect(
        await repository.renameProvider(manualId, '  My VPNs  '),
        isA<Ok<void>>(),
      );

      final provider =
          await (db.select(db.providers)
            ..where((p) => p.id.equals(manualId))).getSingle();
      expect(provider.name, 'My VPNs');
    });

    test('rejects a blank name', () async {
      final manualId = await repository.manualProviderId();

      final result = await repository.renameProvider(manualId, '   ');

      expect((result as Err<void>).failure, isA<ProviderNameEmpty>());
    });
  });

  group('server state', () {
    test('toggles the favourite flag', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      await repository.setFavorite(added.id, favorite: true);

      final stored =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();
      expect(stored.favorite, isTrue);
    });

    test('stores a latency for a live server', () async {
      final added = (await repository.addConfigs(_vless)).added.single;

      await repository.savePings([
        ServerPing(serverId: added.id, alive: true, delayMs: 87),
      ]);

      final stored =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();
      expect(stored.alive, isTrue);
      expect(stored.lastPingMs, 87);
      expect(stored.lastPingAt, isNotNull);
    });

    test('clears the latency of a server that stopped responding', () async {
      final added = (await repository.addConfigs(_vless)).added.single;
      await repository.savePings([
        ServerPing(serverId: added.id, alive: true, delayMs: 87),
      ]);

      await repository.savePings([
        ServerPing(serverId: added.id, alive: false),
      ]);

      final stored =
          await (db.select(db.servers)
            ..where((s) => s.id.equals(added.id))).getSingle();
      expect(stored.alive, isFalse);
      expect(stored.lastPingMs, isNull);
    });
  });

  group('watchProviders', () {
    test(
      'groups servers under their provider and keeps empty groups',
      () async {
        await db
            .into(db.providers)
            .insert(
              ProvidersCompanion.insert(
                name: 'Empty',
                kind: ProviderKind.subscription,
              ),
            );
        await repository.addConfigs('$_vless\n$_trojan');

        final groups = await repository.watchProviders().first;

        expect(groups, hasLength(2));
        final manual = groups.firstWhere(
          (g) => g.provider.kind == ProviderKind.manual,
        );
        expect(manual.servers.map((s) => s.name), ['One', 'Two']);
        final empty = groups.firstWhere((g) => g.provider.name == 'Empty');
        expect(empty.servers, isEmpty);
      },
    );

    test('puts pinned groups first', () async {
      final pinnedId = await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              name: 'Pinned',
              kind: ProviderKind.subscription,
            ),
          );
      await (db.update(db.providers)..where(
        (p) => p.id.equals(pinnedId),
      )).write(const ProvidersCompanion(pinned: Value(true)));

      final groups = await repository.watchProviders().first;

      expect(groups.first.provider.name, 'Pinned');
    });
  });
}
