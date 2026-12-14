// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/vpn/record_redaction.dart' show inspectorCapacity;
import 'package:glitch/features/connection_info/application/inspector_controller.dart';
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/provider_container.dart';

/// The goldens draw a few rows, so they cannot see a burst copy the whole
/// list or rebuild the screen for every line.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const burst = 10000;

  late AppDatabase db;
  late FakeVpnService vpn;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    addTearDown(db.close);
  });

  Future<ProviderContainer> pumpCounter(
    WidgetTester tester,
    Widget child,
  ) async {
    final container = makeContainer(db, overrides: inspectorOverrides(vpn));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: child),
    );
    // The automatic-start stream emits once after the controller listens.
    await tester.pump(Duration.zero);
    return container;
  }

  testWidgets('ten thousand log lines keep the newest two thousand', (
    tester,
  ) async {
    var builds = 0;
    final container = await pumpCounter(
      tester,
      _LogBuilds(onBuild: () => builds++),
    );
    builds = 0;

    final watch = Stopwatch()..start();
    for (var index = 0; index < burst; index++) {
      vpn.emitLog(
        VpnLog(
          at: DateTime.utc(2026, 11, 11, 12, 47, 4),
          level: VpnLogLevel.info,
          component: 'proxy',
          message: 'line $index',
        ),
      );
    }
    await tester.pump(Duration.zero);
    watch.stop();
    // ignore: avoid_print
    print('LOGS_10000_US ${watch.elapsedMicroseconds} builds $builds');

    final state = container.read(logsControllerProvider);
    expect(state.visible, hasLength(LogsController.capacity));
    expect(
      state.visible.first.message,
      'line ${burst - LogsController.capacity}',
    );
    expect(state.visible.last.message, 'line ${burst - 1}');
    expect(builds, 1);

    builds = 0;
    for (var index = 0; index < 40; index++) {
      vpn.emitLog(
        VpnLog(
          at: DateTime.utc(2026, 11, 11, 12, 47, 5),
          level: VpnLogLevel.info,
          component: 'proxy',
          message: 'more $index',
        ),
      );
    }
    await tester.pump(Duration.zero);
    expect(builds, 1);
    expect(
      container.read(logsControllerProvider).visible.last.message,
      'more 39',
    );

    final shown = container.read(logsControllerProvider);
    expect(identical(shown.visible, shown.buffer), isTrue);
    container.read(logsControllerProvider.notifier).setQuery('more 1');
    final searched = container.read(logsControllerProvider);
    final firstSearch = searched.visible;
    final secondSearch = searched.visible;
    expect(identical(firstSearch, secondSearch), isTrue);
    expect(firstSearch, isNotEmpty);
  });

  testWidgets('ten thousand connections keep the newest two thousand', (
    tester,
  ) async {
    var builds = 0;
    final container = await pumpCounter(
      tester,
      _InspectorBuilds(onBuild: () => builds++),
    );
    await container.read(inspectorRecordingProvider.notifier).start();
    try {
      await tester.pump(Duration.zero);
      builds = 0;

      final watch = Stopwatch()..start();
      for (var index = 0; index < burst; index++) {
        vpn.emitConnection(
          connectionEvent(millisecond: 0, host: 'host-$index.example'),
        );
      }
      await tester.pump(Duration.zero);
      watch.stop();
      // ignore: avoid_print
      print('INSPECTOR_10000_US ${watch.elapsedMicroseconds} builds $builds');

      final state = container.read(inspectorControllerProvider);
      expect(state.visible, hasLength(inspectorCapacity));
      expect(
        state.visible.first.event.host,
        'host-${burst - inspectorCapacity}.example',
      );
      expect(state.visible.last.event.host, 'host-${burst - 1}.example');
      expect(builds, 1);
      expect(identical(state.visible, state.records), isTrue);

      container.read(inspectorControllerProvider.notifier).search('host-999');
      final searched = container.read(inspectorControllerProvider);
      final firstSearch = searched.visible;
      final secondSearch = searched.visible;
      expect(identical(firstSearch, secondSearch), isTrue);
      expect(firstSearch, isNotEmpty);

      container.read(inspectorControllerProvider.notifier).search('');
      final cleared = container.read(inspectorControllerProvider);
      expect(identical(cleared.visible, cleared.records), isTrue);
    } finally {
      container.read(inspectorRecordingProvider.notifier).stop();
    }
  });
}

class _LogBuilds extends ConsumerWidget {
  const _LogBuilds({required this.onBuild});

  final void Function() onBuild;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onBuild();
    ref.watch(logsControllerProvider);
    return const SizedBox.shrink();
  }
}

class _InspectorBuilds extends ConsumerWidget {
  const _InspectorBuilds({required this.onBuild});

  final void Function() onBuild;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    onBuild();
    ref.watch(inspectorControllerProvider);
    return const SizedBox.shrink();
  }
}
