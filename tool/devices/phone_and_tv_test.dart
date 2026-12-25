// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../fake_provider/server.dart';
import 'android_device.dart';

/// A phone and a television on one Wi-Fi.
void main() {
  test('a subscription sent from the phone arrives on a new television, which '
      'opens a site through it', () async {
    final phone = await AndroidDevice.attached(television: false);
    final television = await AndroidDevice.attached(television: true);
    await phone.install();
    await television.install();
    await phone.followSubscriptionLink();
    await phone.press(t.addConfig.submit);
    await phone.press(t.addConfig.done);

    await television.open();
    final address = await television.find(
      'its address on the network',
      (control) => RegExp(r'^[\d.]+:\d+$').hasMatch(control.label),
    );
    final code = await television.find(
      'the code',
      (control) => RegExp(r'^\w{3}-\w{3}$').hasMatch(control.label),
    );
    await phone.follow(
      'glitch://link/to-listener/${address.label}/'
      '${code.label.replaceAll('-', '')}',
    );
    await phone.press(t.deviceLink.connect);
    await phone.press(liveProviderTitle);
    await phone.press(t.deviceLink.send);

    await television.choose(t.addConfig.submit);
    await television.choose(t.addConfig.done);
    await television.choose(t.accessibility.connect);
    expect(await television.siteOpens(), television.server.page);
  });
}
