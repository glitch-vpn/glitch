// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_step_bars.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/diagnostics/presentation/diagnostics_provider_step.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';

import 'fixtures.dart';
import 'panel_host.dart';
import 'pump_screen.dart';

/// The moment the providers' facts are read against.
final diagnosticsNow = DateTime(2026, 11, 13, 12);

/// Keeps the check list in memory and answers the way the store does: an
/// address or a count the store refuses throws, and each write reaches the
/// preferences stream the step reads back from.
class FakeCheckSettings extends SettingsRepository {
  FakeCheckSettings(this.addresses, AppDatabase db) : super(db);

  List<String> addresses;
  ServerSelection? selection;
  final writes = <List<String>?>[];
  final changes = StreamController<List<String>>.broadcast();

  @override
  Future<Result<void, RepositoryFailure>> setCheckAddresses(
    List<String>? list,
  ) async {
    encodeCheckAddresses(list ?? const []);
    writes.add(list);
    addresses = list ?? defaultCheckAddresses;
    changes.add(addresses);
    return const Ok(null);
  }

  Stream<AppPreferences> preferencesStream() async* {
    yield preferences(checkAddresses: addresses, selection: selection);
    await for (final next in changes.stream) {
      yield preferences(checkAddresses: next, selection: selection);
    }
  }
}

ProviderWithServers groupOf(ConfigProvider provider, int servers) =>
    ProviderWithServers(
      provider: provider,
      servers: [
        for (var index = 0; index < servers; index++)
          savedServer(
            provider.id * 100 + index,
            'Server $index',
            providerId: provider.id,
          ),
      ],
    );

/// My own servers and two subscriptions, the way the frames draw K26's list.
List<ProviderWithServers> threeProviders() => [
  groupOf(manualProvider, 5),
  groupOf(subscriptionProvider(2, 'Glitch VPN'), 30),
  groupOf(subscriptionProvider(3, 'SecureNet VPN'), 50),
];

List<Override> diagnosticsOverrides({
  required FakeCheckSettings settings,
  required List<ProviderWithServers> groups,
}) => [
  settingsRepositoryProvider.overrideWithValue(settings),
  preferencesProvider.overrideWith((ref) => settings.preferencesStream()),
  configGroupsProvider.overrideWith((ref) => Stream.value(groups)),
  subscriptionsProvider.overrideWith(
    (ref) => Stream.value({
      2: meteredSubscription(2, 'Glitch VPN', 17),
      3: meteredSubscription(3, 'SecureNet VPN', 2),
    }),
  ),
];

/// Opens the first step in the shell's container, the way the wizard's panel
/// will hold it: the step bars over the body, «Run» as the footer. [onRun]
/// hears the provider the user ran over.
Future<void> pumpDiagnosticsStep(
  WidgetTester tester, {
  required FakeCheckSettings settings,
  required List<ProviderWithServers> groups,
  required void Function(ProviderWithServers) onRun,
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
}) async {
  await pumpPanelHost(
    tester,
    mode: mode,
    variant: variant,
    overrides: diagnosticsOverrides(settings: settings, groups: groups),
  );
  await showPanelOverHost(
    tester,
    builder:
        (context) => GlitchPanelContent(
          title: 'Diagnostics',
          bodyKey: 'provider',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: context.tokens.metrics.spacingSm,
            children: [
              const GlitchStepBars(step: 1, steps: 3, semanticLabel: 'Step 1'),
              DiagnosticsProviderStep(now: diagnosticsNow),
            ],
          ),
          footer: DiagnosticsRunFooter(onRun: onRun),
        ),
  );
  await pumpFrames(tester);
}
