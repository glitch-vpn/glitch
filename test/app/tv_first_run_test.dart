// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/l10n/provider_name.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/features/home/application/config_file_picker.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/pool_pane_head.dart';
import 'package:glitch/features/home/presentation/tv/tv_subscription_details.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_no_servers_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fake_listening_link.dart';
import '../support/fake_os_link_source.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/no_servers_store.dart';
import '../support/pump_screen.dart';
import '../support/subscription_details_fixture.dart';
import '../support/tv_add_harness.dart';
import '../support/tv_harness.dart';

final _t = AppLocale.en.translations;

const _name = 'Example';

ProviderWithServers _subscription({bool empty = false}) => ProviderWithServers(
  provider: subscriptionProvider(7, _name),
  servers: empty ? const [] : [savedServer(1, 'Amsterdam 1', providerId: 7)],
);

final _own = ProviderWithServers(
  provider: manualProvider,
  servers: [savedServer(31, 'Home router', providerId: 1)],
);

const _timedOut = NoServers(
  NoServersReason.unreachable,
  failure: FetchFailure(FetchFailureKind.timeout),
);

/// The first fetch is the test's to land; an update answers [updateFails] and,
/// where it brings servers, [arrived].
class _Controller extends RecordingAddController {
  static var updateFails = false;
  static AddedSubscription? arrived;
  static final updated = <int>[];
  static void Function()? onUpdate;
  static Completer<void>? gate;

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
    bool Function()? isToldOnPage,
  }) async {
    updated.add(providerId);
    if (gate case final held?) await held.future;
    onUpdate?.call();
    return Ok(RefreshRefusals(fetchFailed: updateFails));
  }

  @override
  Future<AddedSubscription?> arrivedSubscription(int providerId) async =>
      arrived;
}

/// Answers after a frame, as the platform does: TV18 opens over the drawn step.
class _Picker extends FakeConfigFilePicker {
  _Picker() : super(const NothingPicked());

  @override
  Future<bool> canPick() =>
      Future.delayed(const Duration(milliseconds: 20), () => true);
}

class _Tv {
  _Tv(this.receiver, this.settings, this.groups, this.store);

  final FakeConfigReceiver receiver;
  final FirstRunSettings settings;
  final StreamController<List<ProviderWithServers>> groups;
  final NoServersStore store;

  /// What the subscription's last try came to; null is that servers came.
  set noServers(NoServers? noServers) =>
      store.row = subscriptionWithProvider(
        providerId: 7,
        providerName: _name,
        noServers: noServers,
      );
}

Future<_Tv> _pumpTv(
  WidgetTester tester, {
  List<ProviderWithServers> groups = const [],
  NoServers noServers = _timedOut,
  FakeOsLinkSource? links,
}) async {
  RecordingAddController.stored.clear();
  RecordingAddController.subscribed.clear();
  RecordingAddController.deleted.clear();
  RecordingAddController.firstFetch = Completer();
  _Controller.updateFails = false;
  _Controller.arrived = null;
  _Controller.updated.clear();
  _Controller.onUpdate = null;
  _Controller.gate = null;
  final receiver = FakeConfigReceiver();
  final stream = StreamController<List<ProviderWithServers>>()..add(groups);
  final store = NoServersStore(
    subscriptionWithProvider(
      providerId: 7,
      providerName: _name,
      noServers: noServers,
    ),
  );
  // Not awaited: a stream nobody listened to never finishes closing.
  addTearDown(() => unawaited(stream.close()));
  final settings = await pumpFirstRun(
    tester,
    mode: ShellMode.television,
    links: links,
    groupsStream: stream.stream,
    noServersStore: store,
    home: const HomeShell(animate: false),
    overrides: [
      configFilePickerProvider.overrideWithValue(_Picker()),
      configReceiverOpenerProvider.overrideWithValue(receiver.opener),
      receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
      pastedLinkReaderProvider.overrideWithValue(readLinkAtOnce),
      homeControllerProvider.overrideWith(_Controller.new),
      detailsOverride(spellboxDetails(providerId: 7)),
    ],
  );
  await pumpFrames(tester);
  return _Tv(receiver, settings, stream, store);
}

Future<void> _ok(WidgetTester tester) async {
  await pressKeys(tester, [LogicalKeyboardKey.select]);
  await settleTv(tester);
}

Future<void> _land(WidgetTester tester, _Tv tv) async {
  tv.groups.add([_subscription()]);
  landFirstFetch(
    added: const AddedSubscription(providerId: 7, name: _name, serverCount: 1),
  );
  await settleTv(tester);
}

/// Holds the next Update until [_Controller.gate] completes; it brings the
/// subscription one server.
void _holdUpdate(_Tv tv) {
  _Controller.gate = Completer();
  _Controller.arrived = const AddedSubscription(
    providerId: 7,
    name: _name,
    serverCount: 1,
  );
  _Controller.onUpdate = () => tv.groups.add([_subscription()]);
}

Future<void> _landUpdate(WidgetTester tester) async {
  _Controller.gate!.complete();
  await settleTv(tester);
}

/// The `glitch://` link a subscription's page offers, opened on the TV.
Future<void> _openImportLink(
  WidgetTester tester,
  FakeOsLinkSource links,
) async {
  links.controller.add(
    'glitch://import/${base64Encode(utf8.encode(tvAddedLink))}',
  );
  await settleTv(tester);
  // A link from outside takes no input until it has settled.
  await tester.pump(const Duration(seconds: 2));
  await settleTv(tester);
}

Future<void> _failFetch(WidgetTester tester, _Tv tv) async {
  tv.groups.add([_subscription(empty: true)]);
  RecordingAddController.firstFetch.complete(
    const Ok(FirstFetchFailed(7, _timedOut)),
  );
  await settleTv(tester);
}

/// Home on [tile]'s list with the D-pad on Connect, the first run done.
void _expectHomeOn(WidgetTester tester, _Tv tv, String tile) {
  expect(tv.settings.done, isTrue);
  expect(find.text(_t.onboarding.addServers.title), findsNothing);
  expect(
    find.descendant(of: find.byType(PoolPaneHead), matching: find.text(tile)),
    findsOneWidget,
  );
  expect(focusedSpot(), const TvSpot(TvZone.connect).toString());
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'a subscription from the phone ends the first run on its list',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
      await _ok(tester);
      await _land(tester, tv);

      expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      expect(tv.settings.done, isFalse);
      expect(focusedSpot(), _t.addConfig.done);
      await _ok(tester);

      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    'a link of a subscription saved before is not called an added one',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      landFirstFetch(
        added: const AddedSubscription(
          providerId: 5,
          name: _name,
          serverCount: 1,
        ),
      );
      await settleTv(tester);

      expect(find.text(_t.subscriptionDetails.title), findsOneWidget);
      expect(find.text(_t.addConfig.addedTitle), findsNothing);
    }),
  );

  testWidgets(
    'a subscription typed on the TV ends it the same way',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await _ok(tester);
      await openTypeLink(tester);
      await enterLink(tester, tvAddedLink);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settleTv(tester);
      await _ok(tester);
      await _land(tester, tv);
      await _ok(tester);

      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    'an own server opens Home with a toast',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvReceivedAmneziaConfig);
      await _ok(tester);
      tv.groups.add([_own]);
      await settleTv(tester);

      _expectHomeOn(tester, tv, providerDisplayName(_t, manualProvider));
      expect(find.text(_t.addConfig.added(count: 1)), findsOneWidget);
    }),
  );

  testWidgets(
    'a failed load that is kept stands over the step with Update',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
      await _ok(tester);
      await _failFetch(tester, tv);
      expect(focusedSpot(), _t.appUpdate.tryAgain);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), _t.appUpdate.later);
      await _ok(tester);

      expect(find.text(_name), findsOneWidget);
      expect(find.text(_t.subscription.noServers.unreachable), findsOneWidget);
      expect(focusedSpot(), _t.serverSelection.update);
      expect(find.text(_t.common.skip), findsOneWidget);
      expect(tv.settings.done, isFalse);

      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(focusedSpot(), _t.onboarding.otherWays);
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(focusedSpot(), _t.serverSelection.update);
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(focusedSpot(), _t.common.skip);
    }),
  );

  testWidgets(
    "a try of the app's own shows on the row and brings Home",
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);
      expect(find.text(_t.subscription.noServers.unreachable), findsOneWidget);

      tv.store.fetching = {7};
      await settleTv(tester);
      expect(find.text(_t.subscription.updating), findsOneWidget);
      expect(focusedSpot(), _t.serverSelection.update);
      await _ok(tester);
      expect(_Controller.updated, isEmpty);

      tv.store.fetching = {};
      tv.noServers = const NoServers(NoServersReason.offline);
      await settleTv(tester);
      expect(find.text(_t.common.noInternet), findsOneWidget);
      expect(focusedSpot(), _t.serverSelection.update);

      tv.noServers = null;
      tv.groups.add([_subscription()]);
      await settleTv(tester);
      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    "servers a try of the app's own brings show over the failed load",
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);
      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await _failFetch(tester, tv);

      tv.store.fetching = {7};
      await settleTv(tester);
      expect(find.text(_t.addConfig.fetching), findsOneWidget);
      expect(focusedSpot(), _t.appUpdate.tryAgain);

      _Controller.arrived = const AddedSubscription(
        providerId: 7,
        name: _name,
        serverCount: 1,
      );
      tv.store.fetching = {};
      tv.noServers = null;
      tv.groups.add([_subscription()]);
      await settleTv(tester);
      expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      expect(focusedSpot(), _t.addConfig.done);
      await _ok(tester);
      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    'Delete asks on Cancel, and leaves the D-pad on «Other ways»',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);

      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), _t.home.delete);
      await _ok(tester);
      expect(find.text(_t.home.confirmDelete.providerTitle), findsOneWidget);
      await _ok(tester);
      expect(find.text(_t.home.confirmDelete.providerTitle), findsNothing);
      expect(RecordingAddController.deleted, isEmpty);
      expect(focusedSpot(), _t.home.delete);

      await _ok(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      await _ok(tester);
      tv.groups.add(const []);
      await settleTv(tester);
      expect(RecordingAddController.deleted, [7]);
      expect(find.text(_name), findsNothing);
      expect(focusedSpot(), _t.onboarding.otherWays);
      expect(tv.receiver.opened, hasLength(1));
    }),
  );

  testWidgets(
    'Delete of one of two leaves the D-pad on Update of the other',
    (tester) => underAndroid(() async {
      final other = ProviderWithServers(
        provider: subscriptionProvider(8, 'Other'),
        servers: const [],
      );
      final tv = await _pumpTv(
        tester,
        groups: [_subscription(empty: true), other],
      );

      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      await _ok(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      await _ok(tester);
      tv.groups.add([other]);
      await settleTv(tester);

      expect(RecordingAddController.deleted, [7]);
      expect(focusedSpot(), _t.serverSelection.update);
    }),
  );

  testWidgets(
    'Update brings the servers to «Subscription added», then Home',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);
      expect(focusedSpot(), _t.serverSelection.update);

      _Controller.updateFails = true;
      _Controller.onUpdate =
          () => tv.noServers = const NoServers(NoServersReason.deviceLimit);
      await _ok(tester);
      expect(find.text(_t.subscription.noServers.deviceLimit), findsOneWidget);
      expect(focusedSpot(), _t.serverSelection.update);

      _Controller.updateFails = false;
      _Controller.arrived = const AddedSubscription(
        providerId: 7,
        name: _name,
        serverCount: 1,
      );
      _Controller.onUpdate = () => tv.groups.add([_subscription()]);
      await _ok(tester);
      expect(_Controller.updated, [7, 7]);
      expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      expect(tv.settings.done, isFalse);
      expect(focusedSpot(), _t.addConfig.done);
      await _ok(tester);

      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    'Update works on a second subscription while the first is asked',
    (tester) => underAndroid(() async {
      final other = ProviderWithServers(
        provider: subscriptionProvider(8, 'Other'),
        servers: const [],
      );
      await _pumpTv(tester, groups: [_subscription(empty: true), other]);
      _Controller.gate = Completer();
      await _ok(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(focusedSpot(), _t.serverSelection.update);
      await _ok(tester);

      expect(_Controller.updated, [7, 8]);
      _Controller.gate!.complete();
      await settleTv(tester);
    }),
  );

  testWidgets(
    'the summary being read stays until Done, and the second Update\'s follows',
    (tester) => underAndroid(() async {
      ProviderWithServers other({int servers = 0}) => ProviderWithServers(
        provider: subscriptionProvider(8, 'Other'),
        servers: [
          for (var index = 0; index < servers; index++)
            savedServer(80 + index, 'Other $index', providerId: 8),
        ],
      );
      final tv = await _pumpTv(
        tester,
        groups: [_subscription(empty: true), other()],
      );
      final first = _Controller.gate = Completer();
      await _ok(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      final second = _Controller.gate = Completer();
      await _ok(tester);
      expect(_Controller.updated, [7, 8]);

      _Controller.arrived = const AddedSubscription(
        providerId: 7,
        name: _name,
        serverCount: 1,
      );
      tv.groups.add([_subscription(), other()]);
      first.complete();
      await settleTv(tester);
      TvAddedSubscriptionDetails shown() =>
          tester.widget(find.byType(TvAddedSubscriptionDetails));
      expect(shown().added.providerId, 7);

      _Controller.arrived = const AddedSubscription(
        providerId: 8,
        name: 'Other',
        serverCount: 2,
      );
      tv.groups.add([_subscription(), other(servers: 2)]);
      second.complete();
      await settleTv(tester);
      expect(shown().added.providerId, 7);

      expect(focusedSpot(), _t.addConfig.done);
      await _ok(tester);
      expect(shown().added.providerId, 8);
      expect(tv.settings.done, isFalse);
      expect(focusedSpot(), _t.addConfig.done);
      await _ok(tester);
      expect(tv.settings.done, isTrue);
    }),
  );

  testWidgets(
    'closed with a server in, the next launch opens Home',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription()]);

      _expectHomeOn(tester, tv, _name);
      expect(tv.receiver.opened, isEmpty);
    }),
  );

  testWidgets(
    'closed with an empty subscription, it opens here again',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);

      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
      expect(find.text(_name), findsOneWidget);
      expect(focusedSpot(), _t.serverSelection.update);
      expect(tv.settings.done, isFalse);
    }),
  );

  testWidgets(
    'Back from the confirmation asks, then returns to the step',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await pressBack(tester);
      expect(find.text(_t.addConfig.exit.title), findsOneWidget);
      await tester.tap(find.text(_t.addConfig.exit.verb));
      await settleTv(tester);

      expect(focusedSpot(), _t.onboarding.otherWays);
      expect(find.text(_t.common.skip), findsOneWidget);
    }),
  );

  testWidgets(
    'Back on «Subscription added» is Done',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await _land(tester, tv);
      await pressBack(tester);

      _expectHomeOn(tester, tv, _name);
    }),
  );

  testWidgets(
    'Back from «Other ways» returns to the step',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await _ok(tester);
      expect(find.text(_t.navigation.home), findsNothing);
      await pressBack(tester);

      expect(focusedSpot(), _t.onboarding.otherWays);
      expect(tv.settings.done, isFalse);
    }),
  );

  testWidgets(
    'Back on a failed load keeps it and asks nothing',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await _failFetch(tester, tv);
      await pressBack(tester);

      expect(find.text(_t.addConfig.exit.title), findsNothing);
      expect(RecordingAddController.deleted, isEmpty);
      expect(focusedSpot(), _t.serverSelection.update);
    }),
  );

  testWidgets(
    'Skip with an empty subscription ends the first run',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);

      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
      await _ok(tester);

      expect(tv.settings.done, isTrue);
      expect(find.text(_t.subscription.noServers.unreachable), findsOneWidget);
      expect(focusedSpot(), TvNoServersBody.updateSpot.toString());
    }),
  );

  testWidgets(
    'an Update that lands under TV18 leaves the D-pad there',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);
      _holdUpdate(tv);
      await _ok(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      await _ok(tester);
      expect(focusedSpot(), _t.addConfig.tvReceiveFromPhone);

      await _landUpdate(tester);
      expect(focusedSpot(), _t.addConfig.tvReceiveFromPhone);
      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(focusedSpot(), _t.addConfig.tvImportFromFile);

      await pressBack(tester);
      await settleTv(tester);
      expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      expect(focusedSpot(), _t.addConfig.done);
    }),
  );

  testWidgets(
    'an Update that lands under a confirmation leaves OK on Add',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester, groups: [_subscription(empty: true)]);
      _holdUpdate(tv);
      await _ok(tester);
      await sendFromPhone(tester, tv.receiver, tvReceivedAmneziaConfig);
      expect(focusedSpot(), _t.addConfig.submit);

      await _landUpdate(tester);
      expect(focusedSpot(), _t.addConfig.submit);
      await _ok(tester);

      expect(RecordingAddController.stored, [tvReceivedAmneziaConfig]);
      expect(find.text(_t.addConfig.addedTitle), findsOneWidget);
      expect(focusedSpot(), _t.addConfig.done);
    }),
  );

  testWidgets(
    'a link from outside that is kept comes back to Update',
    (tester) => underAndroid(() async {
      final links = FakeOsLinkSource();
      final tv = await _pumpTv(tester, links: links);

      await _openImportLink(tester, links);
      await _ok(tester);
      await _failFetch(tester, tv);
      expect(focusedSpot(), _t.appUpdate.tryAgain);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), _t.appUpdate.later);
      await _ok(tester);

      expect(focusedSpot(), _t.serverSelection.update);
    }),
  );

  testWidgets(
    'the subscription landing under «Stop adding?» leaves the D-pad there',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await pressBack(tester);
      final asked = focusedSpot();
      expect(find.text(_t.addConfig.exit.title), findsOneWidget);

      await _land(tester, tv);
      expect(focusedSpot(), asked);
    }),
  );

  testWidgets(
    'a subscription the store drops late leaves the D-pad on «Other ways»',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await _failFetch(tester, tv);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      await _ok(tester);
      tv.groups.add(const []);
      await settleTv(tester);

      expect(focusedSpot(), _t.onboarding.otherWays);
    }),
  );

  testWidgets(
    '← on Later stays on Later',
    (tester) => underAndroid(() async {
      final tv = await _pumpTv(tester);

      await sendFromPhone(tester, tv.receiver, tvAddedLink);
      await _ok(tester);
      await _failFetch(tester, tv);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), _t.appUpdate.later);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(focusedSpot(), _t.appUpdate.tryAgain);
      await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(focusedSpot(), _t.appUpdate.later);
    }),
  );

  for (final empty in [false, true]) {
    testWidgets(
      'a phone that connects and leaves gives the D-pad back, empty: $empty',
      (tester) => underAndroid(() async {
        final tv = await _pumpTv(
          tester,
          groups: [if (empty) _subscription(empty: true)],
        );
        final held = focusedSpot();

        tv.receiver.latest.peerArrives('Pixel 8');
        await settleTv(tester);
        expect(focusedSpot(), _t.common.skip);

        tv.receiver.latest.peerArrives(null);
        await settleTv(tester);
        expect(focusedSpot(), held);
      }),
    );
  }
}
