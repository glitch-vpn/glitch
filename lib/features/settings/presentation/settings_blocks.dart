// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/home_style.dart';
import '../../../app/reduce_motion.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_leaving_row.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import '../application/android_proxy_block.dart';
import '../application/connection_mode_focus.dart';
import 'balancer_strategy_panel.dart';
import 'kill_switch_row.dart';
import 'ping_address_panel.dart';
import 'home_style_rows.dart';
import 'reduce_motion_row.dart';
import 'setting_toggle_row.dart';
import 'settings_controls.dart';
import 'settings_mimic.dart';
import 'updates_panel.dart';

/// K43's General block: the Advanced settings switch alone, ahead of Interface
/// on the phone and the tablet.
class GeneralBlock extends StatelessWidget {
  const GeneralBlock({required this.advanced, super.key});

  final bool advanced;

  @override
  Widget build(BuildContext context) =>
      GlitchSettingsGroup(children: [AdvancedSettingsRow(advanced: advanced)]);
}

/// K43's Advanced settings: the usage mode as a switch.
class AdvancedSettingsRow extends StatelessWidget {
  const AdvancedSettingsRow({required this.advanced, super.key});

  final bool advanced;

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.advancedSettings;
    return SettingToggleRow(
      icon: context.tokens.icons.mode,
      label: labels.title,
      description: labels.description,
      value: advanced,
      write: (repository) => repository.setDesktopAdvanced(!advanced),
    );
  }
}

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
        ...homeStyleRows(ref.watch(homeStyleProvider)),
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
          value: ThemePicker.name(translations, preferences.themeVariant),
          trail: GlitchRowTrail.link,
          onTap:
              () => showThemePanel(
                context,
                ref,
                current: preferences.themeVariant,
              ),
        ),
        GlitchSettingsRow(
          icon: icons.interfaceScale,
          label: labels.scale.title,
          value: interfaceScaleName(
            nearestInterfaceScale(preferences.interfaceScale),
          ),
          trail: GlitchRowTrail.link,
          onTap:
              () => showScalePanel(
                context,
                ref,
                current: nearestInterfaceScale(preferences.interfaceScale),
              ),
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

    // The tablet does not draw the mode, so its row follows no mode either.
    final offersKillSwitch =
        context.shellMode != ShellMode.mobile ||
        preferences.connectionMode == ConnectionMode.vpn ||
        ref.watch(androidProxyBlockProvider);

    return GlitchLeavingRow(
      shown: offersKillSwitch,
      still: ref.watch(reduceMotionProvider),
      onFocusLost:
          () => ref.read(connectionModeFocusProvider.notifier).request(),
      row: const KillSwitchRow(),
      builder:
          (context, killSwitch) => GlitchSettingsGroup(
            children: [
              if (killSwitch != null) killSwitch,
              // Advanced's settings keep their values in Standard.
              if (preferences.desktopAdvanced) ...[
                SettingToggleRow(
                  icon: icons.shareHwid,
                  label: labels.hwid.title,
                  description: labels.hwid.description,
                  value: preferences.shareHwid,
                  write:
                      (repository) =>
                          repository.setShareHwid(!preferences.shareHwid),
                ),
                SettingToggleRow(
                  icon: icons.disableIpv6,
                  label: labels.disableIpv6.title,
                  appliesOnNextConnection: true,
                  // A proxy leaves the IPv6 of the programs outside it alone.
                  description:
                      preferences.connectionMode == ConnectionMode.vpn
                          ? labels.disableIpv6.description
                          : null,
                  value: preferences.disableIpv6,
                  write:
                      (repository) =>
                          repository.setDisableIpv6(!preferences.disableIpv6),
                ),
                SettingToggleRow(
                  icon: icons.disableUdp,
                  label: labels.disableUdp.title,
                  appliesOnNextConnection: true,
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
                for (final engine in strategyEnginesShown(
                  preferences.engineMode,
                ))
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
                  onTap:
                      () => showTlsFingerprintPanel(context, ref, preferences),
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
          ),
    );
  }
}
