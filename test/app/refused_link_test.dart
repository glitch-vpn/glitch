// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/background_refresh_host.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/slang_notice_push_texts.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/notifications/application/notices.dart';

import '../support/fake_transport.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

/// Holds each answer back until [gate] completes, where there is one.
class _GatedTransport extends FakeSubscriptionTransport {
  _GatedTransport(super.answers);

  Completer<void>? gate;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    Duration within = subscriptionTimeout,
  }) async {
    await gate?.future;
    return super.get(
      url,
      owner: owner,
      etag: etag,
      lastModified: lastModified,
      hwid: hwid,
      letThrough: letThrough,
      within: within,
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  late ProviderContainer container;
  late _GatedTransport transport;

  Future<void> settle(WidgetTester tester) async {
    for (var turn = 0; turn < 10; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pumpFrames(tester, frames: 3);
    }
  }

  Future<AddConfigFlow> addLink(
    WidgetTester tester,
    List<FetchResponse> answers, {
    bool Function()? onScreen,
  }) async {
    final store = inMemoryStore();
    transport = _GatedTransport(answers);
    await pumpHomeOver(
      tester,
      root: const HomeShell(animate: false),
      mode: ShellMode.mobile,
      size: ShellMode.mobile.frame,
      db: store,
      groups: const [],
      subscriptions: const {},
      selection: null,
      noticesStream: NoticeRepository(store).watchVisible(),
      extraOverrides: [
        subscriptionTransportProvider.overrideWithValue(transport),
        firstFetchWaitProvider.overrideWithValue((_) async {}),
        noticePushTextsProvider.overrideWithValue(const SlangNoticePushTexts()),
        postsNoticesToSystemProvider.overrideWithValue(false),
        appOnScreenProvider.overrideWithValue(onScreen ?? () => true),
      ],
    );
    final shell = tester.element(find.byType(HomeShell));
    container = ProviderScope.containerOf(shell)
      ..read(refreshAndPushHostProvider);
    unawaited(showAddConfig(shell, shell as WidgetRef));
    await pumpFrames(tester);
    final flow = container.read(openAddConfigProvider).flow!;
    unawaited(flow.load('https://panel.example.com/sub'));
    await settle(tester);
    unawaited(flow.submit());
    await settle(tester);
    expect(flow.step, AddConfigStep.noServers);
    return flow;
  }

  List<NoticeItem> listed() => container.read(noticeItemsProvider).requireValue;

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (name, answer) in [
    ('403', fetchResponse(403)),
    ('410', fetchResponse(410)),
    (
      'device limit',
      fetchResponse(404, headers: const {'x-hwid-max-devices-reached': 'true'}),
    ),
  ]) {
    testWidgets(
      'a new link refused by a $name raises no toast over the sheet',
      (tester) async {
        final flow = await addLink(tester, [
          answer,
          fetchResponse(403, headers: const {'x-hwid-limit': 'true'}),
        ]);

        expect(flow.noServers, isNotNull);
        expect(find.byType(GlitchToast), findsNothing);
        expect(listed().single.unread, isTrue);

        // The app's own next try, with the sheet closed, meets another reason.
        await tester.tap(find.text('Later'));
        await settle(tester);
        container
            .read(refreshSchedulerProvider)
            .refreshNow(flow.storedProviderId!)
            .ignore();
        await settle(tester);
        expect(listed().single.unread, isTrue);
        expect(listed().single.refusalReason, RefusalReason.deviceLimit);
        await close(tester);
      },
    );
  }

  testWidgets("the app's own try refused under the sheet raises no toast", (
    tester,
  ) async {
    final flow = await addLink(tester, [
      for (var fetch = 0; fetch < 3; fetch++) fetchResponse(503),
      fetchResponse(403),
    ]);
    container
        .read(refreshSchedulerProvider)
        .refreshNow(flow.storedProviderId!)
        .ignore();
    await settle(tester);

    expect(find.byType(GlitchToast), findsNothing);
    expect(listed().single.unread, isTrue);
    await close(tester);
  });

  testWidgets('a sheet closed before the refusal leaves it to the toast', (
    tester,
  ) async {
    final flow = await addLink(tester, [
      for (var fetch = 0; fetch < 3; fetch++) fetchResponse(503),
      fetchResponse(403),
    ]);
    transport.gate = Completer<void>();
    unawaited(flow.tryAgain());
    await pumpFrames(tester);
    expect(flow.step, AddConfigStep.fetching);
    flow.container!.close();
    await settle(tester);
    expect(flow.isDisposed, isTrue);
    transport.gate!.complete();
    await settle(tester);

    expect(find.byType(GlitchToast), findsOneWidget);
    expect(listed().single.unread, isTrue);
    await close(tester);
  });

  testWidgets('a refusal that nobody was there to see stays a notification', (
    tester,
  ) async {
    await addLink(tester, [fetchResponse(403)], onScreen: () => false);

    expect(listed().single.unread, isTrue);
    await close(tester);
  });
}
