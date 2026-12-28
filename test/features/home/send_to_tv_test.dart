// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/link_form.dart';
import 'package:glitch/core/utils/isolated_name.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/application/send_to_tv_flow.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_link_opener.dart';
import '../../support/fake_peer_name.dart';
import '../../support/fake_sending_link.dart';
import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/scan_flow.dart';

final _labels = AppLocale.en.translations.deviceLink;
const _icons = AppIcons();

const _subscriptionAddress = 'https://spellbox.io/sub/8f3ac91e2b7d';
const _tvName = defaultPeerName;

AddConfigFlow _flow(FakeLinkOpener<SendingLink> sender) =>
    stubFlow(openSender: sender.opener);

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('a link that opens after the step was left is closed', () async {
    final opening = Completer<Result<SendingLink, LinkFailure>>();
    final link = FakeSendingLink();
    final flow = SendToTvFlow(
      open:
          ({required address, required port, required code}) => opening.future,
    );
    flow.form.address.text = '192.168.1.24:41873';
    flow.form.code.text = 'K7Q-M2X';
    final connecting = flow.connect();

    await flow.leave();
    opening.complete(Ok(link));
    await connecting;
    await Future<void>.delayed(Duration.zero);

    expect(link.closed, isTrue);
    flow.dispose();
  });

  Future<void> seed() => seedSubscription(
    db,
    id: 2,
    name: 'Spellbox VPN',
    url: _subscriptionAddress,
  );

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
    await open(tester, _flow(FakeLinkOpener.sending()));
    expect(find.text(_labels.sendToTv), findsOneWidget);

    await tester.enterText(find.byType(TextField), _subscriptionAddress);
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsOneWidget);
  });

  testWidgets('the link follows whether the phone has configs', (tester) async {
    final configs = StreamController<List<ProviderWithServers>>();
    addTearDown(configs.close);
    configs.add(const []);
    final host = await pumpPanelHost(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        configGroupsProvider.overrideWith((ref) => configs.stream),
      ],
    );
    unawaited(
      showAddConfigPanel(host.context, flow: _flow(FakeLinkOpener.sending())),
    );
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsNothing);

    configs.add([
      ProviderWithServers(provider: manualProvider, servers: [ownServer]),
    ]);
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsOneWidget);

    configs.add([ProviderWithServers(provider: manualProvider, servers: [])]);
    await tester.pumpAndSettle();
    expect(find.text(_labels.sendToTv), findsNothing);
  });

  for (final locale in AppLocale.values) {
    for (final scale in [1.0, 1.25, 1.5]) {
      testWidgets('step 1 fits with the link (${locale.name}, $scale)', (
        tester,
      ) async {
        final flow = _flow(FakeLinkOpener.sending());
        await seed();
        final host = await pumpPanelHost(
          tester,
          locale: locale,
          scale: scale,
          overrides: overrides(groups),
        );
        unawaited(showAddConfigPanel(host.context, flow: flow));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text(locale.translations.deviceLink.sendToTv),
          findsOneWidget,
        );
      });
    }
  }

  testWidgets('a flow without a way to send offers no link', (tester) async {
    await open(tester, stubFlow());
    expect(find.text(_labels.sendToTv), findsNothing);
  });

  group('a failure of the link', () {
    Future<void> expectOnField(
      WidgetTester tester, {
      required Result<SendingLink, LinkFailure> answer,
      required LinkFormField field,
      required String message,
    }) async {
      final sender = FakeLinkOpener.sending(answer);
      await openForm(tester, _flow(sender));
      await typeAddressAndCode(tester);
      await connect(tester);

      GlitchField fieldOf(LinkFormField which) => tester.widget<GlitchField>(
        find.descendant(
          of:
              find
                  .ancestor(
                    of: find.text(switch (which) {
                      LinkFormField.address => _labels.address,
                      LinkFormField.code => _labels.code,
                    }),
                    matching: find.byType(Column),
                  )
                  .first,
          matching: find.byType(GlitchField),
        ),
      );
      final other = LinkFormField.values.singleWhere((one) => one != field);
      expect(fieldOf(field).message, message);
      expect(fieldOf(field).tone, GlitchFieldTone.error);
      expect(fieldOf(other).message, isNull);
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
        field: LinkFormField.code,
        message: _labels.wrongCode(n: 2),
      );
    });

    testWidgets('an expired code lands on Code', (tester) async {
      await expectOnField(
        tester,
        answer: const Err(LinkCodeExpired()),
        field: LinkFormField.code,
        message: _labels.codeExpiredHint,
      );
    });

    testWidgets('a TV not reached lands on Address', (tester) async {
      await expectOnField(
        tester,
        answer: const Err(LinkPeerNotReached()),
        field: LinkFormField.address,
        message: _labels.tvNotReached,
      );
      expect(find.text(_labels.sameNetwork), findsOneWidget);
    });

    testWidgets('only a TV not reached carries the network note', (
      tester,
    ) async {
      await openForm(
        tester,
        _flow(FakeLinkOpener.sending(const Err(LinkWrongCode(triesLeft: 2)))),
      );
      await typeAddressAndCode(tester);
      await connect(tester);
      expect(find.text(_labels.sameNetwork), findsNothing);
    });

    testWidgets('the third wrong code reads as an expired code', (
      tester,
    ) async {
      await expectOnField(
        tester,
        answer: const Err(LinkWrongCode(triesLeft: 0)),
        field: LinkFormField.code,
        message: _labels.codeExpiredHint,
      );
    });

    testWidgets('editing the field clears its message', (tester) async {
      await openForm(
        tester,
        _flow(FakeLinkOpener.sending(const Err(LinkWrongCode(triesLeft: 1)))),
      );
      await typeAddressAndCode(tester);
      await connect(tester);
      expect(find.text(_labels.wrongCode(n: 1)), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2Y');
      await tester.pump();
      expect(find.text(_labels.wrongCode(n: 1)), findsNothing);
    });
  });

  testWidgets('opens on empty fields with the focus in Address, and without a '
      'camera offers no scanner', (tester) async {
    await openForm(tester, _flow(FakeLinkOpener.sending()));

    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields.map((field) => field.controller!.text), ['', '']);
    expect(fields.first.focusNode?.hasFocus, isTrue);
    expect(enabled(tester, _labels.connect), isFalse);
    expect(find.text(AppLocale.en.translations.scanner.title), findsNothing);
  });

  testWidgets('Connect waits for an address that reads', (tester) async {
    final sender = FakeLinkOpener.sending();
    await openForm(tester, _flow(sender));

    await typeAddressAndCode(tester, address: '192.168.1.24');
    expect(enabled(tester, _labels.connect), isFalse);

    await tester.tap(find.text(_labels.connect), warnIfMissed: false);
    await tester.pump();
    expect(sender.opened, isEmpty);
    expect(find.text(_labels.tvNotReached), findsNothing);
  });

  testWidgets('Connect opens the link with the typed address and the code', (
    tester,
  ) async {
    final sender = FakeLinkOpener.sending();
    await openForm(tester, _flow(sender));
    expect(enabled(tester, _labels.connect), isFalse);

    await typeAddressAndCode(tester, code: 'k7qm2x');
    expect(enabled(tester, _labels.connect), isTrue);
    await connect(tester);

    expect(sender.opened, [
      (host: '192.168.1.24', port: 41873, code: 'K7QM2X'),
    ]);
    expect(find.text(_labels.to(name: isolatedName(_tvName))), findsOneWidget);
  });

  testWidgets('a TV that sent no name reads TV, with its host once (AM31)', (
    tester,
  ) async {
    final tv = FakeSendingLink(peerName: '');
    await openForm(tester, _flow(FakeLinkOpener.sending(Ok(tv))));
    await typeAddressAndCode(tester);
    await connect(tester);

    expect(
      find.text(_labels.to(name: isolatedName(_labels.tvName))),
      findsOneWidget,
    );
    expect(find.text('192.168.1.24'), findsOneWidget);
    expect(find.textContaining('41873'), findsNothing);

    await tester.tap(find.text('Home router'));
    await tester.pump();
    await tester.tap(find.text(_labels.send));
    await tester.pumpAndSettle();
    expect(
      find.text(_labels.sentTo(name: isolatedName(_labels.tvName))),
      findsOneWidget,
    );
  });

  group('the choice', () {
    Future<FakeSendingLink> reachChoice(WidgetTester tester) async {
      final tv = FakeSendingLink();
      await openForm(tester, _flow(FakeLinkOpener.sending(Ok(tv))));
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
        tv.endLink();
        await tester.pumpAndSettle();

        expect(find.text(_labels.codeExpiredHint), findsOneWidget);
        expect(find.text(_labels.connect), findsOneWidget);
      },
    );

    testWidgets('a link that breaks meanwhile is a connection lost, not an '
        'expired code', (tester) async {
      final tv = await reachChoice(tester);
      tv.endLink(const LinkClosed());
      await tester.pumpAndSettle();

      expect(find.text(_labels.connectionLost), findsOneWidget);
      expect(find.text(_labels.codeExpiredHint), findsNothing);
    });

    testWidgets('a store that cannot give the address up is reported', (
      tester,
    ) async {
      final tv = await reachChoice(tester);
      await db.delete(db.subscriptions).go();
      await tester.tap(find.text('Spellbox VPN'));
      await tester.pump();
      await tester.tap(find.text(_labels.send));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tv.received, isEmpty);
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(enabled(tester, _labels.send), isTrue);
    });

    testWidgets('a config whose row went is no longer chosen', (tester) async {
      final tv = FakeSendingLink();
      final flow = _flow(FakeLinkOpener.sending(Ok(tv)));
      await openForm(tester, flow);
      await typeAddressAndCode(tester);
      await connect(tester);
      await tester.tap(find.text('Home router'));
      await tester.pump();
      expect(enabled(tester, _labels.send), isTrue);

      flow.sendToTv!.retain({(kind: SendChoiceKind.subscription, id: 2)});
      await tester.pump();
      expect(flow.sendToTv!.choice, isNull);
      expect(enabled(tester, _labels.send), isFalse);
    });

    testWidgets('a config over the limit says so and stays unsent', (
      tester,
    ) async {
      final tv = FakeSendingLink(sendResult: const Err(LinkPayloadTooLarge()));
      await openForm(tester, _flow(FakeLinkOpener.sending(Ok(tv))));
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

  for (final bySystem in [false, true]) {
    testWidgets('${bySystem ? "the system's back" : '←'} to step 1 closes the '
        'connection', (tester) async {
      final tv = FakeSendingLink();
      await openForm(tester, _flow(FakeLinkOpener.sending(Ok(tv))));
      await typeAddressAndCode(tester);
      await connect(tester);
      expect(tv.closed, isFalse);

      if (bySystem) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byIcon(_icons.back));
      }
      await tester.pumpAndSettle();

      expect(tv.closed, isTrue);
      expect(find.text(_labels.sendToTv), findsOneWidget);
      expect(
        tester
            .state<EditableTextState>(find.byType(EditableText))
            .widget
            .focusNode
            .hasFocus,
        isTrue,
      );
    });
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      'going back with a field focused returns to step 1 (${mode.name})',
      (tester) async {
        final flow = _flow(FakeLinkOpener.sending());
        await open(tester, flow, mode: mode);
        await tester.tap(find.text(_labels.sendToTv));
        await tester.pumpAndSettle();
        await tester.showKeyboard(find.byType(TextField).at(0));
        await tester.enterText(find.byType(TextField).at(0), '192.168.1.24');
        await tester.pump();

        await tester.tap(find.byIcon(_icons.back));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text(_labels.sendToTv), findsOneWidget);
      },
    );
  }

  testWidgets('going back while connecting closes the link that arrives', (
    tester,
  ) async {
    final tv = FakeSendingLink();
    final answer = Completer<Result<SendingLink, LinkFailure>>();
    final flow = stubFlow(
      openSender:
          ({required address, required port, required code}) => answer.future,
    );
    await openForm(tester, flow);
    await typeAddressAndCode(tester);
    await tester.tap(find.text(_labels.connect));
    await tester.pump();

    await tester.tap(find.byIcon(_icons.back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    answer.complete(Ok(tv));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tv.closed, isTrue);
    expect(find.text(_labels.sendToTv), findsOneWidget);
  });

  testWidgets('a link from outside does not interrupt a filled step', (
    tester,
  ) async {
    final flow = _flow(FakeLinkOpener.sending());
    await openForm(tester, flow);
    await typeAddressAndCode(tester);
    flow.confirmIncoming(
      const IncomingSubscription(
        url: 'https://example.org/s',
        maskedAddress: 'example.org',
      ),
      replacing: false,
    );
    await tester.pumpAndSettle();

    expect(flow.step, AddConfigStep.sendToTv);
  });

  testWidgets('closing the container closes the connection', (tester) async {
    final tv = FakeSendingLink();
    final flow = _flow(FakeLinkOpener.sending(Ok(tv)));
    await openForm(tester, flow);
    await typeAddressAndCode(tester);
    await connect(tester);

    await tester.tapAt(const Offset(8, 60));
    await tester.pumpAndSettle();

    expect(find.text(_labels.sendToTv), findsNothing);
    expect(tv.closed, isTrue);
  });

  testWidgets('the desktop drawer holds the same step', (tester) async {
    final tv = FakeSendingLink();
    await open(
      tester,
      _flow(FakeLinkOpener.sending(Ok(tv))),
      mode: ShellMode.desktopSimple,
    );
    await tester.tap(find.text(_labels.sendToTv));
    await tester.pumpAndSettle();
    await typeAddressAndCode(tester);
    await connect(tester);

    expect(find.text(_labels.to(name: isolatedName(_tvName))), findsOneWidget);
  });

  testWidgets(
    'choice builds only the own-server rows in view and scrolls to the last',
    (tester) async {
      const count = 4000;
      final ownServers = [
        for (var index = 0; index < count; index++)
          savedServer(index + 1, 'own${index.toString().padLeft(4, '0')}'),
      ];
      final tv = FakeSendingLink();
      final flow = _flow(FakeLinkOpener.sending(Ok(tv)));
      final host = await pumpPanelHost(
        tester,
        overrides: overrides([
          ProviderWithServers(provider: manualProvider, servers: ownServers),
        ]),
      );
      unawaited(showAddConfigPanel(host.context, flow: flow));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      flow.openSendToTv();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final sendToTv = flow.sendToTv!;
      sendToTv.form.address.text = '192.168.1.24:41873';
      sendToTv.form.code.text = 'K7Q-M2X';
      await sendToTv.connect();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final rows = find.byType(RadioChoiceRow);
      final initialCount = rows.evaluate().length;
      expect(initialCount, greaterThan(0));
      final firstElement = tester.element(rows.first);
      final viewport =
          firstElement.findAncestorRenderObjectOfType<RenderViewportBase>()!;
      final stride =
          tester.renderObject<RenderBox>(rows.first).size.height +
          firstElement.tokens.metrics.listGap;
      final bound =
          ((viewport.size.height +
                      RenderAbstractViewport.defaultCacheExtent * 2) /
                  stride)
              .ceil() +
          6;
      expect(bound, lessThan(count ~/ 10));
      expect(initialCount, lessThan(bound));
      expect(find.text('own0000'), findsOneWidget);
      expect(find.text('own3999'), findsNothing);

      final position = Scrollable.of(firstElement).position;
      for (
        var step = 0;
        step < 30 && find.text('own3999').evaluate().isEmpty;
        step++
      ) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
      }
      expect(find.text('own3999'), findsOneWidget);
      expect(find.byType(RadioChoiceRow).evaluate().length, lessThan(bound));

      // Retreat past the cache and step to the last row with the keyboard.
      final retreat =
          viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;
      position.jumpTo(
        (position.maxScrollExtent - retreat).clamp(
          0.0,
          position.maxScrollExtent,
        ),
      );
      await tester.pump();
      expect(find.text('own3999'), findsNothing);

      final lastRow = tester.element(find.byType(RadioChoiceRow).last);
      final scope = Focus.maybeOf(lastRow, scopeOk: true)!.nearestScope!;
      FocusNode? node;
      for (final candidate in scope.traversalDescendants) {
        final ctx = candidate.context;
        if (ctx == null ||
            !candidate.canRequestFocus ||
            candidate.skipTraversal) {
          continue;
        }
        var inside = ctx == lastRow;
        if (!inside) {
          ctx.visitAncestorElements((ancestor) {
            if (ancestor == lastRow) {
              inside = true;
              return false;
            }
            return true;
          });
        }
        if (inside) {
          node = candidate;
          break;
        }
      }
      node!.requestFocus();
      await tester.pump();

      String? focusedName() {
        final ctx = FocusManager.instance.primaryFocus?.context;
        if (ctx == null) return null;
        RadioChoiceRow? row;
        ctx.visitAncestorElements((ancestor) {
          if (ancestor.widget case final RadioChoiceRow found) {
            row = found;
            return false;
          }
          return true;
        });
        return row?.name;
      }

      String? focused = focusedName();
      for (var step = 0; step < 50 && focused != 'own3999'; step++) {
        final before = focused;
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        for (
          var pump = 0;
          pump < 12 && (focused == null || focused == before);
          pump++
        ) {
          await tester.pump();
          focused = focusedName();
        }
      }
      expect(focused, 'own3999');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
