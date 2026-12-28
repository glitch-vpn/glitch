// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/l10n/provider_fact_text.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/inline_name_field.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_list_head.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/features/home/presentation/provider_pick_sheet.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/share_server.dart';
import 'package:glitch/features/home/presentation/subscription_summary.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// The moment every date in these frames is counted from.
final _now = DateTime(2026, 8, 26, 13, 4);

Future<void> _pumpProviders(
  WidgetTester tester, {
  required List<ProviderWithServers> groups,
  Map<int, SubscriptionWithProvider> subscriptions = const {},
  ValueChanged<ChosenGroup>? onOpen,
  VoidCallback? onPicked,
  DateTime Function()? clock,
}) async {
  await pumpHome(
    tester,
    root: CustomScrollView(
      slivers: [
        ProviderChoiceBody(
          onOpen: onOpen ?? (_) {},
          onDetails: (_) {},
          onShare: (_) {},
          onSendToTv: (_) {},
          onPicked: onPicked ?? () {},
        ),
      ],
    ),
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        groups: groups,
        subscriptions: subscriptions,
      ),
      clockProvider.overrideWithValue(clock ?? () => _now),
    ],
  );
}

/// The home screen with the picker reached the way the user reaches it.
Future<void> _openPickerFromHome(
  WidgetTester tester, {
  required List<ProviderWithServers> groups,
  Map<int, SubscriptionWithProvider> subscriptions = const {},
  AppDatabase? db,
}) async {
  await pumpHome(
    tester,
    root: const HomeScreen(),
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        db: db,
        groups: groups,
        subscriptions: subscriptions,
      ),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  await tester.tap(find.byType(SelectServerButton));
  await pumpFrames(tester);
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  setUpAll(loadAppFonts);

  group('the provider choice', () {
    final answers = [
      (
        2,
        SubscriptionState.paymentRequired,
        _labels.serverSelection.meta.paymentRequired,
      ),
      (3, SubscriptionState.ended, _labels.subscription.updateRejected),
    ];
    ProviderWithServers providerWithServer(int id) => ProviderWithServers(
      provider: subscriptionProvider(id, 'Provider $id'),
      servers: [savedServer(id, 'Server $id', providerId: id)],
    );

    for (final (id, state, words) in answers) {
      for (final (other, used, days) in [
        ('server count', null, null),
        ('traffic', 5, null),
        ('low allowance', 17, null),
        ('spent allowance', 20, null),
        ('near end', null, 2),
        ('end this week', null, 6),
        ('distant end', null, 10),
        ('past end', 20, -1),
      ]) {
        final expected = switch ((days, used)) {
          (-1, _) => _labels.subscription.expired,
          (_, 20) when state == SubscriptionState.paymentRequired =>
            _labels.serverSelection.meta.trafficEnded,
          _ => words,
        };
        test('says $expected for $state with $other', () {
          final fact = providerFactText(
            _labels,
            group: providerWithServer(id),
            subscription: subscriptionWithProvider(
              providerId: id,
              state: state,
              trafficUp: used,
              trafficTotal: used == null ? null : 20,
              expiresAt: days == null ? null : _now.add(Duration(days: days)),
            ),
            now: _now,
          );
          expect(fact, (
            text: expected,
            tone: DeadlineTone.danger,
            wraps: expected == _labels.subscription.updateRejected,
          ));
        });
      }
    }

    for (final (surface, mode, open) in [
      ('sheet', ShellMode.mobile, showServerSelection),
      ('drawer', ShellMode.desktopSimple, showServerSelection),
      ('Play sheet', ShellMode.mobile, showProviderPick),
    ]) {
      testWidgets('the $surface shows and speaks the provider’s reply', (
        tester,
      ) async {
        final host = await pumpPanelHost(
          tester,
          mode: mode,
          overrides: homeOverrides(
            vpn: FakeVpnService(),
            groups: [for (final (id, _, _) in answers) providerWithServer(id)],
            subscriptions: {
              for (final (id, state, _) in answers)
                id: subscriptionWithProvider(providerId: id, state: state),
            },
          ),
        );
        unawaited(open(host.context));
        await pumpFrames(tester);
        expect(
          find.byType(mode.isDesktopScope ? GlitchDrawer : GlitchSheet),
          findsOneWidget,
        );
        for (final (_, _, words) in answers) {
          final caption = find.text(words);
          expect(caption, findsOneWidget);
          final text = tester.widget<Text>(caption);
          expect(
            text.maxLines,
            words == _labels.subscription.updateRejected ? 2 : 1,
          );
          expect(
            text.style?.color,
            tester.element(caption).tokens.colors.dangerFg,
          );
          final node = tester.getSemantics(caption);
          expect([node.label, node.value].join(' '), contains(words));
        }
      });
    }

    testWidgets('lists the provider picked from last first', (tester) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Old'),
            servers: [savedServer(2, 'B', providerId: 2)],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(
              3,
              'Recent',
              lastUsedAt: DateTime(2026, 8),
            ),
            servers: [savedServer(3, 'C', providerId: 3)],
          ),
        ],
      );

      expect(_top(tester, 'Recent'), lessThan(_top(tester, 'Old')));
      expect(
        _top(tester, _labels.serverSelection.myOwnServers),
        lessThan(_top(tester, 'Old')),
      );
    });

    testWidgets('turns an end over while the list is left open', (
      tester,
    ) async {
      var now = _now;
      await _pumpProviders(
        tester,
        clock: () => now,
        groups: [
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Near'),
            servers: [savedServer(2, 'B', providerId: 2)],
          ),
        ],
        subscriptions: {
          2: subscriptionWithProvider(
            providerId: 2,
            expiresAt: _now.add(const Duration(minutes: 2)),
          ),
        },
      );
      expect(find.text(_labels.subscription.expiresIn.minutes(n: 2)), findsOne);

      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text(_labels.subscription.expiresIn.minutes(n: 1)), findsOne);

      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text(_labels.subscription.expired), findsOne);
    });

    testWidgets('names the group of own configs as the design does', (
      tester,
    ) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      );

      expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
      expect(
        find.text(_labels.serverSelection.serverCount(n: 1)),
        findsOneWidget,
      );
    });

    testWidgets('says the one fact that matters about each provider', (
      tester,
    ) async {
      ConfigProvider provider(int id, String name) =>
          subscriptionProvider(id, name);
      SavedServer server(int id) => savedServer(id, 'S$id', providerId: id);

      await _pumpProviders(
        tester,
        groups: [
          for (final id in [2, 3, 4, 5])
            ProviderWithServers(
              provider: provider(id, 'P$id'),
              servers: [server(id)],
            ),
        ],
        subscriptions: {
          2: subscriptionWithProvider(
            providerId: 2,
            trafficUp: 20 * gb,
            trafficTotal: 20 * gb,
          ),
          3: subscriptionWithProvider(
            providerId: 3,
            trafficUp: 5 * gb,
            trafficTotal: 20 * gb,
            expiresAt: DateTime(2026, 8, 29),
          ),
          4: subscriptionWithProvider(
            providerId: 4,
            trafficUp: 17 * gb,
            trafficTotal: 20 * gb,
          ),
          5: subscriptionWithProvider(
            providerId: 5,
            trafficUp: (2.3 * gb).round(),
            trafficTotal: 30 * gb,
          ),
        },
      );

      expect(find.text(_labels.serverSelection.meta.trafficEnded), findsOne);
      expect(find.text(_labels.subscription.expiresIn.days(n: 2)), findsOne);
      expect(
        find.text(
          _labels.serverSelection.meta.traffic(
            used: '17',
            limit: '20',
            unit: 'GB',
          ),
        ),
        findsOne,
      );
      expect(
        find.text(
          _labels.serverSelection.meta.traffic(
            used: '2.3',
            limit: '30',
            unit: 'GB',
          ),
        ),
        findsOne,
      );
    });

    testWidgets('renames the group of own configs in its row, focused', (
      tester,
    ) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      );

      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.home.rename));
      await pumpFrames(tester);

      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(InlineNameField),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.focusNode.hasFocus, isTrue);
      expect(field.controller.text, _labels.serverSelection.myOwnServers);
    });

    testWidgets('opens the servers of the provider a row is tapped on', (
      tester,
    ) async {
      ChosenGroup? opened;
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [savedServer(2, 'B', providerId: 2)],
          ),
        ],
        onOpen: (provider) => opened = provider,
      );

      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      expect(opened, (
        key: const ProviderGroupKey(2),
        name: 'Remote',
        kind: ServerGroupKind.subscription,
      ));
    });

    /// K10 and K11 draw the search at rest; a focused one would raise the
    /// keyboard over half of the list on the phone.
    testWidgets('opens with the search unfocused and focuses it on a tap', (
      tester,
    ) async {
      await _openPickerFromHome(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      );

      final search = find.descendant(
        of: find.byType(GlitchSheet),
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(search).focusNode.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.tap(search);
      await pumpFrames(tester);

      expect(tester.widget<EditableText>(search).focusNode.hasFocus, isTrue);
    });

    testWidgets('draws a server name without invisible characters', (
      tester,
    ) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Ams\u200bter\u202edam')],
          ),
        ],
      );
      await tester.enterText(find.byType(TextField), 'dam');
      await pumpFrames(tester);

      expect(find.text('Amsterdam'), findsOneWidget);
      expect(find.text('Ams\u200bter\u202edam'), findsNothing);
    });

    testWidgets('searches every provider’s servers at once', (tester) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Amsterdam')],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: [
              savedServer(2, 'Amsterdam 2', providerId: 2),
              savedServer(3, 'Helsinki', providerId: 2),
            ],
          ),
        ],
      );
      expect(find.text(_labels.serverSelection.search.all), findsOne);

      await tester.enterText(find.byType(TextField), 'amster');
      await pumpFrames(tester);

      expect(find.text('Amsterdam'), findsOneWidget);
      expect(find.text('Amsterdam 2'), findsOneWidget);
      expect(find.text('Helsinki'), findsNothing);
      expect(find.text('Remote'), findsNothing);
    });

    testWidgets('a search that matches nothing says so', (tester) async {
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Amsterdam')],
          ),
        ],
      );

      await tester.enterText(find.byType(TextField), 'zzz');
      await pumpFrames(tester);

      expect(find.text(_labels.serverSelection.noResults), findsOneWidget);
      expect(find.text('Amsterdam'), findsNothing);
    });

    testWidgets('picks the server a search found and closes', (tester) async {
      var closed = false;
      await _pumpProviders(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Amsterdam'), savedServer(2, 'Helsinki')],
          ),
        ],
        onPicked: () => closed = true,
      );

      await tester.enterText(find.byType(TextField), 'helsinki');
      await pumpFrames(tester);
      await tester.tap(find.text('Helsinki'));
      await pumpFrames(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProviderChoiceBody)),
      );
      expect(container.read(homeControllerProvider).selection, isNotNull);
      expect(closed, isTrue);
    });
  });

  group('the Delete item of a provider', () {
    Future<void> openDeleteDialog(WidgetTester tester) async {
      final store = inMemoryStore();
      final group = await store
          .into(store.providers)
          .insertReturning(
            ProvidersCompanion.insert(
              name: 'Remote',
              kind: ProviderKind.subscription,
            ),
          );
      await _openPickerFromHome(
        tester,
        db: store,
        groups: [
          ProviderWithServers(
            provider: group,
            servers: [savedServer(1, 'A', providerId: group.id)],
          ),
        ],
      );
      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.home.delete));
      await pumpFrames(tester);
    }

    testWidgets('opens the dialog and deletes nothing itself', (tester) async {
      await openDeleteDialog(tester);

      expect(find.byType(GlitchDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GlitchDialog),
          matching: find.text('Remote'),
        ),
        findsOneWidget,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GlitchDialog)),
      );
      expect(
        await container.read(configRepositoryProvider).loadProviders(),
        hasLength(2),
      );
    });

    testWidgets('keeps the provider when the dialog is cancelled', (
      tester,
    ) async {
      await openDeleteDialog(tester);

      await tester.tap(
        find
            .descendant(
              of: find.byType(GlitchDialog),
              matching: find.byType(GlitchButton),
            )
            .first,
      );
      await pumpFrames(tester);

      expect(find.byType(GlitchDialog), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      expect(
        await container.read(configRepositoryProvider).loadProviders(),
        hasLength(2),
      );
    });
  });

  group('the Auto row across providers', () {
    // The fake service links xray alone.
    final groups = [
      ProviderWithServers(
        provider: manualProvider,
        servers: [savedServer(1, 'A', providerId: 1)],
      ),
      ProviderWithServers(
        provider: subscriptionProvider(2, 'Remote'),
        servers: [savedServer(2, 'B', providerId: 2)],
      ),
    ];

    testWidgets('sits above the providers without a strategy caption', (
      tester,
    ) async {
      await _pumpProviders(tester, groups: groups);

      expect(find.text(_labels.serverSelection.auto.title), findsOneWidget);
      expect(find.textContaining(_labels.balancer.leastping), findsNothing);
      expect(
        _top(tester, _labels.serverSelection.auto.title),
        lessThan(_top(tester, 'Remote')),
      );
    });

    testWidgets('is left out for a single server and while searching', (
      tester,
    ) async {
      await _pumpProviders(tester, groups: [groups.first]);
      expect(find.text(_labels.serverSelection.auto.title), findsNothing);

      await _pumpProviders(tester, groups: groups);
      await tester.enterText(find.byType(TextField), 'a');
      await pumpFrames(tester);
      expect(find.text(_labels.serverSelection.auto.title), findsNothing);
    });

    testWidgets('picks every provider and closes', (tester) async {
      await _openPickerFromHome(tester, groups: groups);

      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      expect(
        container.read(homeControllerProvider).selection,
        const SelectedAllProviders(),
      );
      expect(find.byType(GlitchSheet), findsNothing);
    });
  });

  group('the server choice', () {
    Future<void> openRemote(
      WidgetTester tester, {
      required List<SavedServer> servers,
      SubscriptionWithProvider? subscription,
    }) async {
      await _openPickerFromHome(
        tester,
        groups: [
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Remote'),
            servers: servers,
          ),
        ],
        subscriptions: {if (subscription != null) 2: subscription},
      );
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);
    }

    testWidgets('offers Share on an own server, and ← comes back to the list', (
      tester,
    ) async {
      await _openPickerFromHome(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'Own')],
          ),
        ],
      );
      await tester.tap(find.text(_labels.serverSelection.myOwnServers));
      await pumpFrames(tester);

      await tester.longPress(find.text('Own'));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.serverSelection.share));
      await pumpFrames(tester);

      expect(find.byType(ShareServerBody), findsOneWidget);
      expect(find.text(savedServer(1, 'Own').rawLink), findsOneWidget);

      await tester.tap(find.byIcon(const AppIcons().back));
      await pumpFrames(tester);
      expect(find.byType(ShareServerBody), findsNothing);
      expect(find.text('Own'), findsOneWidget);
    });

    testWidgets(
      'renames an own server with the name focused and the keyboard up',
      (tester) async {
        await _openPickerFromHome(
          tester,
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'Own')],
            ),
          ],
        );
        await tester.tap(find.text(_labels.serverSelection.myOwnServers));
        await pumpFrames(tester);
        await tester.longPress(find.text('Own'));
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.home.rename));
        await pumpFrames(tester);

        final field = tester.widget<EditableText>(
          find.descendant(
            of: find.byType(InlineNameField),
            matching: find.byType(EditableText),
          ),
        );
        expect(field.focusNode.hasFocus, isTrue);
        expect(tester.testTextInput.isVisible, isTrue);
        expect(field.controller.selection.baseOffset, 0);
        expect(field.controller.selection.extentOffset, 'Own'.length);
      },
    );

    testWidgets('has no menu, so no Share, on a remote server', (tester) async {
      await openRemote(tester, servers: [savedServer(1, 'A', providerId: 2)]);

      expect(find.byType(GlitchOptionsMenu), findsNothing);
    });

    testWidgets('lists the servers by ping under Auto', (tester) async {
      await openRemote(
        tester,
        servers: [
          savedServer(
            1,
            'Slow',
            providerId: 2,
          ).copyWith(lastPingMs: const Value(720)),
          savedServer(
            2,
            'Fast',
            providerId: 2,
          ).copyWith(lastPingMs: const Value(87)),
        ],
      );

      expect(find.text(_labels.serverSelection.auto.title), findsOneWidget);
      expect(find.textContaining(_labels.balancer.leastping), findsNothing);
      expect(_top(tester, 'Fast'), lessThan(_top(tester, 'Slow')));
    });

    testWidgets('picks Auto for the provider and closes', (tester) async {
      await openRemote(
        tester,
        servers: [
          savedServer(1, 'A', providerId: 2),
          savedServer(2, 'B', providerId: 2),
        ],
      );

      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      expect(
        container.read(homeControllerProvider).selection,
        SelectedBalancer.ofProvider(2),
      );
      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('searches inside the provider only', (tester) async {
      await openRemote(
        tester,
        servers: [
          savedServer(1, 'Amsterdam', providerId: 2),
          savedServer(2, 'Helsinki', providerId: 2),
        ],
      );
      expect(
        find.text(
          _labels.serverSelection.search.inProvider(provider: 'Remote'),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'amster');
      await pumpFrames(tester);

      expect(find.text('Amsterdam'), findsOneWidget);
      expect(find.text('Helsinki'), findsNothing);
      expect(find.text(_labels.serverSelection.auto.title), findsNothing);
    });

    testWidgets('a search inside the provider that matches nothing says so', (
      tester,
    ) async {
      await openRemote(
        tester,
        servers: [
          savedServer(1, 'Amsterdam', providerId: 2),
          savedServer(2, 'Helsinki', providerId: 2),
        ],
      );

      await tester.enterText(find.byType(TextField), 'zzz');
      await pumpFrames(tester);

      expect(find.text(_labels.serverSelection.noResults), findsOneWidget);
      expect(find.text('Amsterdam'), findsNothing);
      expect(find.text('Helsinki'), findsNothing);
    });

    testWidgets('has no summary for the group of own configs', (tester) async {
      await _openPickerFromHome(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      );
      await tester.tap(find.text(_labels.serverSelection.myOwnServers));
      await pumpFrames(tester);

      expect(find.byType(SubscriptionSummary), findsNothing);
    });

    testWidgets('heads the group of own configs with its count and the pulse', (
      tester,
    ) async {
      await _openPickerFromHome(
        tester,
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A'), savedServer(2, 'B')],
          ),
        ],
      );
      await tester.tap(find.text(_labels.serverSelection.myOwnServers));
      await pumpFrames(tester);

      expect(
        find.descendant(
          of: find.byType(ServerListHead),
          matching: find.text(_labels.serverSelection.serverCount(n: 2)),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(_labels.serverSelection.summary.checkPing),
        findsOneWidget,
      );
    });

    for (final bySystem in [false, true]) {
      testWidgets(
        "goes back to the providers by ${bySystem ? "the system's "
                "back, and closes by the next" : 'the back arrow'}",
        (tester) async {
          await openRemote(
            tester,
            servers: [savedServer(1, 'A', providerId: 2)],
          );

          if (bySystem) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.byIcon(const AppIcons().back));
          }
          await pumpFrames(tester);

          expect(find.text(_labels.serverSelection.chooseProvider), findsOne);

          await tester.binding.handlePopRoute();
          await pumpFrames(tester);
          expect(find.byType(GlitchSheet), findsNothing);
        },
      );
    }

    testWidgets('the providers stand where they were left', (tester) async {
      await _openPickerFromHome(
        tester,
        groups: [
          for (var id = 2; id < 42; id++)
            ProviderWithServers(
              provider: subscriptionProvider(id, 'Provider $id'),
              servers: [savedServer(id, 'S$id', providerId: id)],
            ),
        ],
      );
      await tester.drag(
        find.textContaining('Provider ').hitTestable().last,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      final row = find.textContaining('Provider ').hitTestable().at(2);
      final name = tester.widget<Text>(row).data!;
      final before = _top(tester, name);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text(_labels.serverSelection.chooseProvider), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_labels.serverSelection.chooseProvider), findsOne);
      expect(name, isNot('Provider 4'));
      expect(_top(tester, name), before);
    });

    for (final acrossProviders in [false, true]) {
      testWidgets('back from Share keeps the search and its place '
          '${acrossProviders ? "across providers" : "in My own servers"}', (
        tester,
      ) async {
        await _openPickerFromHome(
          tester,
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [
                savedServer(1, 'Other'),
                for (var id = 2; id < 42; id++) savedServer(id, 'Own $id'),
              ],
            ),
          ],
        );
        if (!acrossProviders) {
          await tester.tap(find.text(_labels.serverSelection.myOwnServers));
          await pumpFrames(tester);
        }
        await tester.enterText(find.byType(EditableText), 'Own');
        await pumpFrames(tester);
        await tester.drag(
          find.textContaining('Own ').hitTestable().last,
          const Offset(0, -900),
        );
        await tester.pumpAndSettle();
        final row = find.textContaining('Own ').hitTestable().at(2);
        final name = tester.widget<Text>(row).data!;
        final before = _top(tester, name);
        await tester.longPress(row);
        await pumpFrames(tester);
        await tester.tap(find.text(_labels.serverSelection.share));
        await pumpFrames(tester);

        await tester.binding.handlePopRoute();
        await pumpFrames(tester);

        expect(find.byType(ShareServerBody), findsNothing);
        expect(find.text(name), findsOneWidget);
        expect(_top(tester, name), before);
        await tester.drag(find.text(name), const Offset(0, 1200));
        await tester.pumpAndSettle();
        expect(find.text('Other'), findsNothing);
        expect(find.text('Own'), findsOneWidget);
        expect(
          find.text(_labels.serverSelection.chooseProvider),
          acrossProviders ? findsOneWidget : findsNothing,
        );
      });
    }
  });
}
