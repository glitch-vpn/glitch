// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../app/shell/bottom_bar.dart';
import '../app/shell/glitch_shell.dart';
import '../app/shell/glitch_top_bar.dart';
import '../app/shell/shell_destination.dart';
import '../app/shell/side_rail.dart';
import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/connect_button.dart';
import '../core/ui/connection_status.dart';
import '../core/result.dart';
import '../core/ui/glitch_drawer.dart';
import '../core/ui/glitch_sheet.dart';
import '../core/ui/empty_state.dart';
import '../core/ui/select_server_button.dart';
import '../data/net/response_policy.dart';
import '../features/home/application/add_config_flow.dart';
import '../features/home/application/home_notifier.dart';
import '../features/home/presentation/add_config_stepper.dart';
import '../i18n/translations.g.dart';

enum FakeScene { main, connected, empty, addConfig }

/// Each screen is drawn in the frame of the shell it belongs to, so a
/// screenshot of one lands next to the design's frame at the same scale and the
/// difference is the implementation's, not the viewport's.
enum FakeScreen {
  mobileMain('mobile-main', ShellMode.mobile, FakeScene.main),
  mobileConnected('mobile-connected', ShellMode.mobile, FakeScene.connected),
  mobileEmpty('mobile-empty', ShellMode.mobile, FakeScene.empty),
  mobileAddConfig('mobile-add-config', ShellMode.mobile, FakeScene.addConfig),
  simpleMain('simple-main', ShellMode.desktopSimple, FakeScene.main),
  simpleAddConfig(
    'simple-add-config',
    ShellMode.desktopSimple,
    FakeScene.addConfig,
  ),
  advancedMain('advanced-main', ShellMode.desktopAdvanced, FakeScene.main),
  advancedAddConfig(
    'advanced-add-config',
    ShellMode.desktopAdvanced,
    FakeScene.addConfig,
  );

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
    final overlay = scene == FakeScene.addConfig;
    final empty = scene == FakeScene.empty || overlay;
    final desktop = context.shellMode.isDesktop;

    final shell = GlitchShell(
      selected: ShellDestination.home,
      onSelected: (_) {},
      onToggleTheme: () {},
      onAdd: () {},
      onScanQr: () {},
      onDragWindow: desktop ? () {} : null,
      onMinimize: desktop ? () {} : null,
      onClose: desktop ? () {} : null,
      body: _Body(connected: connected, empty: empty),
    );

    if (!overlay) return shell;

    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    const content = GalleryAddStepper();

    // The static frame stands in for the container's route: a drawer keeps the
    // window's top bar and rail outside its scrim, a sheet covers the screen.
    return Stack(
      children: [
        Positioned.fill(child: shell),
        if (desktop)
          Positioned(
            left: GlitchSideRail.width * scale,
            top: GlitchTopBar.desktopHeight * scale,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: tokens.colors.overlay,
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: tokens.metrics.spacingXs,
                  ),
                  child: SizedBox(
                    width: GlitchDrawer.width * scale,
                    child: GlitchDrawer(
                      title: context.t.addConfig.title,
                      body: content,
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          Positioned.fill(
            child: ColoredBox(
              color: tokens.colors.overlay,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: GlitchSheet(
                  title: context.t.addConfig.title,
                  icon: tokens.icons.vpnLock,
                  body: content,
                ),
              ),
            ),
          ),
      ],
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
    addSubscription:
        (_, {onCreated, cancelled}) async =>
            const Ok(FirstFetchFailed(0, FetchFailure(FetchFailureKind.other))),
    deleteSubscription: (_) async => const Ok(null),
    addConfigs:
        (_) async => const AddConfigOutcome(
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
            AddConfigStepperBody(flow: _flow),
            AddConfigStepperActions(
              flow: _flow,
              onSubmit: () {},
              onDeleteUnfetched: () {},
            ),
          ],
        ),
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.connected, required this.empty});

  final bool connected;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.connectionInfo;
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
          label:
              connected
                  ? context.t.connect.disconnect
                  : context.t.connect.connect,
          mascotSeed: 11,
          animate: false,
          dimmed: empty,
          onPressed: () {},
        ),
        SizedBox(height: metrics.spacingLg),
        ConnectionStatus(
          mode: mode,
          status:
              connected
                  ? labels.state.connected
                  : context.t.home.status.notConnected,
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
        if (empty)
          Padding(
            padding: EdgeInsets.only(top: metrics.spacingMd),
            child: EmptyState(
              title: context.t.home.empty.title,
              description: context.t.home.empty.description,
              actionLabel: context.t.home.empty.action,
              mode: mode,
              onAction: () {},
            ),
          )
        else ...[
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
                provider: 'Glitch VPN',
                autoPicked: true,
                pingMilliseconds: 87,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ],
    );

    if (mode.isDesktop) {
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
