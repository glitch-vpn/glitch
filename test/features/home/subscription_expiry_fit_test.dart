// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/l10n/subscription_text.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/core/ui/subscriptions_footer.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

const _longName = 'A provider with a very long display name';

/// The status words that take the most room: a dated expiry, a refill date and
/// a count of days.
const _deadlines = <SubscriptionDeadline>[
  DeadlineOnDate(
    dateLabel: '10.2027',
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
}) => pumpScreen(
  tester,
  Align(alignment: Alignment.topLeft, child: Material(child: child)),
  mode: mode,
  locale: locale,
  scale: scale,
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
                statuses: statuses,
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
