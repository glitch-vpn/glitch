// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../data/vpn/running_processes.dart';
import 'app_picker_controller.dart';
import 'executable_file.dart';

part 'process_picker_controller.g.dart';

/// Where the Windows process picker's rows come from.
enum ProcessSource { installed, running }

/// The picker's tab and what the Running tab read: [running] is null while the
/// process table is being read, [runningIcons] fills in behind the rows.
class ProcessPickerState {
  const ProcessPickerState({
    this.source = ProcessSource.installed,
    this.running,
    this.runningIcons = const {},
  });

  final ProcessSource source;
  final List<PickableApp>? running;
  final Map<String, Uint8List> runningIcons;

  ProcessPickerState copyWith({
    ProcessSource? source,
    List<PickableApp>? Function()? running,
    Map<String, Uint8List>? runningIcons,
  }) => ProcessPickerState(
    source: source ?? this.source,
    running: running == null ? this.running : running(),
    runningIcons: runningIcons ?? this.runningIcons,
  );
}

/// The Windows process picker's second source and its file chooser. The
/// Running tab is read again each time it is opened; the Installed tab is the
/// ordinary [AppPickerController]'s.
@riverpod
class ProcessPickerController extends _$ProcessPickerController {
  /// A tab opened again supersedes a read still in flight.
  int _generation = 0;

  @override
  ProcessPickerState build() => const ProcessPickerState();

  Future<void> select(ProcessSource source) async {
    if (source == ProcessSource.installed) {
      _generation++;
      state = state.copyWith(source: source);
      return;
    }
    final generation = ++_generation;
    state = state.copyWith(source: source, running: () => null);
    final processes = await ref.read(runningProcessesSourceProvider).list();
    if (generation != _generation) return;
    final apps = withoutOwnBuilds([
      for (final process in processes)
        PickableApp(
          value: process.exeName,
          label: shownName(process),
          subtitle: process.path,
          iconKey: process.path,
        ),
    ]);
    state = state.copyWith(running: () => apps, runningIcons: const {});
    if (apps.isEmpty) return;
    final icons = await ref.read(installedAppsSourceProvider).icons([
      for (final app in apps) app.iconKey,
    ]);
    if (icons.isEmpty || generation != _generation) return;
    state = state.copyWith(runningIcons: icons);
  }

  /// The exe name of a file the user picks in the system's dialog, or null
  /// where the dialog was closed.
  Future<String?> browse() => ref.read(executableFileProvider).pickName();
}

/// What the picker's list holds once the tab, the search and the names the
/// caller already has are applied.
class ProcessListing {
  const ProcessListing({required this.rows, required this.offer});

  /// The rows of the open list the search keeps.
  final List<PickableApp> rows;

  /// The typed name the list ends with as «Use $name», or null.
  final String? offer;
}

/// The rows of [apps] that [query] names, by label, name and path.
List<PickableApp> matchingApps(List<PickableApp> apps, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return apps;
  return [
    for (final app in apps)
      if (app.label.toLowerCase().contains(needle) ||
          app.value.toLowerCase().contains(needle) ||
          (app.subtitle?.toLowerCase().contains(needle) ?? false))
        app,
  ];
}

/// The name [query] offers as a process: a bare name gets `.exe`. With no
/// matching row any name is offered; next to matches only a name that already
/// ends in `.exe` and that no row has. A path or a name Windows refuses is
/// not a name.
String? typedProcessOffer(String query, Iterable<String> rowValues) {
  final typed = query.trim();
  if (typed.isEmpty || _notAFileName.hasMatch(typed)) return null;
  final hasExtension = typed.toLowerCase().endsWith('.exe');
  final name = hasExtension ? typed : '$typed.exe';
  final known = {for (final value in rowValues) value.toLowerCase()};
  if (known.contains(name.toLowerCase())) return null;
  if (known.isEmpty || hasExtension) return name;
  return null;
}

final _notAFileName = RegExp(r'[\\/:*?"<>|]');

/// The list the open tab shows, as the ordinary picker's own states: the
/// Installed tab is [installed] narrowed by [query], the Running tab what the
/// last read of the process table kept, or loading while it is read.
AppPickerState openProcessList(
  AppPickerState installed,
  ProcessPickerState picker,
  String query,
) => switch ((picker.source, installed)) {
  (ProcessSource.running, _) => switch (picker.running) {
    null => const AppPickerLoading(),
    final running => AppPickerReady(
      apps: matchingApps(running, query),
      icons: picker.runningIcons,
    ),
  },
  (ProcessSource.installed, AppPickerReady(:final apps, :final icons)) =>
    AppPickerReady(apps: matchingApps(apps, query), icons: icons),
  (ProcessSource.installed, _) => installed,
};
