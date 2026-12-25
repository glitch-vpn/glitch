// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'android_device.dart';

/// The television's own screens, by the remote alone.
void main() {
  test(
    'by the remote a person adds a subscription, opens a site through it and '
    'disconnects',
    () async {
      final television = await AndroidDevice.attached(television: true);
      await television.install();
      await television.followSubscriptionLink();
      await television.choose(t.addConfig.submit);
      await television.choose(t.addConfig.done);

      await television.choose(t.accessibility.connect);
      expect(await television.siteOpens(), television.server.page);

      await television.choose(t.accessibility.disconnect);
      await television.vpnIsGone();
    },
  );
}
