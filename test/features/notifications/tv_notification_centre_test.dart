// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/shell/shell_controller.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/tv_app_update.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_inbox_card.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/link_warning.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/release_manifest.dart';
import 'package:glitch_vpn/data/updates/self_update_platform.dart';
import 'package:glitch_vpn/features/notifications/application/notices.dart';

import '../../support/fake_notice_push_texts.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';
import '../../support/tv_settings_harness.dart';

const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;
final _moment = DateTime(2026, 12, 3, 12);

NoticeItem _notice(
  int id, {
  Duration age = Duration.zero,
  bool secure = false,
  String? body,
}) => NoticeItem(
  id: id,
  kind: NoticeKind.announcement,
  providerId: secure ? 3 : 2,
  providerName: secure ? 'SecureNet VPN' : 'Glitch VPN',
  text: body ?? 'Provider news $id',
  arrivedAt: _moment.subtract(age),
  pushedAt: _moment,
);

class _NoticeStore extends NoticeRepository {
  _NoticeStore(this.database, this.items) : super(database);

  final AppDatabase database;
  final List<NoticeItem> items;
  final readIds = <int>{};
  final readBatches = <Set<int>>[];
  final dismissed = <int>{};
  final changes = StreamController<List<NoticeItem>>.broadcast();

  Stream<List<NoticeItem>> watch() async* {
    yield _visible;
    yield* changes.stream;
  }

  List<NoticeItem> get _visible => [
    for (final item in items)
      if (!dismissed.contains(item.id))
        readIds.contains(item.id)
            ? NoticeItem(
              id: item.id,
              kind: item.kind,
              arrivedAt: item.arrivedAt,
              providerId: item.providerId,
              providerName: item.providerName,
              text: item.text,
              version: item.version,
              readAt: _moment,
            )
            : item,
  ];

  void add(NoticeItem item) {
    items.insert(0, item);
    changes.add(_visible);
  }

  @override
  Future<Result<void, RepositoryFailure>> dismiss(Iterable<int> ids) async {
    dismissed.addAll(ids);
    changes.add(_visible);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> restore(Iterable<int> ids) async {
    dismissed.removeAll(ids);
    changes.add(_visible);
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> readMany(Iterable<int> ids) async {
    readBatches.add(ids.toSet());
    readIds.addAll(ids);
    if (!changes.isClosed) changes.add(_visible);
    return const Ok(null);
  }
}

Future<_NoticeStore> _open(
  WidgetTester tester,
  List<NoticeItem> items, {
  List<Override> overrides = const [],
}) async {
  final store = _NoticeStore(inMemoryStore(), items);
  addTearDown(store.changes.close);
  await pumpTvSettings(
    tester,
    db: store.database,
    noticesStream: store.watch(),
    extraOverrides: [
      noticeRepositoryProvider.overrideWithValue(store),
      noticeMomentProvider.overrideWithValue(_moment),
      ...overrides,
    ],
  );
  await pressKeys(tester, [_down, _down, _down]);
  expect(focusedSpot(), 'tv section SettingsSection.notifications');
  return store;
}

ProviderContainer _shellContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(HomeShell)));

Future<void> _pumpHome(WidgetTester tester, _NoticeStore store) async {
  addTearDown(store.changes.close);
  await pumpHomeOver(
    tester,
    root: const HomeShell(animate: false),
    db: store.database,
    noticesStream: store.watch(),
    extraOverrides: [
      noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      noticeRepositoryProvider.overrideWithValue(store),
    ],
  );
}

// The frame goldens cannot see which remote press activates a row or which
// notice ids are read, dismissed and restored.
void main() {
  setUpAll(() async {
    await loadAppFonts();
    await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  });

  testWidgets('arrows and channel keys walk the lazy history and Back climbs', (
    tester,
  ) async {
    final store = await _open(tester, [
      for (var id = 1; id <= 20; id++)
        _notice(id, age: Duration(hours: id < 4 ? 1 : 48 + id)),
      for (var id = 21; id <= 40; id++) _notice(id, age: Duration(days: id)),
    ]);
    await pressKeys(tester, [_right, _down, _down, _down]);
    expect(focusedSpot(), 'notice 1');
    expect(find.text('TODAY'), findsOneWidget);

    await pressKeys(tester, [LogicalKeyboardKey.channelUp]);
    await settleTv(tester);
    expect(focusedSpot(), 'notice 4');
    await pressKeys(tester, [for (var step = 0; step < 12; step++) _down]);
    await settleTv(tester);
    expect(focusedSpot(), 'notice 16');
    expect(find.text('THIS WEEK'), findsOneWidget);
    expectFocusAboveFade(tester);
    expectFocusOnScreen(topInset: 24);
    expect(find.byType(GlitchInboxCard).evaluate().length, lessThan(40));

    await pressKeys(tester, [LogicalKeyboardKey.channelDown]);
    await settleTv(tester);
    expect(focusedSpot(), 'notice 4');
    await pressBack(tester);
    expect(focusedSpot(), 'Provider');
    await pressBack(tester);
    expect(focusedSpot(), 'tv section SettingsSection.notifications');
    await pressKeys(tester, [_up]);
    expect(store.readIds, hasLength(40));
    expect(store.readBatches, hasLength(1));
  });

  testWidgets('Back returns to Provider from beyond the history cache', (
    tester,
  ) async {
    await _open(tester, [for (var id = 1; id <= 40; id++) _notice(id)]);
    await pressKeys(tester, [_right]);
    await downTo(tester, 'notice 40');
    await settleTv(tester);
    final node = FocusManager.instance.primaryFocus!;
    final position = Scrollable.of(node.context!).position;
    expect(position.extentBefore, greaterThan(4 * position.viewportDimension));
    await pressBack(tester);
    await settleTv(tester);
    expect(focusedSpot(), 'Provider');
  });

  testWidgets('passing the Notifications section leaves its notices unread', (
    tester,
  ) async {
    final store = await _open(tester, [_notice(1)]);
    expect(find.text('Provider news 1', findRichText: true), findsOneWidget);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'tv section SettingsSection.about');
    expect(store.readBatches, isEmpty);
  });

  testWidgets(
    'Mark all as read takes just the chosen provider and skips its disabled row',
    (tester) async {
      final store = await _open(tester, [_notice(1), _notice(2, secure: true)]);
      await pressKeys(tester, [_right, _select, _down, _select, _down]);
      expect(focusedSpot(), 'Mark all as read');
      await pressKeys(tester, [_select]);
      await settleTv(tester);
      expect(store.readBatches, [
        {1},
      ]);
      final markRead = find.widgetWithText(TvSettingsRow, 'Mark all as read');
      expect(tester.widget<TvSettingsRow>(markRead).enabled, isFalse);
      expect(focusedSpot(), 'Notification settings');
      await pressKeys(tester, [_up, _down]);
      expect(focusedSpot(), 'Notification settings');
    },
  );

  testWidgets('OK opens the new version once the update destination resolves', (
    tester,
  ) async {
    final installedFromPlay = Completer<bool>();
    await _open(
      tester,
      [
        NoticeItem(
          id: 1,
          kind: NoticeKind.newVersion,
          arrivedAt: _moment,
          version: '1.4.0',
        ),
      ],
      overrides: [
        installedFromPlayProvider.overrideWith((_) => installedFromPlay.future),
        selfUpdateSupportedProvider.overrideWithValue(false),
      ],
    );
    await pressKeys(tester, [_right]);
    await downTo(tester, 'notice 1');
    await pressKeys(tester, [_select]);
    await settleTv(tester);
    expect(find.text('Opens the release on GitHub.'), findsNothing);
    installedFromPlay.complete(false);
    await settleTv(tester);
    expect(find.text('Glitch VPN 1.4.0'), findsWidgets);
    expect(find.text('Opens the release on GitHub.'), findsOneWidget);
  });

  testWidgets(
    'OK on a new version opens the TV self-update window with its notes',
    (tester) async {
      await _open(
        tester,
        [
          NoticeItem(
            id: 1,
            kind: NoticeKind.newVersion,
            arrivedAt: _moment,
            version: '1.4.0',
            releaseNotes:
                const ReleaseManifest(
                  version: '1.4.0',
                  security: false,
                  play: false,
                  notes: {'en': 'Faster reconnect on Wi-Fi.'},
                ).storedNotes,
          ),
        ],
        overrides: [
          installedFromPlayProvider.overrideWith((_) async => false),
          selfUpdateSupportedProvider.overrideWithValue(true),
          selfUpdatePlatformProvider.overrideWithValue(
            _FakeSelfUpdatePlatform(),
          ),
        ],
      );
      await pressKeys(tester, [_right]);
      await downTo(tester, 'notice 1');
      await pressKeys(tester, [_select]);
      await settleTv(tester);

      expect(find.byType(TvSelfUpdateScreen), findsOneWidget);
      expect(find.text('Glitch VPN 1.4.0'), findsWidgets);
      expect(find.text('Faster reconnect on Wi-Fi.'), findsOneWidget);
    },
  );

  testWidgets('an installed version card on TV has no Update and ignores OK', (
    tester,
  ) async {
    // pumpScreen runs at appVersion 1.0.1.
    await _open(
      tester,
      [
        NoticeItem(
          id: 1,
          kind: NoticeKind.newVersion,
          arrivedAt: _moment,
          version: '1.0.1',
        ),
      ],
      overrides: [
        installedFromPlayProvider.overrideWith((_) async => false),
        selfUpdateSupportedProvider.overrideWithValue(true),
        selfUpdatePlatformProvider.overrideWithValue(_FakeSelfUpdatePlatform()),
      ],
    );
    await pressKeys(tester, [_right]);
    await downTo(tester, 'notice 1');
    final card = tester.widget<GlitchInboxCard>(find.byType(GlitchInboxCard));
    expect(card.action, isNull);

    await pressKeys(tester, [_select]);
    await settleTv(tester);
    expect(find.byType(TvSelfUpdateScreen), findsNothing);
    expect(find.text('Glitch VPN 1.0.1'), findsNothing);
  });

  testWidgets('the links inside a notice are stops and OK opens the QR screen', (
    tester,
  ) async {
    await _open(tester, [
      _notice(
        1,
        body:
            'Try **[News](https://example.com/news)** or [Help](https://example.com/help).',
      ),
      _notice(2),
    ]);
    await pressKeys(tester, [_right]);
    await downTo(tester, 'notice 1');
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'notice link');
    await pressKeys(tester, [_down, _down]);
    expect(focusedSpot(), 'notice 2');
    await pressKeys(tester, [_up]);
    expect(focusedSpot(), 'notice link');
    await pressKeys(tester, [_select]);
    expect(
      tester.widget<TvLinkWarning>(find.byType(TvLinkWarning)).link.address,
      'https://example.com/help',
    );
  });

  testWidgets('walking ↑ onto a freshly built card lands on its last link', (
    tester,
  ) async {
    await _open(tester, [
      for (var id = 1; id <= 40; id++)
        _notice(
          id,
          body:
              id == 5
                  ? 'Try [News](https://example.com/news) or [Help](https://example.com/help).'
                  : null,
        ),
    ]);
    await pressKeys(tester, [_right]);
    await downTo(tester, 'notice 40');
    await settleTv(tester);
    expect(find.textContaining('Help', findRichText: true), findsNothing);

    await tester.sendKeyDownEvent(_up);
    for (var step = 0; step < 34; step++) {
      await tester.sendKeyRepeatEvent(_up);
    }
    await tester.sendKeyUpEvent(_up);
    await settleTv(tester);

    expect(focusedSpot(), 'notice link');
    await pressKeys(tester, [_select]);
    expect(
      tester.widget<TvLinkWarning>(find.byType(TvLinkWarning)).link.address,
      'https://example.com/help',
    );
  });

  testWidgets('the provider choice applies on OK and Back keeps the choice', (
    tester,
  ) async {
    await _open(tester, [
      _notice(1),
      _notice(2, secure: true),
      NoticeItem(
        id: 3,
        kind: NoticeKind.newVersion,
        arrivedAt: _moment,
        version: '1.4.0',
      ),
    ]);
    await pressKeys(tester, [_right, _select]);
    expect(focusedSpot(), 'All providers');
    await pressKeys(tester, [_down, _down, _select]);
    expect(focusedSpot(), 'Provider');
    expect(find.text('SecureNet VPN'), findsWidgets);
    expect(find.text('New version'), findsNothing);
    expect(find.text('Provider news 1', findRichText: true), findsNothing);

    await pressKeys(tester, [_select, _up]);
    expect(focusedSpot(), 'Glitch VPN');
    await pressBack(tester);
    expect(focusedSpot(), 'Provider');
    expect(find.text('Provider news 2', findRichText: true), findsOneWidget);
  });

  testWidgets('Clear all gives Undo the D-pad and restores just its batch', (
    tester,
  ) async {
    final store = await _open(tester, [_notice(1), _notice(2, secure: true)]);
    await openTvNoticeSettings(tester);
    await downTo(tester, 'Clear all');
    await pressKeys(tester, [_select]);
    expect(store.dismissed, {1, 2});
    expect(focusedSpot(), 'toast action');

    store.add(_notice(3));
    await settleTv(tester);
    await pressKeys(tester, [_select]);
    expect(store.dismissed, isEmpty);
    expect(store.items.map((item) => item.id), [3, 1, 2]);
    expect(focusedSpot(), 'tv notification announcements');
    await pressBack(tester);
    expect(focusedSpot(), 'Notification settings');
  });

  testWidgets('Back from Undo lands on an enabled row and skips Clear all', (
    tester,
  ) async {
    await _open(tester, [_notice(1)]);
    await openTvNoticeSettings(tester);
    await downTo(tester, 'Clear all');
    await pressKeys(tester, [_select]);
    expect(focusedSpot(), 'toast action');
    await pressBack(tester);
    expect(focusedSpot(), 'tv notification announcements');
    final clear = find.widgetWithText(TvSettingsRow, 'Clear all');
    expect(tester.widget<TvSettingsRow>(clear).enabled, isFalse);
    await pressKeys(tester, [_down]);
    expect(focusedSpot(), 'tv notification announcements');
  });

  testWidgets('foreground arrivals show briefly without taking the D-pad', (
    tester,
  ) async {
    final store = _NoticeStore(inMemoryStore(), [_notice(1)]);
    await _pumpHome(tester, store);
    final focus = focusedSpot();
    expect(find.text('Provider news 1'), findsNothing);
    final arrived = _notice(2, secure: true);
    store.add(arrived);
    _shellContainer(tester).read(noticeArrivalsProvider).add([arrived]);
    await settleTv(tester);
    expect(find.text('Provider news 2'), findsOneWidget);
    expect(focusedSpot(), focus);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Provider news 2'), findsNothing);
  });

  testWidgets('several arrivals raise one TV toast naming their providers', (
    tester,
  ) async {
    await _pumpHome(tester, _NoticeStore(inMemoryStore(), []));
    final focus = focusedSpot();
    _shellContainer(
      tester,
    ).read(noticeArrivalsProvider).add([_notice(1), _notice(2, secure: true)]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('2 new notifications'), findsOneWidget);
    expect(find.text('Glitch VPN, SecureNet VPN'), findsOneWidget);
    expect(focusedSpot(), focus);
  });

  testWidgets('an arrival appears in the open TV centre without a toast', (
    tester,
  ) async {
    final store = _NoticeStore(inMemoryStore(), [_notice(1)]);
    await _pumpHome(tester, store);
    final container = _shellContainer(tester);
    container
        .read(shellControllerProvider.notifier)
        .select(ShellDestination.settings);
    await settleTv(tester);
    await pressKeys(tester, [_down, _down, _down, _right]);
    expect(focusedSpot(), 'Provider');
    final arrived = _notice(2, secure: true);
    store.add(arrived);
    container.read(noticeArrivalsProvider).add([arrived]);
    await settleTv(tester);
    expect(find.text('Provider news 2', findRichText: true), findsOneWidget);
    expect(find.byType(GlitchToast), findsNothing);
  });

  testWidgets('an arrival raises a toast in TV notification sub-levels', (
    tester,
  ) async {
    final store = _NoticeStore(inMemoryStore(), [_notice(1)]);
    await _pumpHome(tester, store);
    final container = _shellContainer(tester);
    container
        .read(shellControllerProvider.notifier)
        .select(ShellDestination.settings);
    await settleTv(tester);
    await pressKeys(tester, [_down, _down, _down, _right]);
    expect(focusedSpot(), 'Provider');

    // TV135: Provider filter.
    await pressKeys(tester, [_select]);
    expect(focusedSpot(), 'All providers');
    final arrivedInFilter = _notice(2, secure: true);
    store.add(arrivedInFilter);
    container.read(noticeArrivalsProvider).add([arrivedInFilter]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Provider news 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(GlitchToast), findsNothing);

    // Back to history, then TV131: Notification settings.
    await pressBack(tester);
    expect(focusedSpot(), 'Provider');
    await pressKeys(tester, [_down, _down, _select]);
    expect(focusedSpot(), 'tv notification updates');
    final arrivedInSettings = _notice(3, secure: true);
    store.add(arrivedInSettings);
    container.read(noticeArrivalsProvider).add([arrivedInSettings]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Provider news 3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(GlitchToast), findsNothing);

    // TV132: Announcements per provider.
    await downTo(tester, 'tv notification announcements');
    await pressKeys(tester, [_select]);
    expect(focusedSpot(), 'All providers');
    final arrivedInAnnouncements = _notice(4, secure: true);
    store.add(arrivedInAnnouncements);
    container.read(noticeArrivalsProvider).add([arrivedInAnnouncements]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Provider news 4'), findsOneWidget);
  });

  testWidgets('an arrival raises a toast over the TV link QR screen', (
    tester,
  ) async {
    final store = _NoticeStore(inMemoryStore(), [
      _notice(1, body: 'See [Help](https://example.com/help).'),
    ]);
    await _pumpHome(tester, store);
    final container = _shellContainer(tester);
    container
        .read(shellControllerProvider.notifier)
        .select(ShellDestination.settings);
    await settleTv(tester);
    await pressKeys(tester, [_down, _down, _down, _right]);
    await downTo(tester, 'notice 1');
    await pressKeys(tester, [_down, _select]);
    expect(find.byType(TvLinkWarning), findsOneWidget);

    final arrivedOnQr = _notice(2, secure: true);
    store.add(arrivedOnQr);
    container.read(noticeArrivalsProvider).add([arrivedOnQr]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
    expect(find.text('Provider news 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(GlitchToast), findsNothing);

    await pressBack(tester);
    await settleTv(tester);
    expect(find.byType(TvLinkWarning), findsNothing);
    final arrivedOnHistory = _notice(3, secure: true);
    store.add(arrivedOnHistory);
    container.read(noticeArrivalsProvider).add([arrivedOnHistory]);
    await settleTv(tester);
    expect(find.byType(GlitchToast), findsNothing);
  });
}

class _FakeSelfUpdatePlatform implements SelfUpdatePlatform {
  @override
  Future<List<String>> supportedAbis() async => const ['arm64-v8a'];

  @override
  Future<bool> canRequestPackageInstalls() async => true;

  @override
  Future<bool> openInstallSettings() async => true;

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async =>
      ApkInstallOutcome.installed;

  @override
  Future<void> setWasConnected(bool wasConnected) async {}

  @override
  Future<bool> takeWasConnected() async => false;

  @override
  Future<void> markReconnectDone() async {}
}
