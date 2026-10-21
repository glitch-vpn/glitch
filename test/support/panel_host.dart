// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/connect_action_button.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';

import 'pump_screen.dart';

const _hostBodyKey = Key('panel-host-body');

/// A shell with an empty body, under whatever [showPanelOverHost] opens: a
/// panel golden draws the container the way a screen opens it, scrim and all,
/// rather than the bare sheet.
Future<void> pumpPanelHost(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
  List<Override> overrides = const [],
}) => pumpScreen(
  tester,
  GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onMinimize: mode.isDesktop ? () {} : null,
    onClose: mode.isDesktop ? () {} : null,
    connectAction: ConnectAction.connect,
    body: const SizedBox.expand(key: _hostBodyKey),
  ),
  mode: mode,
  variant: variant,
  overrides: overrides,
);

/// Opens [builder] as the shell's panel: the phone's sheet or the desktop's
/// drawer.
Future<void> showPanelOverHost(
  WidgetTester tester, {
  required GlitchPanelBuilder builder,
  ShellMode mode = ShellMode.mobile,
}) async {
  unawaited(
    showGlitchPanel<void>(
      tester.element(find.byKey(_hostBodyKey)),
      mode: mode,
      builder: builder,
    ),
  );
  await tester.pumpAndSettle();
}
