// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/connect_button.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/live_session.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';

/// The word on the mascot's visor.
String visorLabel(Translations translations, ConnectionPhase phase) =>
    switch (phase) {
      ConnectionPhase.connected => translations.connect.disconnect,
      ConnectionPhase.error => translations.connect.error,
      _ => translations.connect.connect,
    };

/// What a press on the mascot does: disconnects a live tunnel, connects the
/// selection, asks to choose a server where there is none, and offers the add
/// flow where there is nothing to choose from.
Future<void> pressConnect(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback onAddConfig,
}) async {
  final phase = ref.read(connectionPhaseProvider);
  final home = ref.read(homeControllerProvider);
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final hasServers = anyServers(
    ref.read(configGroupsProvider).value ?? const [],
  );

  if (phase == ConnectionPhase.connected) {
    await controller.disconnect();
    return;
  }
  if (home.selection == null) {
    if (hasServers) {
      GlitchToastMessenger.maybeOf(context)?.show(
        type: GlitchToastType.warning,
        title: translations.connectionInfo.notSelected,
      );
    } else {
      onAddConfig();
    }
    return;
  }
  final report = connectFailureReporter(context);
  report(await controller.connect());
}
