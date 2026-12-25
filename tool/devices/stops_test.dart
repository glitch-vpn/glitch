// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/plural_resolvers.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'android_device.dart';

/// The app ended by force while it writes, as Android or a person ends it, at
/// one moment of the write after another. GLITCH_STOPS says how many times.
void main() {
  final stops = int.parse(Platform.environment['GLITCH_STOPS'] ?? '100');

  for (final television in [false, true]) {
    test('on the ${television ? 'television' : 'phone'} every server is there '
        'after each of $stops stops while a subscription is written', () async {
      final device = await AndroidDevice.attached(television: television);
      await device.install();
      await applyPluralResolvers();
      await device.followSubscriptionLink();
      await _addAndFinish(device, television: television);
      _offer(device, 0);
      await device.press(t.serverSelection.updateAll);
      await _countIs(device, {_countOf(0)});

      // An answer changes every server and their number, so the number alone
      // says whether a stop came before the write was kept or after it.
      var kept = 0;
      var write = const Duration(seconds: 1);
      final before = <int>[];
      final after = <int>[];
      for (var stop = 1; stop <= stops; stop++) {
        final wait = write * ((stop % 10 + 1) / 8);
        final answered = device.answered.first;
        _offer(device, stop);
        await device.press(t.serverSelection.updateAll);
        await answered.timeout(patience);
        await device.stop(after: wait);
        await device.open();
        final count = await _countIs(device, {_countOf(kept), _countOf(stop)});
        final isKept = count == _countOf(stop);
        if (isKept) kept = stop;
        (isKept ? after : before).add(wait.inMilliseconds);
        if (isKept && wait < write) write = wait;
        if (!isKept && wait > write) write = wait * 2;
      }
      stdout.writeln('Stopped before the write was kept, ms: $before');
      stdout.writeln('Stopped after it, ms: $after');
      expect(before, isNotEmpty);
      expect(after, isNotEmpty);
    }, timeout: Timeout.none);
  }
}

Future<void> _addAndFinish(
  AndroidDevice device, {
  required bool television,
}) async {
  if (television) {
    await device.choose(t.addConfig.submit);
    await device.choose(t.addConfig.done);
    // It opens on every provider, whose servers it counts.
    await device.stop();
    return device.open();
  }
  await device.press(t.addConfig.submit);
  await device.press(t.addConfig.done);
  // Home as a list says how many servers there are.
  await device.press(t.settings.homeStyle.list);
  await device.press(t.common.next);
  await device.press(t.onboarding.mode.advanced);
  await device.press(t.common.done);
}

/// Has the provider answer from now on with the servers of [round], which lead
/// nowhere.
void _offer(AndroidDevice device, int round) =>
    device.links
      ..clear()
      ..addAll([
        for (var server = 1; server <= _serversOf(round); server++)
          'vless://${'$round'.padLeft(8, '0')}-0000-4000-8000-'
              '${'$server'.padLeft(12, '0')}@192.0.2.${server % 250 + 1}:443'
              '?encryption=none&security=none&type=tcp#Round $round, $server',
      ]);

int _serversOf(int round) => 2000 + round;

String _countOf(int round) =>
    t.serverSelection.serverCount(n: _serversOf(round));

/// Which of [counts] Home says.
Future<String> _countIs(AndroidDevice device, Set<String> counts) async {
  final said = await device.find(
    counts.join(' or '),
    (control) => counts.contains(control.label),
  );
  return said.label;
}
