// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/connect_button.dart';
import '../core/ui/failure_reporter.dart';
import '../core/ui/glitch_toast.dart';
import '../core/ui/subscription_status_bar.dart';
import '../data/data_providers.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/home/application/subscription_status.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/subscription_status_host.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../i18n/translations.g.dart';
import 'desktop_window.dart';
import 'shell/connect_action_button.dart';
import 'shell/glitch_shell.dart';
import 'shell/shell_controller.dart';
import 'shell/shell_destination.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shell = ref.watch(shellControllerProvider);
    final controller = ref.read(shellControllerProvider.notifier);
    final home = ref.watch(homeControllerProvider);
    final phase = ref.watch(connectionPhaseProvider);
    final desktop = context.shellMode.isDesktop;

    ref.listen(vpnInitializationProvider, (_, next) {
      final result = next.value;
      if (result != null) connectFailureReporter(context)(result);
    });

    // The connect button lives here on every destination, so a geo-prep failure
    // it raises is toasted from the shell rather than the home body.
    ref.listen(geoPrepWarningProvider, (_, _) {
      GlitchToastMessenger.maybeOf(
        context,
      )?.show(type: GlitchToastType.warning, message: context.t.geo.prepFailed);
    });

    ref.listen(subscriptionRefreshWarningProvider, (_, _) {
      GlitchToastMessenger.maybeOf(context)?.show(
        type: GlitchToastType.warning,
        message: context.t.subscription.addFetchFailed,
      );
    });

    final action = switch (phase) {
      ConnectionPhase.connected => ConnectAction.disconnect,
      ConnectionPhase.connecting => ConnectAction.connecting,
      ConnectionPhase.disconnecting => ConnectAction.disconnecting,
      ConnectionPhase.disconnected || ConnectionPhase.error =>
        home.selection == null ? null : ConnectAction.connect,
    };

    final destination =
        ShellDestination.of(context.shellMode).contains(shell.destination)
            ? shell.destination
            : ShellDestination.home;

    // Simple draws the bar on its two destinations, once a subscription exists;
    // advanced replaces it with tables, and the phone puts it under the server.
    final statusBar =
        context.shellMode == ShellMode.desktopSimple &&
                ref.watch(statusBarSubscriptionProvider) != null
            ? SubscriptionStatusHost(mode: context.shellMode)
            : null;

    return GlitchShell(
      selected: destination,
      statusBar: statusBar,
      statusBarHeight:
          SubscriptionStatusBar.height * context.tokens.metrics.scale,
      onSelected: controller.select,
      onToggleTheme: () async {
        final report = repositoryFailureReporter(context);
        report(await controller.toggleTheme());
      },
      connectAction: action,
      // Branching on the drawn action rather than on a freshly read phase is
      // what keeps a tap on the stop glyph from reaching `connect()`, which the
      // core answers by tearing the tunnel down and bringing a new one up.
      onConnectPressed: switch (action) {
        ConnectAction.connect => () async {
          final report = connectFailureReporter(context);
          report(await ref.read(homeControllerProvider.notifier).connect());
        },
        ConnectAction.disconnect =>
          () => ref.read(homeControllerProvider.notifier).disconnect(),
        ConnectAction.connecting || ConnectAction.disconnecting || null => null,
      },
      onAdd: () => showAddConfig(context, ref),
      onScanQr: () => showAddConfig(context, ref),
      onDragWindow: desktop ? startWindowDrag : null,
      onMinimize: desktop ? minimizeWindow : null,
      onClose: desktop ? closeWindow : null,
      body: switch (destination) {
        ShellDestination.home => const HomeScreen(),
        ShellDestination.settings => const SettingsScreen(),
        ShellDestination.info => _DestinationBody(destination: destination),
      },
    );
  }
}

class _DestinationBody extends StatelessWidget {
  const _DestinationBody({required this.destination});

  final ShellDestination destination;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Center(
      child: Text(
        destination.label(context.t),
        style: tokens.typography.headline.copyWith(
          color: tokens.colors.mutedFg,
        ),
      ),
    );
  }
}
