// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/application/send_to_tv_flow.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';

import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations.deviceLink;
const _icons = AppIcons();

const _subscriptionAddress = 'https://spellbox.io/sub/8f3ac91e2b7d';
const _tvName = 'Mi TV Stick';

/// A TV that answers as a script says: the link it opens, what it receives.
class FakeTv implements SendLink {
  FakeTv({this.sendResult = const Ok(null)});

  final Result<void, LinkFailure> sendResult;
  final received = <String>[];
  final _ended = Completer<void>();
  var closed = false;

  @override
  String get peerName => _tvName;

  @override
  Future<void> get listenerEnded => _ended.future;

  void endFromTv() => _ended.complete();

  @override
  Future<Result<void, LinkFailure>> send(Uint8List payload) async {
    received.add(utf8.decode(payload));
    return sendResult;
  }

  @override
  Future<void> close() async => closed = true;
}

class _Tv {
  _Tv([Result<SendLink, LinkFailure>? answer])
    : answer = answer ?? Ok(FakeTv());

  Result<SendLink, LinkFailure> answer;
  final opened = <({String host, int port, String code})>[];

  Future<Result<SendLink, LinkFailure>> open({
    required address,
    required int port,
    required String code,
  }) async {
    opened.add((host: address.address as String, port: port, code: code));
    return answer;
  }
}

Future<AddConfigOutcome> _storeNothing(String blob) async =>
    const AddConfigOutcome(added: 0, duplicates: 0, rejected: [], unstored: []);

Future<ImportedLink> _readLink(String text) async =>
    ImportedSubscription(text.trim());

AddConfigFlow _flow(_Tv tv) => AddConfigFlow(
  addSubscription:
      (url, {onCreated, cancelled}) async => const Err(ProviderNameEmpty()),
  deleteSubscription: (_) async => const Ok(null),
  addConfigs: _storeNothing,
  readLink: _readLink,
  openSendLink: tv.open,
);

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  Future<void> seed() async {
    await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            id: const Value(2),
            name: 'Spellbox VPN',
            kind: ProviderKind.subscription,
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: const Value(2),
            url: _subscriptionAddress,
          ),
        );
  }

  List<Override> overrides(List<ProviderWithServers> groups) => [
    appDatabaseProvider.overrideWithValue(db),
    subscriptionRepositoryProvider.overrideWithValue(
      SubscriptionRepository(db),
    ),
    configGroupsProvider.overrideWith((ref) => Stream.value(groups)),
  ];

  final ownServer = savedServer(5, 'Home router');
  final groups = [
    ProviderWithServers(provider: manualProvider, servers: [ownServer]),
    ProviderWithServers(
      provider: subscriptionProvider(2, 'Spellbox VPN'),
      servers: [
        savedServer(6, 'A', providerId: 2),
        savedServer(7, 'B', providerId: 2),
      ],
    ),
  ];

  Future<void> open(
    WidgetTester tester,
    AddConfigFlow flow, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    await seed();
    final host = await pumpPanelHost(
      tester,
      mode: mode,
      overrides: overrides(groups),
    );
    unawaited(showAddConfigPanel(host.context, flow: flow));
    await tester.pumpAndSettle();
  }

  Future<void> typeAddressAndCode(
    WidgetTester tester, {
    String address = '192.168.1.24:41873',
    String code = 'K7Q-M2X',
  }) async {
    await tester.enterText(find.byType(TextField).at(0), address);
    await tester.enterText(find.byType(TextField).at(1), code);
    await tester.pump();
  }

  /// Pumped by hand: a button's loader never settles.
  Future<void> connect(WidgetTester tester) async {
    await tester.tap(find.text(_labels.connect));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> openForm(WidgetTester tester, AddConfigFlow flow) async {
    await open(tester, flow);
    await tester.tap(find.text(_labels.sendToTv));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<GlitchButton>(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(GlitchButton),
            ),
          )
          .onPressed !=
      null;

  testWidgets('the link shows only while the field is empty', (tester) async {
    await open(tester, _flow(_Tv()));
    expect(find.text(_labels.sendToTv), findsOneWidget);

    await tester.enterText(find.byType(TextField), _subscriptionAddress);
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsOneWidget);
  });

  testWidgets('a flow without a way to send offers no link', (tester) async {
    final flow = AddConfigFlow(
      addSubscription:
          (url, {onCreated, cancelled}) async => const Err(ProviderNameEmpty()),
      deleteSubscription: (_) async => const Ok(null),
      addConfigs: _storeNothing,
      readLink: _readLink,
    );
    await open(tester, flow);
    expect(find.text(_labels.sendToTv), findsNothing);
  });

  group('a failure of the link', () {
    Future<void> expectOnField(
      WidgetTester tester, {
      required Result<SendLink, LinkFailure> answer,
      required int field,
      required String message,
    }) async {
      final tv = _Tv(answer);
      await openForm(tester, _flow(tv));
      await typeAddressAndCode(tester);
      await connect(tester);

      final fields = tester.widgetList<GlitchField>(find.byType(GlitchField));
      expect(fields.elementAt(field).message, message);
      expect(fields.elementAt(field).tone, GlitchFieldTone.error);
      expect(fields.elementAt(1 - field).message, isNull);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        '192.168.1.24:41873',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        'K7Q-M2X',
      );
      expect(find.text(_labels.connect), findsOneWidget);
    }

    testWidgets('a wrong code says how many tries are left, on Code', (
      tester,
    ) async {
      await expectOnField(
        tester,
        answer: const Err(LinkWrongCode(triesLeft: 2)),
        field: 1,
        message: _labels.wrongCode(n: 2),
      );
    });

    testWidgets('an expired code lands on Code', (tester) async {
      await expectOnField(
        tester,
        answer: const Err(LinkCodeExpired()),
        field: 1,
        message: _labels.codeExpiredHint,
      );
    });

    testWidgets('a TV not reached lands on Address', (tester) async {
      await expectOnField(
        tester,
        answer: const Err(LinkPeerNotReached()),
        field: 0,
        message: _labels.tvNotReached,
      );
    });

    testWidgets('editing the field clears its message', (tester) async {
      await openForm(
        tester,
        _flow(_Tv(const Err(LinkWrongCode(triesLeft: 1)))),
      );
      await typeAddressAndCode(tester);
      await connect(tester);
      expect(find.text(_labels.wrongCode(n: 1)), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2Y');
      await tester.pump();
      expect(find.text(_labels.wrongCode(n: 1)), findsNothing);
    });
  });

  testWidgets('Connect opens the link with the typed address and the code', (
    tester,
  ) async {
    final tv = _Tv();
    await openForm(tester, _flow(tv));
    expect(enabled(tester, _labels.connect), isFalse);

    await typeAddressAndCode(tester, code: 'k7qm2x');
    expect(enabled(tester, _labels.connect), isTrue);
    await connect(tester);

    expect(tv.opened, [(host: '192.168.1.24', port: 41873, code: 'K7QM2X')]);
    expect(find.text(_labels.to(name: isolatedName(_tvName))), findsOneWidget);
  });

  group('the choice', () {
    Future<FakeTv> reachChoice(WidgetTester tester) async {
      final tv = FakeTv();
      await openForm(tester, _flow(_Tv(Ok(tv))));
      await typeAddressAndCode(tester);
      await connect(tester);
      return tv;
    }

    testWidgets('lists subscriptions with their server count and own servers', (
      tester,
    ) async {
      await reachChoice(tester);
      expect(find.text('Spellbox VPN'), findsOneWidget);
      expect(find.text('2 servers'), findsOneWidget);
      expect(find.text('Home router'), findsOneWidget);
    });

    testWidgets('Send is disabled until one config is chosen', (tester) async {
      await reachChoice(tester);
      expect(enabled(tester, _labels.send), isFalse);

      await tester.tap(find.text('Home router'));
      await tester.pump();
      expect(enabled(tester, _labels.send), isTrue);
    });

    testWidgets('a subscription sends its address', (tester) async {
      final tv = await reachChoice(tester);
      await tester.tap(find.text('Spellbox VPN'));
      await tester.pump();
      await tester.tap(find.text(_labels.send));
      await tester.pumpAndSettle();

      expect(tv.received, [_subscriptionAddress]);
    });

    testWidgets('an own server sends its link', (tester) async {
      final tv = await reachChoice(tester);
      await tester.tap(find.text('Home router'));
      await tester.pump();
      await tester.tap(find.text(_labels.send));
      await tester.pumpAndSettle();

      expect(tv.received, hasLength(1));
      expect(tv.received.single, startsWith('vless://'));
      expect(tv.received.single, contains('Home%20router'));
    });

    testWidgets('the sent state names the TV and what went', (tester) async {
      await reachChoice(tester);
      await tester.tap(find.text('Home router'));
      await tester.pump();
      await tester.tap(find.text(_labels.send));
      await tester.pumpAndSettle();

      expect(
        find.text(_labels.sentTo(name: isolatedName(_tvName))),
        findsOneWidget,
      );
      expect(find.text('Home router'), findsOneWidget);
      expect(find.text(_labels.pressAddOnTv), findsOneWidget);
      expect(find.byIcon(_icons.sent), findsOneWidget);
      expect(
        find.text(AppLocale.en.translations.addConfig.done),
        findsOneWidget,
      );
    });

    testWidgets(
      'a TV that closes meanwhile returns to the form, code expired',
      (tester) async {
        final tv = await reachChoice(tester);
        tv.endFromTv();
        await tester.pumpAndSettle();

        expect(find.text(_labels.codeExpiredHint), findsOneWidget);
        expect(find.text(_labels.connect), findsOneWidget);
      },
    );

    testWidgets('a config over the limit says so and stays unsent', (
      tester,
    ) async {
      final tv = FakeTv(sendResult: const Err(LinkPayloadTooLarge()));
      await openForm(tester, _flow(_Tv(Ok(tv))));
      await typeAddressAndCode(tester);
      await connect(tester);
      await tester.tap(find.text('Home router'));
      await tester.pump();
      await tester.tap(find.text(_labels.send));
      await tester.pumpAndSettle();

      expect(find.text(_labels.tooLarge), findsOneWidget);
      expect(tv.closed, isFalse);
      expect(enabled(tester, _labels.send), isFalse);
    });
  });

  testWidgets('going back to step 1 closes the connection', (tester) async {
    final tv = FakeTv();
    await openForm(tester, _flow(_Tv(Ok(tv))));
    await typeAddressAndCode(tester);
    await connect(tester);
    expect(tv.closed, isFalse);

    await tester.tap(find.byIcon(_icons.back));
    await tester.pumpAndSettle();

    expect(tv.closed, isTrue);
    expect(find.text(_labels.sendToTv), findsOneWidget);
  });

  testWidgets('closing the container closes the connection', (tester) async {
    final tv = FakeTv();
    final flow = _flow(_Tv(Ok(tv)));
    await openForm(tester, flow);
    await typeAddressAndCode(tester);
    await connect(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(tv.closed, isTrue);
  });

  testWidgets('the desktop drawer holds the same step', (tester) async {
    final tv = FakeTv();
    await open(tester, _flow(_Tv(Ok(tv))), mode: ShellMode.desktopSimple);
    await tester.tap(find.text(_labels.sendToTv));
    await tester.pumpAndSettle();
    await typeAddressAndCode(tester);
    await connect(tester);

    expect(find.text(_labels.to(name: isolatedName(_tvName))), findsOneWidget);
  });
}
