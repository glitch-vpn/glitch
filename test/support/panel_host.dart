// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'pump_screen.dart';

const _hostBodyKey = Key('panel-host-body');

/// A shell with an empty body, under whatever [showPanelOverHost] opens: a
/// panel golden draws the container the way a screen opens it, scrim and all,
/// rather than the bare sheet. Answers the host's context and the `ref` a panel
/// that needs one is opened through.
Future<({BuildContext context, WidgetRef ref})> pumpPanelHost(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
  Size? size,
  double scale = 1,
  AppLocale locale = AppLocale.en,
  ThemeVariant variant = ThemeVariant.dark,
  List<Override> overrides = const [],

  /// Held still, the same way [pumpScreen] holds it. A panel that draws a
  /// turning gauge passes true so the picture does not depend on the lap.
  bool reduceMotion = false,
}) async {
  late WidgetRef captured;
  await pumpScreen(
    tester,
    Consumer(
      builder: (context, ref, _) {
        captured = ref;
        return GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          onToggleTheme: () {},
          onMinimize: mode.isDesktopScope ? () {} : null,
          onClose: mode.isDesktopScope ? () {} : null,
          body: const SizedBox.expand(key: _hostBodyKey),
        );
      },
    ),
    mode: mode,
    size: size,
    scale: scale,
    locale: locale,
    variant: variant,
    overrides: overrides,
    reduceMotion: reduceMotion,
  );
  return (context: tester.element(find.byKey(_hostBodyKey)), ref: captured);
}

/// Opens [builder] as the shell's panel: the phone's sheet or the desktop's
/// drawer. A panel that holds a loader never settles: pass `settle: false` to
/// pump the opening's frames and no more.
Future<void> showPanelOverHost(
  WidgetTester tester, {
  required GlitchPanelBuilder builder,
  bool settle = true,
}) async {
  final host = tester.element(find.byKey(_hostBodyKey));
  unawaited(
    showGlitchPanel<void>(host, mode: host.shellMode, builder: builder),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
}
