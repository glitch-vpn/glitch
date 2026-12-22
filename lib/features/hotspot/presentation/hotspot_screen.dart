// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/hotspot_text.dart';
import '../../../core/layout/settings_column.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_facts_row.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/hotspot_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/hotspot_screen_state.dart';
import 'hotspot_network_panel.dart';
import 'hotspot_share_panel.dart';

/// The password's stand-in wherever it is hidden.
const hotspotPasswordMask = '********';

/// K37's screen, a destination of the desktop's rail while the hotspot's switch
/// is on: one settings column, the hotspot's block, then
/// the devices.
class HotspotScreen extends ConsumerWidget {
  const HotspotScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hotspotScreenStateProvider);
    final metrics = context.tokens.metrics;

    // The desktop shell centres a page in the body's height, which a scroll
    // view shrunk to its content would take; this page reads from the top.
    return SizedBox.expand(
      child: Material(
        type: MaterialType.transparency,
        child: GlitchRevealKeyboardFocus(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              metrics.spacingMd,
              metrics.spacingMd,
              metrics.spacingMd,
              metrics.spacingLg,
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: settingsColumnWidth * metrics.scale,
                ),
                child:
                    state == null
                        ? const SizedBox.shrink()
                        : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: metrics.spacingLg,
                          children: [
                            _HotspotBlock(state: state),
                            _Devices(state: state),
                          ],
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The hotspot's block: the state with its one action, the network as one facts
/// row, and what the devices get without the tunnel.
class _HotspotBlock extends ConsumerWidget {
  const _HotspotBlock({required this.state});

  final HotspotScreenState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.hotspot;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final service = ref.read(hotspotServiceProvider);

    final (words, tone) = switch (state.look) {
      HotspotLook.running => (labels.state.running, colors.accentGreenFg),
      HotspotLook.withoutInternet => (
        labels.state.runningNoInternet,
        colors.warningFg,
      ),
      HotspotLook.withoutVpn => (labels.state.runningNoVpn, colors.warningFg),
      HotspotLook.starting => (labels.state.starting, colors.warningFg),
      HotspotLook.failed => (
        switch (state.reason) {
          final reason? => labels.state.failedWith(
            reason: context.t.hotspotReason(reason),
          ),
          null => labels.state.failed,
        },
        colors.dangerFg,
      ),
    };

    final action = switch (state.look) {
      HotspotLook.failed => GlitchButton.secondary(
        label: labels.retry,
        onPressed: () async {
          final report = repositoryFailureReporter(context);
          report(await service.retry());
        },
      ),
      HotspotLook.starting => GlitchButton.secondary(
        label: labels.share,
        icon: tokens.icons.shareNetwork,
        onPressed: null,
      ),
      HotspotLook.running ||
      HotspotLook.withoutInternet ||
      HotspotLook.withoutVpn => GlitchButton.secondary(
        label: labels.share,
        icon: tokens.icons.shareNetwork,
        onPressed: () => showHotspotShare(context),
      ),
    };

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          label: labels.title,
          description: words,
          descriptionColor: tone,
          control: action,
        ),
        GlitchSettingsFactsRow(
          semanticLabel: labels.network,
          facts: [
            GlitchFact(label: labels.name, value: state.name),
            GlitchFact(
              label: labels.password,
              value: hotspotPasswordMask,
              code: true,
            ),
            if (state.bands.length > 1)
              GlitchFact(
                label: labels.band,
                value: context.t.hotspotBand(state.band),
              ),
          ],
          onTap: () => showHotspotNetworkPanel(context, ref, state: state),
        ),
        GlitchSettingsRow(
          label: labels.blockWithoutVpn,
          description:
              state.blockHeldByKillSwitch
                  ? labels.blockLockedByKillSwitch
                  : null,
          control:
              state.blockHeldByKillSwitch
                  ? const GlitchToggle(value: true, enabled: false)
                  : GlitchRowToggle(value: state.blockWithoutVpn),
          onTap:
              state.blockHeldByKillSwitch
                  ? null
                  : () async {
                    final report = repositoryFailureReporter(context);
                    report(
                      await service.setBlockWhileVpnOff(!state.blockWithoutVpn),
                    );
                  },
        ),
      ],
    );
  }
}

/// DEVICES: how many are on the network of the most Windows allows, then the
/// rows in one block; none is one line.
class _Devices extends StatelessWidget {
  const _Devices({required this.state});

  final HotspotScreenState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.hotspot;
    final onAir = state.look.onAir;
    // Off the air only the kept blocked devices stand, with no count.
    final listed =
        onAir
            ? state.devices
            : [
              for (final device in state.devices)
                if (device.blocked) device,
            ];
    if (listed.isEmpty && !onAir) return const SizedBox.shrink();

    final onNetwork = state.devicesOnNetwork;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Row(
          spacing: tokens.metrics.spacingSm,
          children: [
            Expanded(child: GlitchSectionTitle(labels.devices)),
            if (onAir && onNetwork > 0)
              Text(
                labels.deviceCount(count: onNetwork, max: hotspotDeviceLimit),
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
          ],
        ),
        if (listed.isEmpty)
          Text(
            labels.noDevices,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.mutedFg,
            ),
          )
        else
          GlitchSettingsGroup(
            children: [
              for (final device in listed)
                _DeviceRow(
                  key: ValueKey(device.mac),
                  device: device,
                  canBlock: state.canBlockMore,
                ),
            ],
          ),
      ],
    );
  }
}

/// A device: `devices` (a blocked one `block`), the host name, the address and
/// the MAC as its second line, and Block or Unblock. The row does nothing of
/// its own; the button does.
class _DeviceRow extends ConsumerWidget {
  const _DeviceRow({required this.device, required this.canBlock, super.key});

  final HotspotDevice device;
  final bool canBlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.hotspot;
    final service = ref.read(hotspotServiceProvider);
    final code = tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg);

    Future<void> toggle() async {
      final report = repositoryFailureReporter(context);
      if (device.blocked) {
        report(await service.unblock(device.mac));
        return;
      }
      // Blocking past the limit is refused here, not reported: the button is
      // disabled once the limit is reached.
      switch (await service.block(device.mac)) {
        case Ok():
        case Err(failure: BlockLimitReached()):
          break;
        case Err(failure: BlockNotStored(:final failure)):
          report(Err(failure));
      }
    }

    return GlitchSettingsRow(
      icon: device.blocked ? tokens.icons.blocked : tokens.icons.device,
      label: device.name ?? labels.unnamedDevice,
      detail: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: tokens.metrics.spacingXs,
        children: [
          if (device.blocked)
            Text(
              labels.blocked,
              style: tokens.typography.bodyS.copyWith(
                color: tokens.colors.mutedFg,
              ),
            )
          else if (device.ipv4 case final address?)
            Text(address, style: code),
          Text(device.mac, style: code),
        ],
      ),
      control: Tooltip(
        // The limit is told where Block is refused, since the pages draw no
        // line of its own for it.
        message:
            device.blocked || canBlock
                ? ''
                : labels.blockLimit(max: HotspotService.maxBlockedDevices),
        child: GlitchButton.secondary(
          label: device.blocked ? labels.unblock : labels.block,
          size: GlitchButtonSize.compact,
          onPressed: device.blocked || canBlock ? toggle : null,
        ),
      ),
    );
  }
}
