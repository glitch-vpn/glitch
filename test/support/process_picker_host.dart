// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/data/vpn/running_processes.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/executable_file.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/split_tunneling_panel.dart';

import 'advanced_routing_host.dart';
import 'home_harness.dart' show inMemoryStore;
import 'panel_host.dart';
import 'split_tunneling_host.dart' show SplitTunnelingRepository;

/// The processes a Running tab reads, counting the reads.
class FakeRunningProcesses implements RunningProcessesSource {
  FakeRunningProcesses(this.processes);

  final List<RunningProcess> processes;
  int reads = 0;

  @override
  Future<List<RunningProcess>> list() async {
    reads++;
    return processes;
  }
}

/// The file dialog, answering [name] once and counting the asks.
class FakeExecutableFile implements ExecutableFile {
  FakeExecutableFile(this.name);

  final String? name;
  int asked = 0;

  @override
  Future<String?> pickName() async {
    asked++;
    return name;
  }
}

class _StaticWindowsApps extends AppPickerController {
  @override
  AppPickerState build() =>
      const AppPickerReady(apps: windowsInstalledApps, icons: {});

  /// The rows are fixed: a search would reload them from the host's own source,
  /// which lists nothing where the plugin has no Windows backend.
  @override
  void search(String query) {}
}

const windowsInstalledApps = [
  PickableApp(
    value: 'chrome.exe',
    label: 'Google Chrome',
    subtitle: r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    iconKey: r'C:\Program Files\Google\Chrome\Application\chrome.exe',
  ),
  PickableApp(
    value: 'telegram.exe',
    label: 'Telegram',
    subtitle: r'C:\Users\Alex\AppData\Roaming\Telegram Desktop\Telegram.exe',
    iconKey: r'C:\Users\Alex\AppData\Roaming\Telegram Desktop\Telegram.exe',
  ),
  PickableApp(
    value: 'steam.exe',
    label: 'Steam',
    subtitle: r'C:\Program Files (x86)\Steam\steam.exe',
    iconKey: r'C:\Program Files (x86)\Steam\steam.exe',
  ),
  PickableApp(
    value: 'discord.exe',
    label: 'Discord',
    subtitle: r'C:\Users\Alex\AppData\Local\Discord\Discord.exe',
    iconKey: r'C:\Users\Alex\AppData\Local\Discord\Discord.exe',
  ),
];

const windowsRunningProcesses = [
  RunningProcess(exeName: 'curl.exe', path: r'D:\Tools\curl\bin\curl.exe'),
  RunningProcess(
    exeName: 'Discord.exe',
    path: r'C:\Users\Alex\AppData\Local\Discord\app-1.0.9187\Discord.exe',
    description: 'Discord',
  ),
  RunningProcess(
    exeName: 'chrome.exe',
    path: r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    description: 'Google Chrome',
  ),
  RunningProcess(
    exeName: 'syncthing.exe',
    path: r'D:\PortableApps\Syncthing\syncthing.exe',
  ),
];

/// The default group on Windows: Chrome goes direct, and a portable tool the
/// open lists lack goes direct too.
RoutingState windowsSplitTunnelingState() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.process, 'chrome.exe', RuleOutcome.direct),
        ruleView(2, RuleKind.process, 'portable.exe', RuleOutcome.direct),
      ],
    ),
  ],
);

/// Opens K18 on Windows over the advanced shell, with fake sources.
Future<
  ({
    SplitTunnelingRepository repository,
    FakeRunningProcesses running,
    FakeExecutableFile file,
  })
>
openWindowsSplitTunneling(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  String? browsed,
  List<RunningProcess> processes = windowsRunningProcesses,
  RoutingState? state,
}) async {
  final repository = SplitTunnelingRepository(inMemoryStore());
  final running = FakeRunningProcesses(processes);
  final file = FakeExecutableFile(browsed);
  final routing = state ?? windowsSplitTunnelingState();
  final List<Override> overrides = [
    ...advancedRoutingOverrides(
      repository: repository,
      state: routing,
      variant: variant,
    ),
    windowsAppPicker(),
    runningProcessesSourceProvider.overrideWithValue(running),
    executableFileProvider.overrideWithValue(file),
  ];
  final host = await pumpPanelHost(
    tester,
    mode: ShellMode.desktopAdvanced,
    variant: variant,
    overrides: overrides,
  );
  unawaited(showSplitTunneling(host.context, host.ref, routing.groups.single));
  await tester.pumpAndSettle();
  return (repository: repository, running: running, file: file);
}

/// The Installed tab's apps, fixed.
Override windowsAppPicker() =>
    appPickerControllerProvider.overrideWith(_StaticWindowsApps.new);
