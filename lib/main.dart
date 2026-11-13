// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_container.dart';
import 'app/desktop_window.dart';
import 'app/glitch_app.dart';
import 'app/system_start.dart';
import 'core/l10n/plural_resolvers.dart';
import 'core/layout/shell_mode.dart';
import 'core/result.dart';
import 'data/data_providers.dart';
import 'features/diagnostics/application/diagnostics_controller.dart';
import 'features/diagnostics/application/report_files.dart';
import 'i18n/translations.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applyPluralResolvers();
  await LocaleSettings.useDeviceLocale();
  await showDesktopWindow(ShellMode.desktopBeforeSettings);

  final container = await appContainer();
  adoptUiContainer(container);
  unawaited(clearSharedReports());
  await guardWindowClose(() => stopDiagnosticsRun(container));
  unawaited(_registerSystemStart(container));

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(child: const GlitchApp()),
    ),
  );
}

/// The registration is made after the core is initialised, at every launch,
/// since the plugin keeps the one it last got and a build may move the handler.
Future<void> _registerSystemStart(ProviderContainer container) async {
  final initialized = await container.read(vpnInitializationProvider.future);
  if (initialized case Err()) return;
  await container
      .read(vpnServiceProvider)
      .registerSystemStartHandler(onVpnSystemStart);
}
