// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/balancer_text.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'about_tab.dart';
import 'balancer_strategy_panel.dart';
import 'kill_switch_row.dart';
import 'ping_address_panel.dart';
import 'reduce_motion_row.dart';
import 'setting_toggle_row.dart';
import 'settings_controls.dart';
import 'settings_mimic.dart';
import 'updates_panel.dart';

/// K13's Interface block of F19 rows as the phone draws it, which the tablet
/// draws in its detail column as it is.
class InterfaceBlock extends ConsumerWidget {
  const InterfaceBlock({
    required this.preferences,
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    super.key,
  });

  final AppPreferences preferences;
  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final icons = tokens.icons;
    final locale = TranslationProvider.of(context).locale;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: icons.mode,
          label: labels.mode.title,
          value: modeName(translations, preferences.desktopAdvanced),
          trail: GlitchRowTrail.link,
          onTap:
              () => showModePanel(
                context,
                ref,
                advanced: preferences.desktopAdvanced,
              ),
        ),
        GlitchSettingsRow(
          icon: icons.language,
          label: labels.language.title,
          value: endonym(translations, locale),
          trail: GlitchRowTrail.link,
          onTap: () => showLanguagePanel(context, ref),
        ),
        GlitchSettingsRow(
          icon: icons.themeDark,
          label: labels.theme.title,
          child: ThemePicker(selected: preferences.themeVariant),
        ),
        GlitchSettingsRow(
          icon: icons.interfaceScale,
          label: labels.scale.title,
          child: ScaleSlider(scale: preferences.interfaceScale),
        ),
        const ReduceMotionRow(),
        if (readLauncherIdentity != null && selectLauncherIdentity != null)
          SettingsMimic(
            readIdentity: readLauncherIdentity!,
            selectIdentity: selectLauncherIdentity!,
          ),
      ],
    );
  }
}

/// K13's Connection block of F19 rows as the phone draws it.
class ConnectionBlock extends ConsumerWidget {
  const ConnectionBlock({required this.preferences, super.key});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final icons = tokens.icons;

    return GlitchSettingsGroup(
      children: [
        const KillSwitchRow(),
        // Advanced's settings keep their values in Standard (B-0368).
        if (preferences.desktopAdvanced) ...[
          SettingToggleRow(
            icon: icons.shareHwid,
            label: labels.hwid.title,
            description: labels.hwid.description,
            value: preferences.shareHwid,
            write:
                (repository) => repository.setShareHwid(!preferences.shareHwid),
          ),
          SettingToggleRow(
            icon: icons.disableIpv6,
            label: labels.disableIpv6.title,
            description: labels.disableIpv6.description,
            value: preferences.disableIpv6,
            write:
                (repository) =>
                    repository.setDisableIpv6(!preferences.disableIpv6),
          ),
          SettingToggleRow(
            icon: icons.disableUdp,
            label: labels.disableUdp.title,
            description: labels.disableUdp.warning,
            descriptionColor: tokens.colors.dangerFg,
            value: preferences.disableUdp,
            write:
                (repository) =>
                    repository.setDisableUdp(!preferences.disableUdp),
          ),
          GlitchSettingsRow(
            icon: icons.engine,
            label: labels.engine.title,
            value: engineModeName(translations, preferences.engineMode),
            trail: GlitchRowTrail.link,
            onTap:
                () => showEnginePanel(
                  context,
                  ref,
                  current: preferences.engineMode,
                ),
          ),
          for (final engine in strategyEnginesShown(preferences.engineMode))
            GlitchSettingsRow(
              icon: icons.vpnLock,
              label: balancerTitle(engine, translations),
              value: balancerStrategyText(
                currentBalancerStrategy(engine, preferences),
                translations,
              ),
              trail: GlitchRowTrail.link,
              onTap:
                  () => showBalancerStrategyPanel(
                    context,
                    ref,
                    engine: engine,
                    current: currentBalancerStrategy(engine, preferences),
                  ),
            ),
          GlitchSettingsRow(
            icon: icons.shieldLock,
            label: labels.tlsFingerprint.title,
            value:
                tlsFingerprintInForce(
                  preferences.engineMode,
                  preferences.tlsFingerprint,
                ) ??
                labels.tlsFingerprint.fromServer,
            trail: GlitchRowTrail.link,
            onTap: () => showTlsFingerprintPanel(context, ref, preferences),
          ),
          GlitchSettingsRow(
            icon: icons.measurePing,
            label: labels.pingAddress.title,
            value: preferences.effectiveProbeAddress,
            address: true,
            description: labels.pingAddress.description,
            trail: GlitchRowTrail.link,
            onTap:
                () => showPingAddressPanel(
                  context,
                  ref,
                  stored: preferences.probeAddress,
                ),
          ),
        ],
        SettingToggleRow(
          // K15 draws this row with the glyph of Info (`mobiledata_arrows`).
          icon: icons.info,
          label: labels.backgroundWifiOnly,
          value: preferences.backgroundWifiOnly,
          write:
              (repository) => repository.setBackgroundWifiOnly(
                !preferences.backgroundWifiOnly,
              ),
        ),
        if (preferences.desktopAdvanced)
          GlitchSettingsRow(
            icon: icons.download,
            label: labels.updates.title,
            value: updateRouteLabel(translations, preferences),
            trail: GlitchRowTrail.link,
            onTap: () => showUpdatesPanel(context),
          ),
      ],
    );
  }
}

/// About's blocks: the versions under their title, Support, Receive from TV
/// where the shell gives them, and the licences. The tablet shows them under
/// its section and leaves the title out ([titled]).
class AboutBlocks extends ConsumerWidget {
  const AboutBlocks({
    this.titled = true,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  final bool titled;

  /// Opens the diagnostics wizard; without it the Support row is not drawn.
  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings;
    final versions = ref.watch(coreVersionsProvider).value;
    final entries = AboutVersions(
      versions: aboutVersionEntries(
        appVersion: ref.watch(appVersionProvider),
        coreName: labels.about.core,
        versions: versions,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [
        if (titled)
          GlitchSection(title: labels.aboutSection, children: [entries])
        else
          entries,
        if (onCollectDiagnostics case final collect?)
          SupportGroup(
            onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
          ),
        if (onReceiveFromTv case final receive?)
          ReceiveFromTvGroup(onOpen: receive),
        const LicencesGroup(),
      ],
    );
  }
}
