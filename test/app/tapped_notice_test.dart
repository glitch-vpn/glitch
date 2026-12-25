// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io' show InternetAddress;

import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/tapped_notice_source.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/core/ui/link_form.dart';
import 'package:glitch/core/ui/vpn_consent.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/send_to_tv_flow.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/edit_config_panel.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/licences/application/licence_catalogue_provider.dart';
import 'package:glitch/features/licences/data/component_licences.dart';
import 'package:glitch/features/licences/data/licence_catalogue.dart';
import 'package:glitch/features/licences/presentation/licences_panel.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/rule_form_sheet.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/diagnostics_step_host.dart';
import '../support/fake_diagnostics_run.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_notice_push_texts.dart';
import '../support/fake_tapped_notice_source.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();
final _now = DateTime(2026, 12, 3, 12);

/// Newest first, enough of them to stand far below the phone's screen.
final List<NoticeItem> _notices = [
  for (var id = 40; id >= 1; id--)
    announcementNotice(
      id: id,
      providerId: id.isEven ? 1 : 2,
      providerName: id.isEven ? 'Example VPN' : 'SecureNet VPN',
      text: 'Notice number $id',
      arrivedAt: _now.subtract(Duration(days: 40 - id)),
    ),
];

final _catalogue = LicenceCatalogue({
  for (final group in LicenceGroup.values)
    group: [
      if (group == LicenceGroup.packages)
        LicenceItem(
          name: 'example_package',
          entries: const [
            LicenseEntryWithLineBreaks(['example_package'], 'Some terms.'),
          ],
        ),
    ],
});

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

  @override
  Future<Result<void, RepositoryFailure>> readMany(Iterable<int> ids) async {
    reads++;
    return const Ok(null);
  }
}

/// What stands over Home with something of the person's in it.
enum _Held { diagnostics, disclosure, edit, addConfig, sendToTv, newRule }

/// What stands over Home with nothing of the person's in it.
enum _Unused {
  addConfig,
  added,
  sendToTv,
  sentToTv,
  untouchedEdit,
  untouchedRule,
  providerServers,
  searchedServers,
  licenceText,
}

Finder _text(int noticeId) =>
    find.text('Notice number $noticeId', findRichText: true);

void main() {
  late _ReadsCounted repository;
  FakeDiagnosticsRun? run;

  setUp(() {
    repository = _ReadsCounted(inMemoryStore());
    run = null;
  });

  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  Future<ProviderContainer> pump(
    WidgetTester tester,
    FakeTappedNoticeSource source,
  ) async {
    await pumpHome(
      tester,
      root: const HomeShell(),
      overrides: [
        ...homeOverrides(
          vpn: FakeVpnService(),
          db: repository.database,
          subscriptions: {
            1: subscriptionWithProvider(
              providerId: 1,
              providerName: 'Example VPN',
            ),
            2: subscriptionWithProvider(
              providerId: 2,
              providerName: 'SecureNet VPN',
            ),
          },
          notices: _notices,
          groups: threeProviders(),
        ),
        fakeDiagnosticsStarter(
          initial: (servers) => sampleRun(count: servers.length, checked: 0),
          onStarted: (started) => run = started,
        ),
        noticeMomentProvider.overrideWithValue(_now),
        licenceCatalogueProvider.overrideWith((ref) => _catalogue),
        tappedNoticeSourceProvider.overrideWithValue(source),
        noticeRepositoryProvider.overrideWithValue(repository),
        noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      ],
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(HomeShell)));
  }

  void expectOnScreen(WidgetTester tester, int noticeId) {
    expect(find.byType(GlitchDrawer), findsOneWidget);
    expect(_text(noticeId).hitTestable(), findsOneWidget);
  }

  testWidgets('the notice whose tap opened the app is on screen', (
    tester,
  ) async {
    await pump(tester, FakeTappedNoticeSource(3));
    expectOnScreen(tester, 3);
  });

  testWidgets('nothing opens where no notice was tapped', (tester) async {
    await pump(tester, FakeTappedNoticeSource());
    expect(find.byType(GlitchDrawer), findsNothing);
  });

  testWidgets('the newest opens at the top', (tester) async {
    await pump(tester, FakeTappedNoticeSource(40));
    expectOnScreen(tester, 40);
  });

  testWidgets('a tap while the app runs opens the centre, and the next goes on '
      'to its notice in the open one, past a filter', (tester) async {
    final source = FakeTappedNoticeSource();
    final container = await pump(tester, source);

    source.controller.add(4);
    await tester.pumpAndSettle();
    expectOnScreen(tester, 4);

    container.read(noticeFilterProvider.notifier).to(1);
    await tester.pumpAndSettle();
    source.controller.add(21);
    await tester.pumpAndSettle();
    expectOnScreen(tester, 21);
    expect(container.read(noticeFilterProvider), isNull);

    source.controller.add(40);
    await tester.pumpAndSettle();
    expectOnScreen(tester, 40);
  });

  testWidgets('a notice that is gone opens the centre all the same', (
    tester,
  ) async {
    await pump(tester, FakeTappedNoticeSource(99));
    expectOnScreen(tester, 40);
  });

  Future<SendToTvFlow> linkedSendToTv() async {
    final sendToTv = SendToTvFlow(open: FakeLinkOpener.sending().opener);
    sendToTv.form.fill((
      direction: LinkDirection.toListener,
      address: InternetAddress('192.168.1.9'),
      port: 1111,
      code: 'K7QM2X',
    ));
    await sendToTv.connect();
    return sendToTv;
  }

  /// Opens what [held] names and puts the person's part in it; answers what
  /// shows that it is still there.
  Future<Finder> openHeld(WidgetTester tester, _Held held) async {
    final shell = tester.element(find.byType(HomeShell, skipOffstage: false));
    final ref = shell as WidgetRef;
    switch (held) {
      case _Held.diagnostics:
        unawaited(showDiagnosticsPanel(shell));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(GlitchButton, _labels.diagnostics.run),
        );
        await tester.pump(const Duration(seconds: 1));
        return find.widgetWithText(GlitchButton, _labels.diagnostics.stop);
      case _Held.disclosure:
        unawaited(showVpnDisclosure(shell));
        await tester.pumpAndSettle();
        return find.byType(VpnDisclosureScreen);
      case _Held.edit:
        unawaited(showEditConfig(shell, savedServer(7, 'Home router')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), 'typed by hand');
        await tester.pumpAndSettle();
        return find.text('typed by hand');
      case _Held.addConfig:
        unawaited(showAddConfig(shell, ref));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), 'typed by hand');
        await tester.pumpAndSettle();
        return find.text('typed by hand');
      case _Held.sendToTv:
        final sendToTv = await linkedSendToTv();
        unawaited(showAddConfig(shell, ref, connectedSendToTv: sendToTv));
        await tester.pumpAndSettle();
        return find.text(_labels.deviceLink.sendToTv);
      case _Held.newRule:
        final projection = StandardProjection.read(
          mode: CatchAll.proxyAll,
          appKind: RuleKind.app,
          groups: [ruleGroupWithRules()],
        );
        unawaited(showAddRuleWizard(shell, ref, projection: projection));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(_labels.settings.routing.entryKind.country).last,
        );
        await tester.pumpAndSettle();
        return find.text(_labels.settings.routing.addRule);
    }
  }

  /// Opens what [unused] names; answers what shows that it is still there.
  Future<Finder> openUnused(WidgetTester tester, _Unused unused) async {
    final shell = tester.element(find.byType(HomeShell));
    switch (unused) {
      case _Unused.addConfig:
        unawaited(showAddConfig(shell, shell as WidgetRef));
        await tester.pumpAndSettle();
        return find.byType(EditableText);
      case _Unused.sendToTv:
        unawaited(showAddConfig(shell, shell as WidgetRef));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_labels.deviceLink.sendToTv));
        await tester.pumpAndSettle();
        return find.byType(LinkForm);
      case _Unused.added:
        final flow = AddConfigFlow(
          addSubscription: (_, {onCreated, cancelled, letThrough}) async {
            onCreated?.call(1);
            return const Ok(
              FirstFetchLanded(
                AddedSubscription(
                  providerId: 1,
                  name: 'Example VPN',
                  serverCount: 3,
                ),
              ),
            );
          },
          replaceSubscriptionLink:
              (_, _, {onCreated, cancelled, letThrough}) async =>
                  throw UnimplementedError(),
          deleteSubscription: (_) async => const Ok(null),
          addConfigs:
              (_, {wireguardConfigName}) async => throw UnimplementedError(),
          readLink: (text) async => ImportedSubscription(text),
        );
        ProviderScope.containerOf(shell).read(openAddConfigProvider).flow =
            flow;
        unawaited(showAddConfigPanel(shell, flow: flow));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(EditableText),
          'https://sub.example.invalid/token',
        );
        await tester.pumpAndSettle();
        await flow.submit();
        await tester.pumpAndSettle();
        expect(flow.step, AddConfigStep.added);
        return find.text(_labels.addConfig.addedTitle);
      case _Unused.sentToTv:
        final sendToTv = await linkedSendToTv();
        unawaited(
          showAddConfig(shell, shell as WidgetRef, connectedSendToTv: sendToTv),
        );
        await tester.pumpAndSettle();
        sendToTv.choose(
          SendChoice(
            key: (kind: SendChoiceKind.subscription, id: 2),
            name: 'Example VPN',
            read: () async => const Ok('https://sub.example.invalid/token'),
          ),
        );
        await sendToTv.send();
        await tester.pumpAndSettle();
        return find.byType(SendToTvSent);
      case _Unused.untouchedEdit:
        unawaited(showEditConfig(shell, savedServer(7, 'Home router')));
        await tester.pumpAndSettle();
        return find.text(_labels.editConfig.title);
      case _Unused.untouchedRule:
        unawaited(
          showRuleForm(
            shell,
            groupId: 1,
            rule: routingRule(
              1,
              RuleKind.domain,
              'example.org',
              RuleOutcome.direct,
            ),
          ),
        );
        await tester.pumpAndSettle();
        return find.text(_labels.settings.routing.form.editTitle);
      case _Unused.providerServers:
        unawaited(showServerSelection(shell));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SecureNet VPN').last);
        await tester.pumpAndSettle();
        return find.byType(ServerChoiceBody);
      case _Unused.searchedServers:
        final list = await openUnused(tester, _Unused.providerServers);
        await tester.enterText(find.byType(EditableText), 'a');
        await tester.pumpAndSettle();
        return list;
      case _Unused.licenceText:
        unawaited(showLicencesPanel(shell));
        await tester.pumpAndSettle();
        await tester.tap(find.text('example_package'));
        await tester.pumpAndSettle();
        return find.byType(LicenceTextSliver);
    }
  }

  /// A running diagnostics never settles.
  Future<void> frames(WidgetTester tester) async {
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void close(WidgetTester tester) =>
      Navigator.of(
        // A page of its own takes the shell offstage.
        tester.element(find.byType(HomeShell, skipOffstage: false)),
      ).pop();

  for (final held in _Held.values) {
    testWidgets('a tap leaves ${held.name} as it is, and the notice opens once '
        'it is gone', (tester) async {
      final source = FakeTappedNoticeSource();
      await pump(tester, source);
      final still = await openHeld(tester, held);
      expect(still, findsOneWidget);

      source.controller.add(3);
      await frames(tester);
      expect(still.hitTestable(), findsOneWidget);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(find.byType(GlitchDrawer), findsNothing);
      expect(run?.stops ?? 0, 0);

      close(tester);
      await frames(tester);
      expect(still, findsNothing);
      expectOnScreen(tester, 3);
      expect(repository.reads, 0);

      close(tester);
      await frames(tester);
      expect(repository.reads, 1);
    });
  }

  testWidgets('a tap on a toast waits the same way', (tester) async {
    final container = await pump(tester, FakeTappedNoticeSource());
    final still = await openHeld(tester, _Held.addConfig);

    container.read(noticeArrivalsProvider).add([
      _notices.firstWhere((notice) => notice.id == 3),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(_text(3));
    await frames(tester);
    expect(still, findsOneWidget);
    expect(find.byType(GlitchDrawer), findsNothing);

    close(tester);
    await frames(tester);
    expectOnScreen(tester, 3);
  });

  for (final unused in _Unused.values) {
    testWidgets(
      '${unused.name} with nothing of the person\'s in it gives way',
      (tester) async {
        final source = FakeTappedNoticeSource();
        await pump(tester, source);
        final still = await openUnused(tester, unused);
        expect(still, findsOneWidget);

        source.controller.add(3);
        await tester.pumpAndSettle();
        expect(still, findsNothing);
        expectOnScreen(tester, 3);
      },
    );
  }

  testWidgets('of two taps that wait the later opens, once', (tester) async {
    final source = FakeTappedNoticeSource();
    await pump(tester, source);
    await openHeld(tester, _Held.addConfig);

    source.controller.add(3);
    await tester.pumpAndSettle();
    source.controller.add(21);
    await tester.pumpAndSettle();
    close(tester);
    await tester.pumpAndSettle();
    expectOnScreen(tester, 21);

    close(tester);
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
  });

  testWidgets(
    'a tap is dropped where something else opens in the place of what '
    'it waited for',
    (tester) async {
      final source = FakeTappedNoticeSource();
      final container = await pump(tester, source);
      await openHeld(tester, _Held.disclosure);
      source.controller.add(3);
      await tester.pumpAndSettle();

      close(tester);
      await openHeld(tester, _Held.addConfig);
      close(tester);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDrawer), findsNothing);
      expect(repository.reads, 0);
      expect(container.read(requestedNoticeProvider), isNull);
    },
  );

  testWidgets('a tap that waited a minute is dropped, and the next one opens', (
    tester,
  ) async {
    final source = FakeTappedNoticeSource();
    await pump(tester, source);
    await openHeld(tester, _Held.addConfig);
    source.controller.add(3);
    await tester.pumpAndSettle();

    await tester.pump(const Duration(minutes: 1, seconds: 1));
    close(tester);
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
    expect(repository.reads, 0);

    source.controller.add(21);
    await tester.pumpAndSettle();
    expectOnScreen(tester, 21);
  });

  testWidgets('the shade is heard over its channel', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      noticesChannel,
      (call) async => call.method == 'takeLaunchNotice' ? 7 : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(noticesChannel, null));
    final source = ChannelTappedNoticeSource();
    final tapped = <int>[];
    final taps = source.tapped.listen(tapped.add);
    addTearDown(taps.cancel);

    expect(await source.takeLaunchNotice(), 7);
    await messenger.handlePlatformMessage(
      noticesChannel.name,
      noticesChannel.codec.encodeMethodCall(const MethodCall('opened', 8)),
      (_) {},
    );
    await tester.pump();
    expect(tapped, [8]);
  });
}
