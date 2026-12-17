// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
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

/// Whether the Android picker hides system packages without a launcher entry.
/// On by default and dropped with the picker, so a new picker starts hidden.
@riverpod
class HideSystemApps extends _$HideSystemApps {
  @override
  bool build() => true;

  void set(bool value) => state = value;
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

  String? _query;

  /// A later query supersedes an earlier one whose listing or icons are still in
  /// flight: each load captures this and drops its result if it no longer wins.
  int _generation = 0;

  @override
  AppPickerState build() {
    final source = ref.watch(installedAppsSourceProvider);
    final hideSystemApps = ref.watch(hideSystemAppsProvider);
    ref.onDispose(() => _debounceTimer?.cancel());
    // Deferred: the load sets state, which a notifier cannot do during build.
    unawaited(Future.microtask(() => _load(source, _query, hideSystemApps)));
    return const AppPickerLoading();
  }

  void search(String query) {
    final source = ref.read(installedAppsSourceProvider);
    _query = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(
      _debounce,
      () => _load(source, query, ref.read(hideSystemAppsProvider)),
    );
  }

  Future<void> _load(
    InstalledAppsSource source,
    String? query,
    bool hideSystemApps,
  ) async {
    final generation = ++_generation;
    // A load can still be in flight after the sheet that asked for it is gone.
    if (!ref.mounted) return;
    // A re-query keeps the rows it has: a spinner here would flash the list
    // empty between each keystroke's debounce and its answer.
    switch (state) {
      case AppPickerReady():
        break;
      case AppPickerLoading() || AppPickerUnavailable():
        state = const AppPickerLoading();
    }
    final result = await source.list(
      query: query,
      hideSystemApps: hideSystemApps,
    );
    if (!ref.mounted || generation != _generation) return;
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
    // Closing the sheet disposes this notifier while the artwork is still
    // coming back. The rows are gone, so the bytes are dropped.
    if (!ref.mounted || icons.isEmpty || generation != _generation) return;
    if (state case final AppPickerReady ready) {
      state = AppPickerReady(apps: ready.apps, icons: icons);
    }
  }
}

/// One app's label by its package, for resolving an `app` rule's stored
/// package to the name the design's calm row shows. One lookup per package,
/// cached by the provider family and independent of the picker's listing; null
/// where the app is not installed, so the call site keeps the package name.
@riverpod
Future<String?> installedAppLabel(Ref ref, String package) =>
    ref.watch(installedAppsSourceProvider).label(package);

/// The packages a rules list reads labels for, compared by their members so
/// a provider keyed by it is the same one for the same packages.
@immutable
final class AppPackageSet {
  AppPackageSet(Iterable<String> packages)
    : packages = Set.unmodifiable(packages);

  final Set<String> packages;

  @override
  bool operator ==(Object other) =>
      other is AppPackageSet &&
      const SetEquality<String>().equals(packages, other.packages);

  @override
  int get hashCode => const SetEquality<String>().hash(packages);
}

/// The labels of an `app` rule group's packages, read in one call so a rules
/// list measures a row and draws it from the same name. Keyed by the group's
/// whole package set, so a filter that shows fewer rules reuses the labels
/// already read. Empty where the platform lists no apps.
@riverpod
Future<Map<String, String>> installedAppLabels(
  Ref ref,
  AppPackageSet packages,
) => ref.watch(installedAppsSourceProvider).labels(packages.packages);

/// One app's artwork by its package, for an `app` rule's mark; null where the
/// source has none, so the mark stays its plain disc. One call per package,
/// cached by the provider family, rather than a listing of the device.
@riverpod
Future<Uint8List?> installedAppIcon(Ref ref, String package) async {
  final icons = await ref.watch(installedAppsSourceProvider).icons([package]);
  return icons[package];
}
