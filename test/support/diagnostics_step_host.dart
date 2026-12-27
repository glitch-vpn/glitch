// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_panel.dart';
import 'package:glitch/features/diagnostics/presentation/diagnostics_provider_step.dart';

import 'fixtures.dart';
import 'panel_host.dart';
import 'pump_screen.dart';

/// The moment the providers' facts are read against.
final diagnosticsNow = DateTime(2026, 11, 13, 12);

/// Keeps the check list in memory and answers the way the store does: an
/// address or a count the store refuses throws, and each write reaches the
/// preferences stream the step reads back from.
class FakeCheckSettings extends SettingsRepository {
  FakeCheckSettings(this.addresses, AppDatabase db, {this.selection})
    : super(db);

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

/// The providers K26 draws: those of [threeProviders] and Open Nodes, which has
/// more servers than a run checks.
List<ProviderWithServers> diagnosticsSampleProviders() => [
  ...threeProviders(),
  ProviderWithServers(
    provider: subscriptionProvider(4, 'Open Nodes'),
    servers: [
      for (var index = 0; index < 4200; index++)
        savedServer(400 + index, 'node$index', providerId: 4),
    ],
  ),
];

/// My own servers and two subscriptions, the way the frames draw K26's list.
List<ProviderWithServers> threeProviders() => [
  groupOf(manualProvider, 5),
  groupOf(subscriptionProvider(2, 'Example VPN'), 30),
  groupOf(subscriptionProvider(3, 'SecureNet VPN'), 50),
];

List<Override> diagnosticsOverrides({
  required FakeCheckSettings settings,
  required List<ProviderWithServers> groups,
}) => [
  clockProvider.overrideWithValue(() => diagnosticsNow),
  settingsRepositoryProvider.overrideWithValue(settings),
  preferencesProvider.overrideWith((ref) => settings.preferencesStream()),
  configGroupsProvider.overrideWith((ref) => Stream.value(groups)),
  subscriptionsProvider.overrideWith(
    (ref) => Stream.value({
      2: meteredSubscription(2, 'Example VPN', 17),
      3: meteredSubscription(3, 'SecureNet VPN', 2),
    }),
  ),
];

/// Opens the first step in the shell's container, the way the wizard's panel
/// holds it, with «Run» as the footer. [onRun] hears the provider the user ran
/// over.
Future<void> pumpDiagnosticsStep(
  WidgetTester tester, {
  required FakeCheckSettings settings,
  required List<ProviderWithServers> groups,
  required void Function(ProviderWithServers) onRun,
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
  List<Override> overrides = const [],
}) async {
  await pumpPanelHost(
    tester,
    mode: mode,
    variant: variant,
    overrides: [
      ...diagnosticsOverrides(settings: settings, groups: groups),
      ...overrides,
    ],
  );
  await showPanelOverHost(
    tester,
    builder:
        (context) => diagnosticsProviderContent(
          context,
          footer: DiagnosticsRunFooter(onRun: onRun),
        ),
  );
  await pumpFrames(tester);
}
