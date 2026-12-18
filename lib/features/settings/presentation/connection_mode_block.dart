// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import 'hotspot_switch_row.dart';
import 'proxy_panel.dart';

/// K15's connection-mode block: the mode, and in a proxy mode the row that
/// opens its panel. On the desktop the Wi-Fi hotspot's switch is the block's
/// last row. The television and the tablet do not build it.
class ConnectionModeBlock extends ConsumerStatefulWidget {
  const ConnectionModeBlock({this.windowsKillSwitchOn = false, super.key});

  /// Windows' kill switch is on. The desktop passes the service's report; the
  /// phone has none.
  final bool windowsKillSwitchOn;

  @override
  ConsumerState<ConnectionModeBlock> createState() =>
      _ConnectionModeBlockState();
}

class _ConnectionModeBlockState extends ConsumerState<ConnectionModeBlock> {
  StreamSubscription<void>? _tunnels;
  StreamSubscription<bool>? _network;
  var _networkBlocked = false;

  @override
  void initState() {
    super.initState();
    final killSwitch = ref.read(systemKillSwitchProvider);
    _tunnels = killSwitch.onTunnelChanged.listen((_) {
      unawaited(_readLockdown());
    });
    _network = killSwitch.onNetworkBlocked.listen(
      (blocked) => setState(() => _networkBlocked = blocked),
    );
    unawaited(_readLockdown());
  }

  @override
  void dispose() {
    _network?.cancel();
    _tunnels?.cancel();
    super.dispose();
  }

  /// Android answers only while its tunnel is up. Reading keeps the last
  /// lockdown on the switch, which is what a proxy can still warn about.
  Future<void> _readLockdown() async {
    await ref.read(systemKillSwitchProvider).isOn();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();

    final desktop = _desktop(context);
    final mode = preferences.connectionMode;
    final shown =
        desktop || mode != ConnectionMode.systemProxy
            ? mode
            : ConnectionMode.proxy;
    final labels = context.t.proxy;
    final lockdown = ref.watch(systemKillSwitchProvider).sawLockdown;
    final hotspotOffered =
        ref.watch(hotspotServiceProvider).isSupportedPlatform;
    final warning = _warning(
      context,
      shown,
      lockdown: lockdown || _networkBlocked,
    );
    final segments = _segments(context, shown, desktop);

    return GlitchSettingsGroup(
      children: [
        if (desktop)
          GlitchSettingsRow(
            icon: tokens.icons.connectionMode,
            label: labels.mode.title,
            detail: warning,
            control: segments,
          )
        else
          GlitchSettingsRow(
            icon: tokens.icons.connectionMode,
            label: labels.mode.title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.spacingXs,
              children: [segments, if (warning != null) warning],
            ),
          ),
        if (shown != ConnectionMode.vpn)
          GlitchSettingsRow(
            key: const Key('proxy-row'),
            icon: tokens.icons.device,
            label: labels.mode.proxy,
            detail: _ProxyInForce(
              port: preferences.proxy.port,
              login: shown != ConnectionMode.systemProxy,
              loginOn: preferences.proxy.auth,
            ),
            trail: GlitchRowTrail.link,
            onTap: () => showProxyPanel(context, ref),
          ),
        if (desktop && hotspotOffered) const HotspotSwitchRow(),
      ],
    );
  }

  /// The phone puts the warning under the segments. The desktop puts it on
  /// the mode row's second line, beside the segments.
  Widget? _warning(
    BuildContext context,
    ConnectionMode mode, {
    required bool lockdown,
  }) {
    if (mode == ConnectionMode.vpn) return null;
    final labels = context.t.proxy.warning;
    final text =
        _desktop(context) && widget.windowsKillSwitchOn
            ? labels.killSwitch
            : context.shellMode == ShellMode.mobile && lockdown
            ? labels.blockWithoutVpn
            : null;
    if (text == null) return null;
    return _ModeWarning(text: text);
  }

  Widget _segments(
    BuildContext context,
    ConnectionMode selected,
    bool desktop,
  ) {
    final labels = context.t.proxy.mode;
    final choices = [
      (ConnectionMode.vpn, labels.vpn),
      (ConnectionMode.proxy, labels.proxy),
      if (desktop) (ConnectionMode.systemProxy, labels.systemProxy),
    ];
    return GlitchSegmented<ConnectionMode>(
      plate: true,
      fill: !desktop,
      options: [
        for (final (choice, label) in choices)
          GlitchSegment(value: choice, label: label),
      ],
      selected: selected,
      onSelected: (choice) => _choose(choice, selected),
    );
  }

  Future<void> _choose(ConnectionMode choice, ConnectionMode current) async {
    if (choice == current) return;
    final report = repositoryFailureReporter(context);
    report(
      await ref.read(settingsRepositoryProvider).setConnectionMode(choice),
    );
  }
}

bool _desktop(BuildContext context) =>
    context.shellMode.isDesktopScope && !context.shellMode.isTelevision;

/// A warning beside a setting: the mark, then the words.
class _ModeWarning extends StatelessWidget {
  const _ModeWarning({required this.text});

  final String text;

  static const markSize = 12.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      children: [
        GlyphSlot(
          icon: tokens.icons.warning,
          size: markSize,
          color: tokens.colors.warningMark,
        ),
        SizedBox(width: tokens.metrics.spacing2xs),
        Flexible(
          child: Text(
            text,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.warningFg,
            ),
          ),
        ),
      ],
    );
  }
}

/// What the Proxy row holds in force: the address, and in Proxy whether a
/// login is asked. Two faces, no separator.
class _ProxyInForce extends StatelessWidget {
  const _ProxyInForce({
    required this.port,
    required this.login,
    required this.loginOn,
  });

  final int port;
  final bool login;
  final bool loginOn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final muted = tokens.colors.mutedFg;
    final address = Text(
      '127.0.0.1:$port',
      style: tokens.typography.codeS.copyWith(color: muted),
    );
    if (!login) return address;
    final labels = context.t.proxy;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingXs,
      children: [
        address,
        Text(
          loginOn ? labels.auth : labels.noAuth,
          style: tokens.typography.bodyS.copyWith(color: muted),
        ),
      ],
    );
  }
}
