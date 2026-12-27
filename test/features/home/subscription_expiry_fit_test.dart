// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/l10n/subscription_text.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/core/ui/subscriptions_footer.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/features/home/presentation/subscription_summary.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

const _longName = 'A provider with a very long display name';

/// The status words that take the most room: a dated expiry, a refill date and
/// a count of days.
const _deadlines = <SubscriptionDeadline>[
  DeadlineOnDate(
    dateLabel: '24.10.2027',
    kind: DeadlineKind.expiry,
    tone: DeadlineTone.calm,
  ),
  DeadlineOnDate(
    dateLabel: '12.08',
    kind: DeadlineKind.refill,
    tone: DeadlineTone.calm,
  ),
  DeadlineCountdown(
    unit: CountdownUnit.minutes,
    count: 22,
    tone: DeadlineTone.danger,
  ),
];

SubscriptionStatus _status(SubscriptionDeadline deadline) => SubscriptionStatus(
  providerName: _longName,
  usage: const SubscriptionUsage(used: 36 * gb ~/ 5, total: 20 * gb),
  deadline: deadline,
);

bool _cut(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).didExceedMaxLines;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required AppLocale locale,
  ShellMode mode = ShellMode.desktopAdvanced,
  double scale = 1,
  List<Override> overrides = const [],
}) => pumpScreen(
  tester,
  Align(alignment: Alignment.topLeft, child: Material(child: child)),
  mode: mode,
  locale: locale,
  scale: scale,
  overrides: overrides,
);

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocale.values) {
    late Translations$subscription$en labels;
    setUp(() async {
      labels = (await locale.build()).subscription;
    });

    for (final scale in [1.0, 1.5]) {
      testWidgets(
        'the footer shows every status word whole in ${locale.languageCode} at '
        '$scale',
        (tester) async {
          final statuses = [
            for (final deadline in _deadlines) _status(deadline),
          ];
          await _pump(
            tester,
            SizedBox(
              width: AdvancedHome.detailsWidth * scale,
              child: SubscriptionsFooter(
                rows: SubscriptionsFooterRows.of(statuses),
                onManageAll: () {},
              ),
            ),
            locale: locale,
            scale: scale,
          );

          for (final deadline in _deadlines) {
            final word = deadline.localized(labels, DeadlineSlot.note);
            expect(find.text(word), findsOneWidget);
            expect(_cut(tester, word), isFalse, reason: word);
          }
        },
      );
    }

    testWidgets('a row of a narrow phone picker shows the count whole in '
        '${locale.languageCode}', (tester) async {
      final count = labels.expiresIn.minutes(n: 22);
      await _pump(
        tester,
        SizedBox(
          width: 288,
          child: ProviderChoiceRow(
            name: _longName,
            fact: ProviderFactCaption(
              fact: (text: count, tone: DeadlineTone.danger, wraps: true),
            ),
            pingMilliseconds: 1234,
            menuItems: const [],
            onOpen: () {},
          ),
        ),
        locale: locale,
        mode: ShellMode.mobile,
      );
      expect(_cut(tester, count), isFalse);
    });

    testWidgets('the summary of a spent plan shows its count whole at large '
        'text in ${locale.languageCode}', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final now = DateTime(2026, 8, 1, 12);
      await _pump(
        tester,
        SizedBox(
          width: 358,
          child: SubscriptionSummary(
            group: const ProviderGroupKey(1),
            subscription: subscriptionWithProvider(
              trafficTotal: 20 * gb,
              trafficDown: 20 * gb,
              expiresAt: now.add(const Duration(minutes: 22)),
            ),
            serverCount: 30,
            onMeasurePings: () {},
            refreshing: false,
            onRefresh: () {},
          ),
        ),
        locale: locale,
        mode: ShellMode.mobile,
        overrides: [clockProvider.overrideWithValue(() => now)],
      );
      expect(tester.takeException(), isNull);
      expect(_cut(tester, labels.expiresIn.minutes(n: 22)), isFalse);
    });

    testWidgets('the footer beside the table at its narrowest names the '
        'provider and shows its count whole in ${locale.languageCode}', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width:
              AdvancedHome.connectSlotWidth * 1.5 +
              2 * const GlitchMetrics(scale: 1.5).spacingMd,
          child: SubscriptionsFooter(
            rows: SubscriptionsFooterRows.of(
              [
                for (final deadline in _deadlines) ...[
                  _status(deadline),
                  SubscriptionStatus(
                    providerName: _longName,
                    usage: const SubscriptionUsage(used: 0, total: null),
                    deadline: deadline,
                  ),
                ],
              ].reversed.take(3).toList(),
            ),
            onManageAll: () {},
          ),
        ),
        locale: locale,
        scale: 1.5,
      );
      expect(tester.takeException(), isNull);
      final count = find.text(labels.expiresIn.minutes(n: 22));
      expect(count, findsNWidgets(2));
      for (final paragraph in tester.renderObjectList<RenderParagraph>(count)) {
        expect(paragraph.didExceedMaxLines, isFalse);
      }
      for (final name in tester.renderObjectList<RenderBox>(
        find.text(_longName),
      )) {
        expect(
          name.size.width,
          greaterThanOrEqualTo(SubscriptionsFooter.minimumNameWidth * 1.5),
        );
      }
    });

    testWidgets(
      'the phone line shows the status word whole in ${locale.languageCode}',
      (tester) async {
        for (final deadline in _deadlines) {
          await _pump(
            tester,
            SizedBox(
              width: 320,
              child: SubscriptionStatusBar(
                mode: ShellMode.mobile,
                status: _status(deadline),
              ),
            ),
            locale: locale,
            mode: ShellMode.mobile,
          );
          final word = deadline.localized(labels, DeadlineSlot.note);
          expect(_cut(tester, word), isFalse, reason: word);
        }
      },
    );

    testWidgets(
      'the simple bar shows the status word whole in ${locale.languageCode}',
      (tester) async {
        for (final deadline in _deadlines) {
          await _pump(
            tester,
            SubscriptionStatusBar(
              mode: ShellMode.desktopSimple,
              status: _status(deadline),
              sessionDuration: '00:12:34',
            ),
            locale: locale,
            mode: ShellMode.desktopSimple,
          );
          final word = deadline.localized(labels, DeadlineSlot.bar);
          expect(_cut(tester, word), isFalse, reason: word);
        }
      },
    );
  }
}
