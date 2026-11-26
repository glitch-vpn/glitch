// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import 'pump_screen.dart';

/// Opens Send to TV from an own server's options in the phone's picker: the
/// server button (unless [pickerOpen]), My own servers, a long press on
/// [serverName] and the menu's Send to TV.
Future<void> openSendToTvFromOwnServerOptions(
  WidgetTester tester, {
  String serverName = 'A',
  bool pickerOpen = false,
}) async {
  final labels = AppLocale.en.translations;
  if (!pickerOpen) {
    await tester.tap(find.byType(SelectServerButton));
    await pumpFrames(tester);
  }
  await tester.tap(find.text(labels.serverSelection.myOwnServers));
  await pumpFrames(tester);
  await tester.longPress(find.text(serverName));
  await pumpFrames(tester);
  await tester.tap(find.text(labels.deviceLink.sendToTv));
  await pumpFrames(tester);
}

/// Where the app keeps the Send to TV step a config's options opened, read from
/// the shell's container. The shell is found even where a screen covers it:
/// it stays built, offstage.
OpenAddConfig openAddConfigOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(HomeShell, skipOffstage: false)),
).read(openAddConfigProvider);
