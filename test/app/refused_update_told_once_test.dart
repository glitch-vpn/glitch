// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/background_refresh_host.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_notice_push_texts.dart';
import '../support/fake_transport.dart';
import '../support/home_harness.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_providers_harness.dart';

final _t = AppLocale.en.translations;

const _example = 2;
const _secureNet = 3;

/// Answers each subscription with its own status, once [gate] opens where a
/// test holds it.
class _Panels extends FakeSubscriptionTransport {
  _Panels(this.statuses) : super([]);

  final Map<int, int> statuses;
  Completer<void>? gate;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    bool sharesTime = false,
    Duration spent = Duration.zero,
  }) async {
    await gate?.future;
    final status = statuses[int.parse(url.pathSegments.last)]!;
    return fetchResponse(
      status,
      body:
          status == 200
              ? 'vless://uuid@one.example.com:443#One'
              : 'Refused $status',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  late _Panels panels;
  late bool onScreen;
  late List<Object?> posted;
  late ProviderContainer container;

  Future<void> pumpApp(
    WidgetTester tester, {
    ShellMode mode = ShellMode.mobile,
    bool hasShade = true,
    Map<int, int> answering = const {_example: 404, _secureNet: 404},
  }) async {
    panels = _Panels({...answering});
    onScreen = true;
    posted = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      noticesChannel,
      (call) async {
        if (call.method == 'activeIds') return <int>[];
        if (call.method != 'post') return null;
        posted.add((call.arguments as Map)['title']);
        return 'posted';
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        noticesChannel,
        null,
      ),
    );

    final store = inMemoryStore();
    for (final (id, name) in [
      (_example, 'Example VPN'),
      (_secureNet, 'SecureNet VPN'),
    ]) {
      await store
          .into(store.providers)
          .insert(
            ProvidersCompanion.insert(
              id: Value(id),
              name: name,
              kind: ProviderKind.subscription,
            ),
          );
      await store
          .into(store.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              providerId: Value(id),
              url: 'https://panel.glitch.example/sub/$id',
            ),
          );
    }
    final overrides = [
      subscriptionTransportProvider.overrideWithValue(panels),
      noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      postsNoticesToSystemProvider.overrideWithValue(hasShade),
      appOnScreenProvider.overrideWithValue(() => onScreen),
    ];
    if (mode.isTelevision) {
      await pumpHomeOver(
        tester,
        root: const HomeShell(animate: false),
        selection: null,
        db: store,
        extraOverrides: overrides,
      );
    } else {
      await pumpPlayHome(
        tester,
        mode: mode,
        size: mode == ShellMode.mobile ? playPhone360 : null,
        db: store,
        extraOverrides: overrides,
      );
    }
    container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    container.read(refreshAndPushHostProvider);
    await pumpFrames(tester);
  }

  /// Drift closes its query streams on a timer that the tree's disposal starts.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pressUpdate(WidgetTester tester, {bool all = false}) async {
    await tester.tap(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is GlitchButton &&
                {
                  if (all)
                    _t.serverSelection.updateAll
                  else ...[
                    _t.serverSelection.update,
                    _t.accessibility.update,
                  ],
                }.contains(widget.semanticLabel ?? widget.label),
          )
          .first,
    );
    await pumpThroughWorkers(tester);
  }

  Future<void> pull(WidgetTester tester) async {
    await tester.flingFrom(const Offset(180, 400), const Offset(0, 300), 1000);
    await pumpThroughWorkers(tester);
  }

  Future<List<NoticeItem>> listed(WidgetTester tester) async =>
      (await tester.runAsync(
        () => container.read(noticeRepositoryProvider).watchVisible().first,
      ))!;

  List<String?> toasts(WidgetTester tester) => [
    for (final toast in tester.widgetList<GlitchToast>(
      find.byType(GlitchToast),
    ))
      toast.title ?? toast.message,
  ];

  for (final mode in [
    ShellMode.mobile,
    ShellMode.tablet,
    ShellMode.desktopSimple,
    ShellMode.desktopAdvanced,
  ]) {
    testWidgets('${mode.name}: one refused update is one toast, which opens '
        'the centre on it, and so is the next press', (tester) async {
      await pumpApp(tester, mode: mode);

      await pressUpdate(tester);
      expect(toasts(tester), ['Example VPN']);

      // Gone by itself, and refused again: the same notice is told again.
      await tester.pump(const Duration(seconds: 20));
      await pumpFrames(tester, frames: 60);
      expect(toasts(tester), isEmpty);
      await pressUpdate(tester);
      expect(toasts(tester), ['Example VPN']);

      await tester.tap(find.byType(GlitchToast));
      await pumpFrames(tester, frames: 60);
      expect(container.read(noticeCentreOpenProvider), isTrue);
      final [notice] = await listed(tester);
      expect(notice.providerId, _example);
      expect(container.read(requestedNoticeProvider), notice.id);
      expect(posted, isEmpty);
      await close(tester);
    });
  }

  testWidgets('left before the answer, the shade says it, each time', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final told in [1, 2]) {
      onScreen = true;
      final gate = panels.gate = Completer();
      await pressUpdate(tester);
      onScreen = false;
      gate.complete();
      await pumpThroughWorkers(tester);

      expect(posted, List.filled(told, 'Example VPN'));
      expect(toasts(tester), isEmpty);
    }
    await close(tester);
  });

  testWidgets('left where there is no shade, it is told on the way back', (
    tester,
  ) async {
    await pumpApp(tester, hasShade: false);
    final gate = panels.gate = Completer();
    await pressUpdate(tester);
    onScreen = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    gate.complete();
    await pumpThroughWorkers(tester);
    expect(toasts(tester), isEmpty);

    onScreen = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpThroughWorkers(tester);
    expect(toasts(tester), ['Example VPN']);
    await close(tester);
  });

  testWidgets('the pull tells several refused by one number, each time', (
    tester,
  ) async {
    await pumpApp(tester);
    for (var press = 0; press < 2; press++) {
      await pull(tester);
      expect(toasts(tester), [_t.notificationCentre.several(n: 2)]);
      await tester.pump(const Duration(seconds: 20));
      await pumpFrames(tester, frames: 60);
      expect(toasts(tester), isEmpty);
    }
    await pull(tester);
    await tester.tap(find.byType(GlitchToast));
    await pumpFrames(tester, frames: 60);
    expect(container.read(noticeCentreOpenProvider), isTrue);
    await close(tester);
  });

  testWidgets('the pull with one refused and one fine names the refused', (
    tester,
  ) async {
    await pumpApp(tester, answering: {_example: 200, _secureNet: 404});
    await pull(tester);
    expect(toasts(tester), ['SecureNet VPN']);
    await close(tester);
  });

  testWidgets('an answer that is no refusal is told by the press, whatever '
      'was refused before', (tester) async {
    await pumpApp(tester);
    await pressUpdate(tester);
    await tester.pump(const Duration(seconds: 20));
    await pumpFrames(tester, frames: 60);

    panels.statuses[_example] = 503;
    await pressUpdate(tester);
    expect(toasts(tester), [_t.serverSelection.updateAllFailed(n: 1)]);
    await close(tester);
  });

  testWidgets('what the app updates by itself is told once a run', (
    tester,
  ) async {
    await pumpApp(tester, answering: {_example: 404, _secureNet: 200});
    final scheduler = container.read(refreshSchedulerProvider);
    unawaited(scheduler.refreshDueNow());
    await pumpThroughWorkers(tester);
    expect(toasts(tester), ['Example VPN']);
    await close(tester);
  });

  group('on the television', () {
    testWidgets('Home says it of all while it is there, and a toast once it is '
        'left', (tester) async {
      await pumpApp(tester, mode: ShellMode.television);
      await pressUpdate(tester, all: true);
      expect(find.text(_t.subscription.updateFailed), findsOneWidget);
      expect(toasts(tester), isEmpty);

      final gate = panels.gate = Completer();
      await pressUpdate(tester, all: true);
      container
          .read(shellControllerProvider.notifier)
          .select(ShellDestination.settings);
      await pumpFrames(tester, frames: 30);
      gate.complete();
      await pumpThroughWorkers(tester);
      expect(toasts(tester), [_t.notificationCentre.several(n: 2)]);
      await close(tester);
    });

    testWidgets('the page says it while it is there', (tester) async {
      await pumpApp(tester, mode: ShellMode.television);
      await openGlitchDetails(tester);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await pumpThroughWorkers(tester);

      expect(find.text(_t.subscription.updateFailed), findsOneWidget);
      expect(toasts(tester), isEmpty);
      expect((await listed(tester)).single.unread, isTrue);
      await close(tester);
    });

    testWidgets('a toast says it once the page is left', (tester) async {
      await pumpApp(tester, mode: ShellMode.television);
      await openGlitchDetails(tester);
      final gate = panels.gate = Completer();
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await tester.binding.handlePopRoute();
      await pumpFrames(tester, frames: 30);
      gate.complete();
      await pumpThroughWorkers(tester);

      expect(toasts(tester), ['Example VPN']);
      await close(tester);
    });
  });
}
