// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../core/result.dart';
import 'routing_rules_service.dart';

/// One row of the routing app/process picker, flattened so the UI reads the
/// same fields on every platform. [value] is exactly what a rule stores — a
/// package name for an Android `app` rule, an exe basename for a desktop
/// `process` rule — and [iconKey] is the key [InstalledAppsSource.icons] keys
/// its bytes by (a package on Android, a path on desktop).
class PickableApp {
  const PickableApp({
    required this.value,
    required this.label,
    required this.subtitle,
    required this.iconKey,
  });

  final String value;
  final String label;
  final String? subtitle;
  final String iconKey;
}

/// [apps] without any build of this app, by the package id or executable name a
/// rule would store. The picker's one gate: the Installed and Running lists on
/// both platforms pass through it, since the plugin leaves out only the running
/// build's own entry.
List<PickableApp> withoutOwnBuilds(Iterable<PickableApp> apps) => [
  for (final app in apps)
    if (!ownPackageIds.contains(app.value) &&
        !ownExecutableNames.contains(app.value.toLowerCase()))
      app,
];

/// [apps] by label, case and whitespace aside (a no-break space sorts as a
/// space), by UTF-16 code unit; the value breaks a tie. A listing comes in the
/// package manager's order, so every shell reads it through this.
List<PickableApp> byLabel(Iterable<PickableApp> apps) {
  final keyed = [for (final app in apps) (key: _sortKey(app.label), app: app)];
  keyed.sort((a, b) {
    final labelOrder = a.key.compareTo(b.key);
    return labelOrder != 0 ? labelOrder : a.app.value.compareTo(b.app.value);
  });
  return [for (final entry in keyed) entry.app];
}

String _sortKey(String label) =>
    label.toLowerCase().replaceAll(_whitespaceRun, ' ').trim();

final _whitespaceRun = RegExp(r'\s+');

sealed class InstalledAppsFailure {
  const InstalledAppsFailure();
}

/// The running target has no installed-apps backend. The plugin implements one
/// for Android and Windows only; every other desktop (macOS, Linux) and iOS
/// folds into [RoutingPlatform.desktop] with nothing to list.
final class InstalledAppsUnsupported extends InstalledAppsFailure {
  const InstalledAppsUnsupported();
}

/// A plugin call failed. Its exception is not carried: a listing enumerates
/// package names and file paths, and a store or FFI error string is not
/// something to surface, so only the kind crosses the boundary.
final class InstalledAppsCoreError extends InstalledAppsFailure {
  const InstalledAppsCoreError();
}

/// Reads the installed apps (Android) or Start-Menu programs (Windows) the
/// routing picker offers as `app` / `process` rule targets. A thin adapter over
/// the plugin: it selects the per-platform call, maps to [PickableApp], and
/// keeps raw exceptions from crossing the boundary.
class InstalledAppsSource {
  InstalledAppsSource({GlitchVpnCore? core, RoutingPlatform? platform})
    : _core = core ?? GlitchVpnCore.instance,
      _platform = platform ?? defaultRoutingPlatform();

  final GlitchVpnCore _core;
  final RoutingPlatform _platform;

  /// The Android side pages, so a first screen is asked for rather than the
  /// whole device — the picker adds paging on top when it needs more.
  static const _pickerPageLimit = 200;

  /// `RoutingPlatform` folds macOS, Linux and iOS into `desktop`, but the plugin
  /// lists installed apps on Android and Windows alone. The running OS is what
  /// separates an unsupported desktop from Windows — a state to name, not an
  /// empty list to draw.
  bool get _supported =>
      _platform == RoutingPlatform.android ||
      defaultTargetPlatform == TargetPlatform.windows;

  /// On Android [hideSystemApps] lists only the apps a
  /// person can launch; off, every package. Windows has no such split.
  Future<Result<List<PickableApp>, InstalledAppsFailure>> list({
    String? query,
    bool hideSystemApps = true,
  }) async {
    if (!_supported) return const Err(InstalledAppsUnsupported());
    try {
      return switch (_platform) {
        RoutingPlatform.android => Ok(
          await _listAndroid(query, hideSystemApps),
        ),
        RoutingPlatform.desktop => Ok(await _listDesktop(query)),
      };
    } catch (_) {
      return const Err(InstalledAppsCoreError());
    }
  }

  /// The members of [names] installed on an Android device, system apps
  /// included, without reading the device's whole listing. Other platforms are
  /// [InstalledAppsUnsupported].
  Future<Result<Set<String>, InstalledAppsFailure>> installedPackages(
    Set<String> names,
  ) async {
    if (_platform != RoutingPlatform.android) {
      return const Err(InstalledAppsUnsupported());
    }
    try {
      return Ok(await _core.appsInstalled(names.toList()));
    } catch (_) {
      return const Err(InstalledAppsCoreError());
    }
  }

  /// The label of one Android app by [package], system apps included; null when
  /// it is not installed, off Android, or the lookup failed.
  Future<String?> label(String package) async {
    if (_platform != RoutingPlatform.android) return null;
    try {
      return (await _core.appsLabel([package]))[package];
    } catch (_) {
      return null;
    }
  }

  /// The label of every installed app, from the same listing the picker reads,
  /// in one call. [list] asks for a page of launchable apps; a rule can name a
  /// system package or one past that page, and a row's height is that name, so
  /// this reads the whole listing with system packages included. Empty off
  /// Android, or when the read fails.
  Future<Map<String, String>> labels() async {
    if (_platform != RoutingPlatform.android) return const {};
    try {
      final page = await _core.appsListing(null, launchableOnly: false);
      return {
        for (final info in page.items)
          if (info.packageName.isNotEmpty) info.packageName: info.appName,
      };
    } catch (_) {
      return const {};
    }
  }

  /// Best-effort artwork by [keys] ([PickableApp.iconKey]). A missing or failed
  /// icon is simply absent, so the row falls back to a placeholder; no failure
  /// is raised, and an off-backend platform yields an empty map on its own.
  Future<Map<String, Uint8List>> icons(List<String> keys) async {
    try {
      return switch (_platform) {
        RoutingPlatform.android => await _core.appsIcon(keys, null),
        RoutingPlatform.desktop => await _core.appIcons(keys),
      };
    } catch (_) {
      return const {};
    }
  }

  /// The query and the launchable filter are the plugin's to apply here.
  Future<List<PickableApp>> _listAndroid(
    String? query,
    bool hideSystemApps,
  ) async {
    final page = await _core.appsListing(
      null,
      query: query,
      launchableOnly: hideSystemApps,
      limit: _pickerPageLimit,
    );
    return byLabel(
      withoutOwnBuilds([for (final info in page.items) _fromAndroid(info)]),
    );
  }

  /// The desktop side returns the whole list, so the query is applied here.
  Future<List<PickableApp>> _listDesktop(String? query) async {
    final apps = await _core.listInstalledApps();
    return byLabel(
      _filter(
        withoutOwnBuilds([for (final app in apps) _fromDesktop(app)]),
        query,
      ),
    );
  }

  List<PickableApp> _filter(List<PickableApp> apps, String? query) {
    final needle = query?.trim().toLowerCase();
    if (needle == null || needle.isEmpty) return apps;
    return [
      for (final app in apps)
        if (app.label.toLowerCase().contains(needle) ||
            (app.subtitle?.toLowerCase().contains(needle) ?? false))
          app,
    ];
  }

  PickableApp _fromAndroid(AndroidAppInfo info) => PickableApp(
    value: info.packageName,
    label: info.appName,
    subtitle: info.packageName,
    iconKey: info.packageName,
  );

  PickableApp _fromDesktop(InstalledApp app) => PickableApp(
    value: app.process,
    label: app.name,
    subtitle: app.path,
    iconKey: app.path,
  );
}
