// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/own_route.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import 'settings_controls.dart';
import '../../../core/ui/standard_choice_row.dart';

/// K14's balancer strategy of one engine, NP30 and NM40: the engine's
/// strategies as choice rows in a sheet on the phone and a drawer on the
/// desktop, titled with the engine's balancer. A pick applies and closes; the
/// one in force only closes. [current] is what [currentBalancerStrategy] says.
Future<void> showBalancerStrategyPanel(
  BuildContext context,
  WidgetRef ref, {
  required VpnEngine engine,
  required String? current,
}) {
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: balancerTitle(engine, panel.t),
          icon: panel.tokens.icons.vpnLock,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: panel.tokens.metrics.listGap,
            children: [
              for (final option in balancerStrategyOptions(engine, panel.t))
                StandardChoiceRow(
                  label: option.label,
                  selected: option.value == current,
                  onTap: () async {
                    closeOwnRoute(panel);
                    if (option.value == current) return;
                    report(await switch (engine) {
                      VpnEngine.mihomo => repository.setMihomoBalancerStrategy(
                        option.value,
                      ),
                      VpnEngine.xray => repository.setXrayBalancerStrategy(
                        option.value,
                      ),
                    });
                  },
                ),
            ],
          ),
        ),
  );
}
