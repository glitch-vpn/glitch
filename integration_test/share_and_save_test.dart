// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

@TestOn('android')
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/features/connection_info/application/logs_controller.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:patrol/patrol.dart';

import 'support/another_program.dart';
import 'support/scenario.dart';

/// ReceivedFile.java of android/app/src/androidTest, as Android's list of apps
/// calls it, and the file it keeps what it was sent in.
const anotherApp = 'Another app';
const receivedFile =
    '/sdcard/Android/data/io.github.glitchvpn.glitch.scenarios.test/files/received.txt';

void main() {
  scenario('Logs reach the app they are shared with, without an address, and a '
      'report the folder it is saved to', (glitch) async {
    await glitch.startServers(['Harbor 01']);
    await glitch.openForTheFirstTime();
    await glitch.addSubscription();
    await glitch.finishFirstRun();
    await glitch.connect();
    await glitch.open(outside);

    await glitch.pressOn(glitch.control(t.navigation.info));
    await glitch.press(t.logs.title);
    await glitch.pressOn(glitch.control(t.stream.pause));
    final lines = await glitch.app
        .read(logsControllerProvider.notifier)
        .shareLinesLoader()(hideAppNames: false);
    // On this device the log hides half of an address, and a share all of it.
    final shown = glitch.app.read(logsControllerProvider).visible;
    expect(shown.map((line) => line.message), contains(contains('1.0.*.*')));

    await glitch.pressOn(glitch.control(t.accessibility.share));
    await glitch.pressOn(
      find.widgetWithText(GlitchButton, t.serverSelection.share),
    );
    await glitch.android!.tap(AndroidSelector(text: anotherApp));
    final received = await onceThere('cat $receivedFile');
    expect(const LineSplitter().convert(received), lines);
    expect(received, contains('<ip>'));
    expect(received, isNot(contains('1.0.')));

    final saved = glitch.app
        .read(reportFilesProvider)
        .save('glitch-report.json', utf8.encode('{"report": true}'));
    await glitch.android!.tap(
      AndroidSelector(resourceName: 'android:id/button1'),
    );
    expect(await saved, isTrue);
    expect(
      await onceThere('cat /sdcard/Download/glitch-report.json'),
      '{"report": true}',
    );
  });
}

/// What [read] prints, once the file it reads is there.
Future<String> onceThere(String read) => runInAndroid(
  'for i in \$(seq 50); do $read 2>/dev/null && exit; sleep 0.2; done; '
  'echo nothing came',
);
