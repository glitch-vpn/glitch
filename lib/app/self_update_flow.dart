// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/updates/app_update_downloader.dart';
import '../data/updates/release_manifest.dart';
import '../data/updates/self_update_platform.dart';

/// The steps of the GitHub flavour's self-update window (K47: VM1, VM13–VM19,
/// TV141, TV144–TV147).
enum SelfUpdateStep {
  /// The version offer with Update and Later.
  offer,

  /// First-time permission step: «Allow installs from Glitch VPN».
  allow,

  /// Downloading the APK with progress and Cancel.
  downloading,

  /// Verified and handed to Android's installer; Install re-opens it if
  /// dismissed.
  install,

  /// Network failure or short download; Try again restarts.
  network,

  /// SHA-256 mismatch, file deleted; Try again restarts.
  damaged,

  /// Android refused the APK; Open release (phone) or QR (TV).
  refused,
}

/// Immutable state drawn by the phone/tablet self-update dialog and the TV
/// self-update screen.
class SelfUpdateState {
  const SelfUpdateState({
    this.step = SelfUpdateStep.offer,
    this.receivedBytes = 0,
    this.totalBytes,
    this.apkSizeMb,
    this.apkPath,
    this.vpnConnected = false,
    this.installing = false,
  });

  final SelfUpdateStep step;
  final int receivedBytes;
  final int? totalBytes;
  final int? apkSizeMb;
  final String? apkPath;
  final bool vpnConnected;

  /// True while an Android `PackageInstaller` session is in flight.
  final bool installing;

  SelfUpdateState copyWith({
    SelfUpdateStep? step,
    int? receivedBytes,
    Object? totalBytes = _keep,
    Object? apkSizeMb = _keep,
    Object? apkPath = _keep,
    bool? vpnConnected,
    bool? installing,
  }) => SelfUpdateState(
    step: step ?? this.step,
    receivedBytes: receivedBytes ?? this.receivedBytes,
    totalBytes:
        identical(totalBytes, _keep) ? this.totalBytes : totalBytes as int?,
    apkSizeMb: identical(apkSizeMb, _keep) ? this.apkSizeMb : apkSizeMb as int?,
    apkPath: identical(apkPath, _keep) ? this.apkPath : apkPath as String?,
    vpnConnected: vpnConnected ?? this.vpnConnected,
    installing: installing ?? this.installing,
  );

  static const _keep = Object();
}

/// Drives the GitHub flavour's self-update flow: permission check, streaming
/// download with SHA-256 verification, and Android installer hand-off.
class SelfUpdateController extends ChangeNotifier {
  SelfUpdateController({
    required ReleaseManifest release,
    required SelfUpdatePlatform platform,
    required bool Function() isVpnConnected,
    ApkDownloadCallback download = downloadVerifiedApk,
    Future<ReleaseManifest?> Function()? refreshManifest,
    SelfUpdateState? initialState,
  }) : _release = release,
       _platform = platform,
       _isVpnConnected = isVpnConnected,
       _download = download,
       _refreshManifest = refreshManifest,
       _state = initialState ?? const SelfUpdateState();

  ReleaseManifest _release;
  final SelfUpdatePlatform _platform;
  final bool Function() _isVpnConnected;
  final ApkDownloadCallback _download;
  final Future<ReleaseManifest?> Function()? _refreshManifest;

  SelfUpdateState _state;
  SelfUpdateState get state => _state;

  DownloadCancellation? _cancellation;
  bool _waitingForInstallPermission = false;
  bool _installing = false;
  bool _disposed = false;
  int _lastReportedBytes = 0;

  void _emit(SelfUpdateState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  /// Starts or retries the self-update flow: resolves the ABI's APK, checks
  /// install permission (entering [SelfUpdateStep.allow] if needed), then
  /// downloads and verifies the APK.
  Future<void> start() async {
    if (_disposed || _state.step == SelfUpdateStep.downloading) return;

    var manifest = _release;
    if (manifest.apks.isEmpty && _refreshManifest != null) {
      final fetched = await _refreshManifest();
      if (_disposed) return;
      if (fetched == null) {
        _emit(_state.copyWith(step: SelfUpdateStep.network));
        return;
      }
      if (fetched.version != _release.version) {
        _emit(_state.copyWith(step: SelfUpdateStep.refused));
        return;
      }
      manifest = fetched;
      _release = fetched;
    }

    final abis = await _platform.supportedAbis();
    if (_disposed) return;
    final apk = manifest.apkForAbis(abis);
    final uri =
        apk == null ? null : releaseAssetUri(manifest.version, apk.file);
    if (apk == null || uri == null) {
      _emit(_state.copyWith(step: SelfUpdateStep.refused));
      return;
    }

    final allowed = await _platform.canRequestPackageInstalls();
    if (_disposed) return;
    if (!allowed) {
      _waitingForInstallPermission = true;
      _emit(
        _state.copyWith(
          step: SelfUpdateStep.allow,
          apkSizeMb: apk.sizeMb ?? _state.apkSizeMb,
        ),
      );
      return;
    }

    await _beginDownload(uri, apk);
  }

  /// Opens Android's «Install unknown apps» settings page from the allow step.
  Future<void> openInstallSettings() async {
    if (_disposed) return;
    _waitingForInstallPermission = true;
    await _platform.openInstallSettings();
  }

  /// Called when the app returns to the foreground after opening Android's
  /// settings: starts the download if permission was granted, else returns to
  /// the offer step without reproach.
  Future<void> onAppResumed() async {
    if (_disposed ||
        !_waitingForInstallPermission ||
        _state.step != SelfUpdateStep.allow) {
      return;
    }
    _waitingForInstallPermission = false;
    final allowed = await _platform.canRequestPackageInstalls();
    if (_disposed) return;
    if (allowed) {
      await start();
    } else {
      _emit(_state.copyWith(step: SelfUpdateStep.offer));
    }
  }

  Future<void> _beginDownload(Uri uri, ReleaseApk apk) async {
    _cancellation?.cancel();
    final cancellation = DownloadCancellation();
    _cancellation = cancellation;
    _lastReportedBytes = 0;

    _emit(
      _state.copyWith(
        step: SelfUpdateStep.downloading,
        receivedBytes: 0,
        totalBytes: apk.sizeBytes,
        apkSizeMb: apk.sizeMb ?? _state.apkSizeMb,
      ),
    );

    final result = await _download(
      uri: uri,
      fileName: apk.file,
      expectedSha256: apk.sha256,
      expectedSizeBytes: apk.sizeBytes,
      cancellation: cancellation,
      onProgress: (received, total) {
        if (_disposed || cancellation.isCancelled) return;
        if (received == 0 ||
            received == total ||
            received - _lastReportedBytes >= _progressStepBytes) {
          _lastReportedBytes = received;
          _emit(_state.copyWith(receivedBytes: received, totalBytes: total));
        }
      },
    );

    if (_disposed || cancellation.isCancelled) return;
    switch (result) {
      case ApkDownloadReady(:final filePath):
        _emit(
          _state.copyWith(
            step: SelfUpdateStep.install,
            apkPath: filePath,
            vpnConnected: _isVpnConnected(),
          ),
        );
        await installDownloaded();
      case ApkDownloadCancelled():
        break;
      case ApkDownloadNetworkFailed():
        _emit(_state.copyWith(step: SelfUpdateStep.network));
      case ApkDownloadHashMismatch():
        _emit(_state.copyWith(step: SelfUpdateStep.damaged));
    }
  }

  /// Persists whether the VPN is currently on and hands the verified APK to
  /// Android's installer. Allows at most one install session in flight.
  Future<void> installDownloaded() async {
    if (_disposed || _installing) return;
    final path = _state.apkPath;
    if (path == null) {
      _emit(_state.copyWith(step: SelfUpdateStep.refused));
      return;
    }

    _installing = true;
    final wasOn = _isVpnConnected();
    _emit(_state.copyWith(vpnConnected: wasOn, installing: true));
    await _platform.setWasConnected(wasOn);
    if (_disposed) {
      _installing = false;
      await _platform.setWasConnected(false);
      await _deleteApk(path);
      return;
    }

    final outcome = await _platform.installApk(path);
    _installing = false;

    // Clear the reconnect flag and delete the APK on settled outcomes even if
    // the window was closed while Android's installer was open.
    switch (outcome) {
      case ApkInstallOutcome.installed:
        await _deleteApk(path);
        if (!_disposed) {
          _emit(_state.copyWith(installing: false, apkPath: null));
        }
      case ApkInstallOutcome.aborted:
        await _platform.setWasConnected(false);
        if (_disposed) {
          await _deleteApk(path);
        } else {
          _emit(_state.copyWith(installing: false));
        }
      case ApkInstallOutcome.busy:
        if (!_disposed) {
          _emit(_state.copyWith(installing: false));
        }
      case ApkInstallOutcome.refused:
        await _platform.setWasConnected(false);
        await _deleteApk(path);
        if (!_disposed) {
          _emit(
            _state.copyWith(
              step: SelfUpdateStep.refused,
              apkPath: null,
              installing: false,
            ),
          );
        }
    }
  }

  /// Cancels any in-flight download and deletes a downloaded APK when no
  /// installer session is currently reading it.
  void cancel() {
    _waitingForInstallPermission = false;
    _cancellation?.cancel();
    _cancellation = null;
    if (!_installing) {
      final path = _state.apkPath;
      if (path != null) {
        _state = _state.copyWith(apkPath: null);
        _deleteApkSync(path);
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    cancel();
    super.dispose();
  }

  static const _progressStepBytes = 64 * 1024;

  static void _deleteApkSync(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    } on Object {
      // Best-effort cleanup.
    }
  }

  static Future<void> _deleteApk(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    } on Object {
      // Best-effort cleanup.
    }
  }
}
