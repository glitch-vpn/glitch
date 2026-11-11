// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/installed_apps_source.dart';

part 'app_picker_controller.g.dart';

/// What the routing app/process picker sheet renders. "Not loaded yet"
/// ([AppPickerLoading]) and "loaded and empty" ([AppPickerReady] with no apps)
/// are separate states the sheet draws differently, and a platform with no
/// backend is [AppPickerUnavailable] carrying the failure to word — never an
/// empty list standing in for an error.
sealed class AppPickerState {
  const AppPickerState();
}

/// The apps are being read and no rows are shown yet.
final class AppPickerLoading extends AppPickerState {
  const AppPickerLoading();
}

/// The listing came back. An empty [apps] is the loaded-and-empty state, not an
/// error. [icons] fills in behind the rows as artwork arrives; a key absent from
/// it leaves that row on its placeholder circle.
final class AppPickerReady extends AppPickerState {
  const AppPickerReady({required this.apps, required this.icons});

  final List<PickableApp> apps;
  final Map<String, Uint8List> icons;
}

/// No apps can be listed here — the platform has no backend, or the plugin call
/// failed. The sheet shows [failure] as words rather than a blank list.
final class AppPickerUnavailable extends AppPickerState {
  const AppPickerUnavailable(this.failure);

  final InstalledAppsFailure failure;
}

/// Drives the picker sheet: a debounced search over [InstalledAppsSource], with
/// row artwork loaded lazily and best-effort behind the list. It reads the
/// per-platform source, which already returns the right rows (Android app
/// packages, desktop process exes), so nothing here branches on the platform.
@riverpod
class AppPickerController extends _$AppPickerController {
  /// A fast typist should issue one listing, not one per keystroke.
  static const _debounce = Duration(milliseconds: 250);

  Timer? _debounceTimer;

  /// A later query supersedes an earlier one whose listing or icons are still in
  /// flight: each load captures this and drops its result if it no longer wins.
  int _generation = 0;

  @override
  AppPickerState build() {
    final source = ref.watch(installedAppsSourceProvider);
    ref.onDispose(() => _debounceTimer?.cancel());
    // Deferred: the load sets state, which a notifier cannot do during build.
    unawaited(Future.microtask(() => _load(source, null)));
    return const AppPickerLoading();
  }

  void search(String query) {
    final source = ref.read(installedAppsSourceProvider);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => _load(source, query));
  }

  Future<void> _load(InstalledAppsSource source, String? query) async {
    final generation = ++_generation;
    // A re-query keeps the rows it has: a spinner here would flash the list
    // empty between each keystroke's debounce and its answer.
    switch (state) {
      case AppPickerReady():
        break;
      case AppPickerLoading() || AppPickerUnavailable():
        state = const AppPickerLoading();
    }
    final result = await source.list(query: query);
    if (generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        state = AppPickerReady(apps: value, icons: const {});
        await _loadIcons(source, generation, value);
      case Err(:final failure):
        state = AppPickerUnavailable(failure);
    }
  }

  Future<void> _loadIcons(
    InstalledAppsSource source,
    int generation,
    List<PickableApp> apps,
  ) async {
    if (apps.isEmpty) return;
    final icons = await source.icons([for (final app in apps) app.iconKey]);
    if (icons.isEmpty || generation != _generation) return;
    if (state case final AppPickerReady ready) {
      state = AppPickerReady(apps: ready.apps, icons: icons);
    }
  }
}

/// package → app label, read once, for resolving an `app` rule's stored package
/// to the name the design's calm row shows. An unresolved package falls back to
/// its raw value at the call site; a source that cannot list yields an empty map.
@riverpod
Future<Map<String, String>> installedAppLabels(Ref ref) async {
  final result = await ref.watch(installedAppsSourceProvider).list();
  return switch (result) {
    Ok(:final value) => {
      for (final app in value)
        if (app.value.isNotEmpty) app.value: app.label,
    },
    Err() => const {},
  };
}

/// One app's artwork by its package, for an `app` rule's mark; null where the
/// source has none, so the mark stays its plain disc. One call per package,
/// cached by the provider family, rather than a listing of the device.
@riverpod
Future<Uint8List?> installedAppIcon(Ref ref, String package) async {
  final icons = await ref.watch(installedAppsSourceProvider).icons([package]);
  return icons[package];
}
