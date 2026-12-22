// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/vpn_consent.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toggle.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/repositories/repository_failure.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/vpn/autostart_permissions.dart';
import '../../../../i18n/translations.g.dart';
import '../autostart_needs.dart';

/// K51's rows in the television's Connection list (TV158, TV159): the two
/// switches, then VPN access while Start automatically is on. A granted
/// permission is not a D-pad stop.
List<Widget> tvAutostartRows(BuildContext context, WidgetRef ref) {
  final preferences = ref.watch(preferencesProvider).value;
  if (preferences == null) return const [];

  final tokens = context.tokens;
  final labels = context.t.settings;
  final consent = ShownPermission.from(ref.watch(vpnConsentProvider));
  final rows = <Widget>[
    _switchRow(
      context,
      ref,
      icon: tokens.icons.connectOnLaunch,
      label: labels.connectOnLaunch,
      on: preferences.connectOnLaunch,
      write:
          (repository) =>
              repository.setConnectOnLaunch(!preferences.connectOnLaunch),
    ),
    _switchRow(
      context,
      ref,
      icon: tokens.icons.startWithSystem,
      label: labels.autostart.title,
      description: labels.autostart.description,
      on: preferences.startWithSystem,
      write:
          (repository) =>
              repository.setStartWithSystem(!preferences.startWithSystem),
    ),
  ];

  if (preferences.startWithSystem && !consent.pending) {
    final state = vpnAccessState(
      context.t,
      consent.failed ? null : consent.value,
    );
    // TV159: the permission's icon lines up with the switch's label.
    final indent =
        GlitchSettingsRow.iconSize * tokens.metrics.scale +
        tokens.metrics.spacingSm;
    rows.add(
      Padding(
        padding: EdgeInsets.only(left: indent),
        child: TvSettingsRow(
          icon: tokens.icons.vpnLock,
          label: labels.autostart.vpnAccess.title,
          description: state.text,
          descriptionColor: state.granted ? null : tokens.colors.warningFg,
          trail: state.granted ? null : GlitchRowTrail.external,
          focusable: !state.granted,
          onSelect:
              state.granted
                  ? null
                  : () => unawaited(
                    askVpnConsentFromSettings(
                      context,
                      VpnConsentAsker.vpnAccessRow,
                    ),
                  ),
        ),
      ),
    );
  }
  return rows;
}

TvSettingsRow _switchRow(
  BuildContext context,
  WidgetRef ref, {
  required IconData icon,
  required String label,
  required bool on,
  required Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
  write,
  String? description,
}) {
  return TvSettingsRow(
    icon: icon,
    label: label,
    description: description,
    control: GlitchRowToggle(value: on),
    onSelect: () async {
      final report = repositoryFailureReporter(context);
      report(await write(ref.read(settingsRepositoryProvider)));
    },
  );
}
