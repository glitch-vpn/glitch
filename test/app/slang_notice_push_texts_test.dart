// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/slang_notice_push_texts.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';

void main() {
  setUpAll(() => GlobalMaterialLocalizations.delegate.load(const Locale('en')));

  test('an ending notice counts the whole days left when it arrived', () {
    final end = DateTime.utc(2026, 12, 20, 12);
    String body(Duration before) =>
        const SlangNoticePushTexts()
            .of(
              NoticeItem(
                id: 1,
                kind: NoticeKind.subscriptionEnding,
                arrivedAt: end.subtract(before),
                providerName: 'Example VPN',
                endsAt: end,
              ),
            )
            .body;

    expect(
      body(const Duration(days: 3)),
      'This subscription ends in 3 days, on 20 December',
    );
    expect(
      body(const Duration(hours: 30)),
      'This subscription ends in 2 days, on 20 December',
    );
    expect(
      body(const Duration(hours: 20)),
      'This subscription ends in a day, on 20 December',
    );
  });
}
