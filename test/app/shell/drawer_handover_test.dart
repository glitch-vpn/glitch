// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/layout/container_regions.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/drawer_motion.dart';
import '../../support/fake_notice_push_texts.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

// One drawer opened over another by what the person presses on Home:
// `glitch_drawer_motion_test.dart` holds the movement itself.

final _labels = AppLocale.en.buildSync();
final _servers = _labels.serverSelection.chooseProvider;
final _centre = _labels.notificationCentre.title;

final _notice = announcementNotice(
  id: 1,
  providerId: 1,
  providerName: 'Example VPN',
  text: 'Maintenance on Friday',
  arrivedAt: DateTime(2026, 12, 3, 12),
);

/// Counts what is read, and writes nothing.
class _ReadsCounted extends NoticeRepository {
  _ReadsCounted(this.database) : super(database);

  final AppDatabase database;

  int reads = 0;

  @override
  Future<Result<void, RepositoryFailure>> readAll() async {
    reads++;
    return const Ok(null);
  }
}

void main() {
  late _ReadsCounted repository;

  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() => repository = _ReadsCounted(inMemoryStore()));

  Future<ProviderContainer> pump(WidgetTester tester) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          db: repository.database,
          vpn: FakeVpnService(),
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'A')],
            ),
          ],
          notices: [_notice],
        ),
        noticeRepositoryProvider.overrideWithValue(repository),
        noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      ],
    );
    await pumpFrames(tester);
    return ProviderScope.containerOf(tester.element(find.byType(HomeShell)));
  }

  /// Presses [button], through to the first frame of what it opens or closes.
  Future<void> press(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pump();
  }

  Finder labelled(String label) => find.bySemanticsLabel(label).first;
  Finder bell() => labelled(_labels.accessibility.notifications);
  Finder add() => labelled(_labels.accessibility.add);

  Future<void> openServers(WidgetTester tester) async {
    await press(tester, find.text(_labels.serverSelection.change));
    await pumpFrames(tester);
    expect(drawerCome(tester, _servers), 1);
  }

  double pageAside(WidgetTester tester) =>
      tester
          .state<ContainerRegionsState>(find.byType(ContainerRegions))
          .drawerProgress
          .value;

  Future<void> expectSlidesOverServers(
    WidgetTester tester,
    String title,
  ) async {
    await tester.pump(const Duration(milliseconds: 50));
    expect(drawerCome(tester, _servers), 1);
    expect(drawerCome(tester, title), closeTo(0.19, 0.01));
    expect(drawerDimmings(tester), [1, 0]);
    expect(pageAside(tester), 1);

    await pumpFrames(tester);
    expect(drawerTitled(_servers), findsNothing);
    expect(drawerCome(tester, title), 1);
    expect(drawerDimmings(tester), [1]);
    expect(pageAside(tester), 1);

    await press(
      tester,
      find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.bySemanticsLabel(_labels.accessibility.close),
      ),
    );
    var last = pageAside(tester);
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(last - pageAside(tester), inInclusiveRange(0, 0.2));
      last = pageAside(tester);
    }
    expect(last, inExclusiveRange(0, 1));
    await pumpFrames(tester);
    expect(find.byType(GlitchDrawer), findsNothing);
    expect(pageAside(tester), 0);
  }

  testWidgets('the bell slides the notifications over the servers', (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await press(tester, bell());
    await expectSlidesOverServers(tester, _centre);
  });

  testWidgets('the + slides the new configuration over the servers', (
    tester,
  ) async {
    await pump(tester);
    await openServers(tester);
    await press(tester, add());
    await expectSlidesOverServers(tester, _labels.addConfig.title);
  });

  testWidgets('a toast slides the notifications over the servers', (
    tester,
  ) async {
    final container = await pump(tester);
    await openServers(tester);
    container.read(noticeArrivalsProvider).add([_notice]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await press(tester, find.text('Maintenance on Friday'));
    await expectSlidesOverServers(tester, _centre);
  });

  testWidgets('the bell pressed as the servers come covers both on the way', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, find.text(_labels.serverSelection.change));
    await tester.pump(const Duration(milliseconds: 100));
    final servers = drawerCome(tester, _servers);

    await press(tester, bell());
    expect(drawerCome(tester, _centre), 0);
    await tester.pump(const Duration(milliseconds: 50));
    expect(drawerCome(tester, _servers), greaterThan(servers));
    expect(
      drawerCome(tester, _centre),
      inExclusiveRange(0, drawerCome(tester, _servers)),
    );
    await pumpFrames(tester);
    expect(find.byType(GlitchDrawer), findsOneWidget);
  });

  testWidgets('a drawer that stays open keeps the bell and the notices as they '
      'were', (tester) async {
    final container = await pump(tester);
    unawaited(
      showGlitchDrawer<void>(
        tester.element(find.byType(HomeShell)),
        builder:
            (_) => const GlitchPanelContent(
              title: 'Guarded',
              body: PopScope(canPop: false, child: Text('body')),
            ),
      ),
    );
    await pumpFrames(tester);

    await press(tester, bell());
    await pumpFrames(tester);

    expect(drawerCome(tester, 'Guarded'), 1);
    expect(drawerTitled(_centre), findsNothing);
    expect(container.read(noticeCentreOpenProvider), isFalse);
    expect(repository.reads, 0);
  });

  testWidgets('the bell rung again as the notifications leave opens them '
      'without the filter', (tester) async {
    final container = await pump(tester);
    await press(tester, bell());
    await pumpFrames(tester);
    container.read(noticeFilterProvider.notifier).to(1);
    await tester.pump();

    await press(tester, bell());
    await tester.pump(const Duration(milliseconds: 250));
    await press(tester, bell());

    expect(container.read(noticeFilterProvider), isNull);
    await pumpFrames(tester);
    expect(drawerCome(tester, _centre), 1);
  });
}
