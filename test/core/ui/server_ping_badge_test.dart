// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/badges/server_ping_badge.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/selection_server_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

/// Counts how many times one server's ping badge builds.
class _Builds {
  var count = 0;
}

class _CountedPing extends ServerPingBadge {
  const _CountedPing({
    required super.serverId,
    required super.storedMilliseconds,
    required this.builds,
  });

  final _Builds builds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    builds.count++;
    return super.build(context, ref);
  }
}

Future<ProviderContainer> _pump(WidgetTester tester, Widget child) async {
  await pumpScreen(tester, Center(child: child), tickersEnabled: true);
  return ProviderScope.containerOf(
    tester.element(find.byType(ServerPingBadge).first),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a result rebuilds only the row of its server', (tester) async {
    final arrived = _Builds();
    final waiting = _Builds();
    await pumpScreen(
      tester,
      Column(
        children: [
          _CountedPing(serverId: 1, storedMilliseconds: null, builds: arrived),
          _CountedPing(serverId: 2, storedMilliseconds: null, builds: waiting),
        ],
      ),
      tickersEnabled: true,
    );
    final arrivedBefore = arrived.count;
    final waitingBefore = waiting.count;
    expect(arrivedBefore, greaterThan(0));
    expect(waitingBefore, greaterThan(0));

    ProviderScope.containerOf(tester.element(find.byType(_CountedPing).first))
        .read(unstoredPingsProvider.notifier)
        .add([const ServerPing(serverId: 1, alive: true, delayMs: 64)]);
    await tester.pump();

    expect(arrived.count, arrivedBefore + 1);
    expect(waiting.count, waitingBefore);
    expect(find.text('64ms'), findsOneWidget);
    expect(
      find.text(AppLocale.en.translations.ping.unavailable),
      findsOneWidget,
    );
  });

  testWidgets('a server row shows the run\'s ping before the store is '
      'written', (tester) async {
    final container = await _pump(
      tester,
      ServerChoiceRow(
        name: 'Alpha',
        protocol: ServerProtocol.vless,
        rawLink: 'vless://alpha',
        serverId: 3,
        pingMilliseconds: 10,
        onTap: () {},
      ),
    );
    expect(find.text('10ms'), findsOneWidget);

    container.read(unstoredPingsProvider.notifier).add([
      const ServerPing(serverId: 3, alive: true, delayMs: 64),
    ]);
    await tester.pump();

    expect(find.text('64ms'), findsOneWidget);
    expect(find.text('10ms'), findsNothing);
  });

  testWidgets('a pointer server row shows the run\'s ping before the store '
      'is written', (tester) async {
    final container = await _pump(
      tester,
      ServerChoiceRow(
        name: 'Alpha',
        protocol: ServerProtocol.vless,
        rawLink: 'vless://alpha',
        serverId: 5,
        pingMilliseconds: 10,
        end: ServerRowEnd.pointer,
        favourite: (on: false, onToggle: () {}),
        onPing: () {},
        onTap: () {},
      ),
    );

    container.read(unstoredPingsProvider.notifier).add([
      const ServerPing(serverId: 5, alive: false),
    ]);
    await tester.pump();

    expect(find.text('10ms'), findsNothing);
    expect(
      find.text(AppLocale.en.translations.ping.unavailable),
      findsOneWidget,
    );
  });

  testWidgets('the home\'s server button shows the run\'s ping, and Auto '
      'keeps the stored one', (tester) async {
    final server = savedServer(
      4,
      'Amsterdam',
    ).copyWith(lastPingMs: const Value(10));
    final container = await _pump(
      tester,
      Column(
        children: [
          SelectionServerButton(
            mode: ShellMode.mobile,
            server: server,
            balancer: false,
            providerName: 'Example',
            autoPingMilliseconds: 15,
            emptyTitle: 'None',
            onPressed: () {},
          ),
          SelectionServerButton(
            mode: ShellMode.mobile,
            server: null,
            balancer: true,
            providerName: null,
            autoPingMilliseconds: 15,
            emptyTitle: 'None',
            onPressed: () {},
          ),
        ],
      ),
    );

    container.read(unstoredPingsProvider.notifier).add([
      const ServerPing(serverId: 4, alive: true, delayMs: 64),
    ]);
    await tester.pump();

    expect(find.text('64ms'), findsOneWidget);
    expect(find.text('15ms'), findsOneWidget);
    expect(find.text('10ms'), findsNothing);
  });
}
