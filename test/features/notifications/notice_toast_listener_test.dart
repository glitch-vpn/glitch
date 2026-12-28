// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/features/notifications/presentation/notice_toast_listener.dart';

import '../../support/fake_notice_push_texts.dart';
import '../../support/pump_screen.dart';

NoticeItem _announcement(int id, String provider, String text) => NoticeItem(
  id: id,
  kind: NoticeKind.announcement,
  providerName: provider,
  text: text,
  arrivedAt: DateTime(2026, 8, 1),
);

void main() {
  setUpAll(loadAppFonts);

  Future<ProviderContainer> pump(WidgetTester tester) async {
    await pumpScreen(
      tester,
      NoticeToastListener(onTapped: (_) {}, child: const SizedBox.expand()),
      overrides: [
        noticePushTextsProvider.overrideWithValue(FakeNoticePushTexts()),
      ],
      // The toast counts down on a ticker.
      tickersEnabled: true,
    );
    return ProviderScope.containerOf(
      tester.element(find.byType(NoticeToastListener)),
    );
  }

  testWidgets('one arrival raises a toast with the notice\'s title and text', (
    tester,
  ) async {
    final container = await pump(tester);

    container.read(noticeArrivalsProvider).add([
      _announcement(1, 'SecureNet VPN', 'Maintenance on **Friday**'),
    ]);
    await tester.pump();
    await tester.pump();

    expect(find.text('SecureNet VPN'), findsOneWidget);
    expect(find.text('Maintenance on Friday'), findsOneWidget);
  });

  testWidgets('several arrivals raise one toast naming the providers', (
    tester,
  ) async {
    final container = await pump(tester);

    container.read(noticeArrivalsProvider).add([
      _announcement(1, 'Alpha', 'One'),
      _announcement(2, 'Beta', 'Two'),
    ]);
    await tester.pump();
    await tester.pump();

    expect(find.text('2 new notifications'), findsOneWidget);
    expect(find.text('Alpha, Beta'), findsOneWidget);
  });

  testWidgets('a solitary refusal wraps a wide provider name in the body', (
    tester,
  ) async {
    final container = await pump(tester);
    final name = List.filled(6, 'Provider').join(' ');
    container.read(noticeArrivalsProvider).add([
      NoticeItem(
        id: 4,
        providerId: 2,
        kind: NoticeKind.updateRefused,
        providerName: name,
        text: 'Refused',
        arrivedAt: DateTime(2026, 8, 1),
      ),
    ]);
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).body!.single.text,
      name,
    );
  });

  testWidgets('a solitary refusal with a wide name says why', (tester) async {
    final container = await pump(tester);
    container.read(noticeArrivalsProvider).add([
      NoticeItem(
        id: 4,
        providerId: 2,
        kind: NoticeKind.updateRefused,
        providerName: List.filled(6, 'Provider').join(' '),
        refusalReason: RefusalReason.deviceLimit,
        arrivedAt: DateTime(2026, 8, 1),
      ),
    ]);
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).title,
      'Device limit reached',
    );
  });

  final refused = NoticeItem(
    id: 4,
    kind: NoticeKind.updateRefused,
    providerName: 'Gamma',
    text: 'Refused',
    arrivedAt: DateTime(2026, 8, 1),
  );

  final securityVersion = NoticeItem(
    id: 5,
    kind: NoticeKind.newVersion,
    security: true,
    version: '1.4.1',
    text: 'Glitch 1.4.1 fixes a security issue',
    arrivedAt: DateTime(2026, 8, 1),
  );

  for (final (name, arrivals, frame) in [
    (
      'an announcement',
      [_announcement(1, 'Alpha', 'One')],
      GlitchToastType.info,
    ),
    (
      'several announcements',
      [_announcement(1, 'Alpha', 'One'), _announcement(2, 'Beta', 'Two')],
      GlitchToastType.info,
    ),
    ('a refused update', [refused], GlitchToastType.error),
    ('several refused updates', [refused, refused], GlitchToastType.info),
    (
      'a refused update beside a security version',
      [refused, securityVersion],
      GlitchToastType.error,
    ),
    (
      'an announcement with a refused update',
      [_announcement(1, 'Alpha', 'One'), refused],
      GlitchToastType.info,
    ),
  ]) {
    testWidgets('$name is framed as ${frame.name}', (tester) async {
      final container = await pump(tester);

      container.read(noticeArrivalsProvider).add(arrivals);
      await tester.pump();
      await tester.pump();

      expect(tester.widget<GlitchToast>(find.byType(GlitchToast)).type, frame);
    });
  }

  testWidgets('no toast while the centre is open', (tester) async {
    final container = await pump(tester);
    container.read(noticeCentreOpenProvider.notifier).opened();

    container.read(noticeArrivalsProvider).add([
      _announcement(1, 'SecureNet VPN', 'Maintenance'),
    ]);
    await tester.pump();
    await tester.pump();

    expect(find.text('SecureNet VPN'), findsNothing);

    container.read(noticeCentreOpenProvider.notifier).closed();
    container.read(noticeArrivalsProvider).add([
      _announcement(2, 'SecureNet VPN', 'Maintenance'),
    ]);
    await tester.pump();
    await tester.pump();

    expect(find.text('SecureNet VPN'), findsOneWidget);
  });

  testWidgets('a new version raises no toast, whatever else arrives', (
    tester,
  ) async {
    final container = await pump(tester);
    final version = NoticeItem(
      id: 3,
      kind: NoticeKind.newVersion,
      version: '1.4.0',
      text: 'Glitch 1.4.0 is available',
      arrivedAt: DateTime(2026, 8, 1),
    );

    container.read(noticeArrivalsProvider).add([version]);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('1.4.0'), findsNothing);
    expect(find.text('App'), findsNothing);

    container.read(noticeArrivalsProvider).add([
      version,
      _announcement(1, 'SecureNet VPN', 'Maintenance'),
    ]);
    await tester.pump();
    await tester.pump();
    expect(find.text('SecureNet VPN'), findsOneWidget);
    expect(find.text('2 new notifications'), findsNothing);
  });
}
