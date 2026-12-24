// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../app/shell/bottom_bar.dart';
import '../app/shell/glitch_shell.dart';
import '../app/shell/shell_destination.dart';
import '../core/layout/shell_mode.dart';
import '../core/l10n/connection_status_text.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/connect_button.dart';
import '../core/ui/connect_looks/mascot_look.dart';
import '../data/live_session.dart';
import '../core/ui/connection_status.dart';
import '../core/ui/select_server_button.dart';
import '../core/result.dart';
import '../data/net/no_servers.dart';
import '../features/home/application/add_config_flow.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/presentation/add_config_stepper.dart';
import '../i18n/translations.g.dart';

enum FakeScene { main, connected }

/// Each screen is drawn in the frame of the shell it belongs to, so a
/// screenshot of one lands next to the design's frame at the same scale and the
/// difference is the implementation's, not the viewport's.
enum FakeScreen {
  mobileMain('mobile-main', ShellMode.mobile, FakeScene.main),
  mobileConnected('mobile-connected', ShellMode.mobile, FakeScene.connected),
  simpleMain('simple-main', ShellMode.desktopSimple, FakeScene.main),
  advancedMain('advanced-main', ShellMode.desktopAdvanced, FakeScene.main);

  const FakeScreen(this.slug, this.mode, this.scene);

  final String slug;
  final ShellMode mode;
  final FakeScene scene;

  static FakeScreen? bySlug(String? slug) =>
      values.where((screen) => screen.slug == slug).firstOrNull;
}

class FakeScreenFrame extends StatelessWidget {
  const FakeScreenFrame({required this.screen, super.key});

  final FakeScreen screen;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final frame = screen.mode.frame;

    return SizedBox.fromSize(
      size: frame,
      child: MediaQuery(
        data: media.copyWith(
          size: frame,
          padding: EdgeInsets.zero,
          viewInsets: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
        ),
        child: ShellModeScope(
          mode: screen.mode,
          child: _FakeScreenBody(scene: screen.scene),
        ),
      ),
    );
  }
}

class _FakeScreenBody extends StatelessWidget {
  const _FakeScreenBody({required this.scene});

  final FakeScene scene;

  @override
  Widget build(BuildContext context) {
    final connected = scene == FakeScene.connected;
    final desktopScope = context.shellMode.isDesktopScope;

    return GlitchShell(
      selected: ShellDestination.home,
      onSelected: (_) {},
      onToggleTheme: () {},
      onAdd: () {},
      onScanQr: () {},
      onDragWindow: desktopScope ? () {} : null,
      onMinimize: desktopScope ? () {} : null,
      onClose: desktopScope ? () {} : null,
      body: _Body(connected: connected),
    );
  }
}

/// The add stepper at its first step, its actions under its body, over no
/// callbacks.
class GalleryAddStepper extends StatefulWidget {
  const GalleryAddStepper({super.key});

  @override
  State<GalleryAddStepper> createState() => _GalleryAddStepperState();
}

class _GalleryAddStepperState extends State<GalleryAddStepper> {
  late final AddConfigFlow _flow = AddConfigFlow(
    replaceSubscriptionLink:
        (_, _, {onCreated, cancelled, letThrough}) async =>
            const Ok(FirstFetchFailed(0, NoServers(NoServersReason.empty))),
    addSubscription:
        (_, {onCreated, cancelled, letThrough}) async =>
            const Ok(FirstFetchFailed(0, NoServers(NoServersReason.empty))),
    deleteSubscription: (_) async => const Ok(null),
    addConfigs:
        (_, {wireguardConfigName}) async => const AddConfigOutcome(
          added: 0,
          duplicates: 0,
          rejected: [],
          unstored: [],
        ),
  );

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _flow,
    builder:
        (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.tokens.metrics.spacingSm,
          children: [
            AddConfigStepperBody(flow: _flow, onPasteLink: () {}),
            AddConfigStepperActions(
              flow: _flow,
              onSubmit: () {},
              onTryAgain: () {},
              onPasteLink: () {},
              onClose: () {},
            ),
          ],
        ),
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final mode = context.shellMode;

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectButton(
          phase:
              connected
                  ? ConnectionPhase.connected
                  : ConnectionPhase.disconnected,
          look: const MascotLook(),
          slotWidth: MascotLook.defaultWidth,
          seed: 11,
          animate: false,
          onPressed: () {},
        ),
        SizedBox(height: metrics.spacingLg),
        ConnectionStatus(
          mode: mode,
          status: connectionStatusWord(
            context.t,
            connected
                ? ConnectionPhase.connected
                : ConnectionPhase.disconnected,
          ),
          location: connected ? 'Amsterdam 1' : null,
          session:
              connected
                  ? const SessionFigures(
                    duration: '23m 58s',
                    downloaded: '4.2 MB',
                    uploaded: '429.1 KB',
                  )
                  : null,
        ),
        ...[
          SizedBox(height: metrics.spacingLg),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: SelectServerButton.maxWidth * metrics.scale,
              ),
              child: SelectServerButton(
                mode: mode,
                title: 'Amsterdam 1',
                countryCode: 'nl',
                provider: 'Example VPN',
                autoPicked: true,
                pingMilliseconds: 87,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ],
    );

    if (mode.isDesktopScope) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(metrics.spacingMd),
        child: column,
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        metrics.spacingMd,
        metrics.spacingMd,
        metrics.spacingMd,
        GlitchBottomBar.clearance * metrics.scale,
      ),
      children: [column],
    );
  }
}
