// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/link_form.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';

void main() {
  group('what a link failure reads as on the form', () {
    final readings = <String, (LinkFailure, Matcher)>{
      'LinkWrongCode with no tries left': (
        const LinkWrongCode(triesLeft: 0),
        isA<ExpiredCodeFailure>(),
      ),
      'LinkCodeExpired': (const LinkCodeExpired(), isA<ExpiredCodeFailure>()),
      'LinkAttemptsExhausted': (
        const LinkAttemptsExhausted(),
        isA<ExpiredCodeFailure>(),
      ),
      'LinkWrongCode with tries left': (
        const LinkWrongCode(triesLeft: 2),
        isA<WrongCodeFailure>(),
      ),
      'LinkClosed': (const LinkClosed(), isA<LinkCutFailure>()),
      'LinkPeerNotReached': (
        const LinkPeerNotReached(),
        isA<TvNotReachedFailure>(),
      ),
    };
    readings.forEach((name, reading) {
      test(name, () {
        expect(linkFormFailureOf(reading.$1), reading.$2);
      });
    });
  });
}
