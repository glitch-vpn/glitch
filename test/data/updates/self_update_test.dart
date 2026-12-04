// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/post_update_reconnect.dart';
import 'package:glitch_vpn/app/self_update_flow.dart';
import 'package:glitch_vpn/data/updates/app_update.dart';
import 'package:glitch_vpn/data/updates/app_update_downloader.dart';
import 'package:glitch_vpn/data/updates/release_manifest.dart';
import 'package:glitch_vpn/data/updates/self_update_platform.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

class _FakeSelfUpdatePlatform implements SelfUpdatePlatform {
  List<String> abis = const ['arm64-v8a'];
  bool canInstall = true;
  bool openedSettings = false;
  ApkInstallOutcome installOutcome = ApkInstallOutcome.installed;
  Completer<ApkInstallOutcome>? pendingInstall;
  final List<String> installedPaths = [];
  bool _wasConnected = false;

  bool get storedWasConnected => _wasConnected;

  @override
  Future<List<String>> supportedAbis() async => abis;

  @override
  Future<bool> canRequestPackageInstalls() async => canInstall;

  @override
  Future<bool> openInstallSettings() async {
    openedSettings = true;
    return true;
  }

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async {
    installedPaths.add(filePath);
    if (pendingInstall case final pending?) return pending.future;
    return installOutcome;
  }

  @override
  Future<void> setWasConnected(bool wasConnected) async {
    _wasConnected = wasConnected;
  }

  @override
  Future<void> markReconnectDone({required bool succeeded}) async {}
}

ReleaseManifest _releaseWithApk() => ReleaseManifest(
  version: '1.4.0',
  security: false,
  play: false,
  notes: const {'en': 'Fixes.'},
  apks: {
    'arm64-v8a': ReleaseApk(
      file: 'GlitchVPN-1.4.0-arm64-v8a.apk',
      sha256: 'a' * 64,
      sizeBytes: 31 * 1024 * 1024,
    ),
  },
);

void main() {
  group('flavour gate', () {
    test('enables self-update only for the github Android build', () {
      expect(isGithubAndroidBuild(isAndroid: true, flavor: 'github'), isTrue);
      expect(isGithubAndroidBuild(isAndroid: true, flavor: 'play'), isFalse);
      expect(isGithubAndroidBuild(isAndroid: true, flavor: null), isFalse);
      expect(isGithubAndroidBuild(isAndroid: false, flavor: 'github'), isFalse);
    });

    test(
      'play flavour never offers selfUpdate even when not installed from Play',
      () async {
        final container = ProviderContainer(
          overrides: [
            installedFromPlayProvider.overrideWith((ref) async => false),
            selfUpdateSupportedProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        expect(
          await container.read(appUpdateTargetProvider.future),
          AppUpdateTarget.release,
        );
      },
    );

    test('Play install takes precedence over github flavour', () async {
      final container = ProviderContainer(
        overrides: [
          installedFromPlayProvider.overrideWith((ref) async => true),
          selfUpdateSupportedProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(appUpdateTargetProvider.future),
        AppUpdateTarget.play,
      );
    });

    test('github Android install not from Play offers selfUpdate', () async {
      final container = ProviderContainer(
        overrides: [
          installedFromPlayProvider.overrideWith((ref) async => false),
          selfUpdateSupportedProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);

      expect(
        await container.read(appUpdateTargetProvider.future),
        AppUpdateTarget.selfUpdate,
      );
    });
  });

  group('post-update reconnect', () {
    test('counts connected and connecting as on', () {
      expect(vpnWasOnForUpdate(VpnStatus.connected), isTrue);
      expect(vpnWasOnForUpdate(VpnStatus.connecting), isTrue);
      expect(vpnWasOnForUpdate(VpnStatus.disconnected), isFalse);
      expect(vpnWasOnForUpdate(VpnStatus.disconnecting), isFalse);
      expect(vpnWasOnForUpdate(VpnStatus.error), isFalse);
    });

    test(
      'reconnects when input says VPN was on and reports connect outcome',
      () async {
        var connectCalls = 0;

        final succeeded = await runPostUpdateReconnect(
          wasConnected: true,
          connect: () async {
            connectCalls++;
            return true;
          },
        );
        final failed = await runPostUpdateReconnect(
          wasConnected: true,
          connect: () async {
            connectCalls++;
            return false;
          },
        );

        expect(succeeded, isTrue);
        expect(failed, isFalse);
        expect(connectCalls, 2);
      },
    );

    test(
      'does nothing and needs no retry when input says VPN was off',
      () async {
        var connectCalls = 0;

        final succeeded = await runPostUpdateReconnect(
          wasConnected: false,
          connect: () async {
            connectCalls++;
            return true;
          },
        );

        expect(succeeded, isTrue);
        expect(connectCalls, 0);
      },
    );

    test('skips connect when tunnel is already up (always-on VPN)', () async {
      var connectCalls = 0;

      final succeeded = await runPostUpdateReconnect(
        wasConnected: true,
        isAlreadyOn: () async => true,
        connect: () async {
          connectCalls++;
          return true;
        },
      );

      expect(succeeded, isTrue);
      expect(connectCalls, 0);
    });
  });

  group('SelfUpdateController', () {
    test(
      'walks allow-installs step, resumes into download, and stores was-on before install',
      () async {
        final platform = _FakeSelfUpdatePlatform()..canInstall = false;
        final controller = SelfUpdateController(
          release: _releaseWithApk(),
          platform: platform,
          isVpnConnected: () => true,
          download: ({
            required uri,
            required fileName,
            required expectedSha256,
            int? expectedSizeBytes,
            required onProgress,
            required cancellation,
          }) async {
            onProgress(12 * 1024 * 1024, 31 * 1024 * 1024);
            return const ApkDownloadReady('/tmp/update.apk');
          },
        );
        addTearDown(controller.dispose);

        await controller.start();
        expect(controller.state.step, SelfUpdateStep.allow);

        await controller.openInstallSettings();
        expect(platform.openedSettings, isTrue);

        // Returning without permission returns to offer without error.
        await controller.onAppResumed();
        expect(controller.state.step, SelfUpdateStep.offer);

        // Trying again, granting permission, and resuming starts download + install.
        await controller.start();
        expect(controller.state.step, SelfUpdateStep.allow);
        platform.canInstall = true;
        await controller.onAppResumed();

        expect(controller.state.step, SelfUpdateStep.install);
        expect(controller.state.vpnConnected, isTrue);
        expect(platform.storedWasConnected, isTrue);
        expect(platform.installedPaths, ['/tmp/update.apk']);
      },
    );

    test(
      'clears was-on if user dismisses installer and stays on install step',
      () async {
        final platform =
            _FakeSelfUpdatePlatform()
              ..installOutcome = ApkInstallOutcome.aborted;
        final controller = SelfUpdateController(
          release: _releaseWithApk(),
          platform: platform,
          isVpnConnected: () => true,
          download:
              ({
                required uri,
                required fileName,
                required expectedSha256,
                int? expectedSizeBytes,
                required onProgress,
                required cancellation,
              }) async => const ApkDownloadReady('/tmp/update.apk'),
        );
        addTearDown(controller.dispose);

        await controller.start();

        expect(controller.state.step, SelfUpdateStep.install);
        expect(platform.storedWasConnected, isFalse);
      },
    );

    test('moves to refused when Android refuses the APK', () async {
      final platform =
          _FakeSelfUpdatePlatform()..installOutcome = ApkInstallOutcome.refused;
      final controller = SelfUpdateController(
        release: _releaseWithApk(),
        platform: platform,
        isVpnConnected: () => true,
        download:
            ({
              required uri,
              required fileName,
              required expectedSha256,
              int? expectedSizeBytes,
              required onProgress,
              required cancellation,
            }) async => const ApkDownloadReady('/tmp/nonexistent.apk'),
      );
      addTearDown(controller.dispose);

      await controller.start();

      expect(controller.state.step, SelfUpdateStep.refused);
      expect(platform.storedWasConnected, isFalse);
    });

    test(
      'treats busy as a no-op without clearing was-on, deleting the APK, or refusing',
      () async {
        expect(parseApkInstallOutcome('busy'), ApkInstallOutcome.busy);
        expect(
          parseApkInstallOutcome('installed'),
          ApkInstallOutcome.installed,
        );
        expect(parseApkInstallOutcome('aborted'), ApkInstallOutcome.aborted);
        expect(parseApkInstallOutcome('other'), ApkInstallOutcome.refused);

        final tempDir = Directory.systemTemp.createTempSync(
          'self_update_busy_',
        );
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final apk = File('${tempDir.path}/update.apk')
          ..writeAsBytesSync([1, 2]);

        final platform =
            _FakeSelfUpdatePlatform()..installOutcome = ApkInstallOutcome.busy;
        final controller = SelfUpdateController(
          release: _releaseWithApk(),
          platform: platform,
          isVpnConnected: () => true,
          initialState: SelfUpdateState(
            step: SelfUpdateStep.install,
            apkPath: apk.path,
          ),
        );
        addTearDown(controller.dispose);

        await controller.installDownloaded();

        expect(controller.state.step, SelfUpdateStep.install);
        expect(controller.state.installing, isFalse);
        expect(controller.state.apkPath, apk.path);
        expect(apk.existsSync(), isTrue);
        expect(platform.storedWasConnected, isTrue);
      },
    );

    test(
      'refuses a fetched release whose version differs and installs nothing',
      () async {
        final platform = _FakeSelfUpdatePlatform();
        var downloaded = false;
        final controller = SelfUpdateController(
          release: const ReleaseManifest(
            version: '1.4.0',
            security: false,
            play: false,
            notes: {'en': 'Notes'},
          ),
          platform: platform,
          isVpnConnected: () => true,
          refreshManifest:
              () async => const ReleaseManifest(
                version: '1.5.0',
                security: false,
                play: false,
                notes: {'en': 'Newer'},
                apks: {
                  'arm64-v8a': ReleaseApk(
                    file: 'GlitchVPN-1.5.0-arm64-v8a.apk',
                    sha256:
                        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
                    sizeBytes: 34 * 1024 * 1024,
                  ),
                },
              ),
          download: ({
            required uri,
            required fileName,
            required expectedSha256,
            int? expectedSizeBytes,
            required onProgress,
            required cancellation,
          }) async {
            downloaded = true;
            return const ApkDownloadReady('/tmp/update.apk');
          },
        );
        addTearDown(controller.dispose);

        await controller.start();

        expect(controller.state.step, SelfUpdateStep.refused);
        expect(downloaded, isFalse);
        expect(platform.installedPaths, isEmpty);
        expect(platform.storedWasConnected, isFalse);
      },
    );

    test('maps damaged and network failures to their steps', () async {
      final platform = _FakeSelfUpdatePlatform();
      ApkDownloadResult nextResult = const ApkDownloadHashMismatch();
      final controller = SelfUpdateController(
        release: _releaseWithApk(),
        platform: platform,
        isVpnConnected: () => false,
        download:
            ({
              required uri,
              required fileName,
              required expectedSha256,
              int? expectedSizeBytes,
              required onProgress,
              required cancellation,
            }) async => nextResult,
      );
      addTearDown(controller.dispose);

      await controller.start();
      expect(controller.state.step, SelfUpdateStep.damaged);

      nextResult = const ApkDownloadNetworkFailed();
      await controller.start();
      expect(controller.state.step, SelfUpdateStep.network);
    });

    test(
      'ignores a second install call while one is pending and keeps was-on true',
      () async {
        final tempDir = Directory.systemTemp.createTempSync('self_update_1_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final apk = File('${tempDir.path}/update.apk')
          ..writeAsBytesSync([1, 2]);

        final pending = Completer<ApkInstallOutcome>();
        final platform = _FakeSelfUpdatePlatform()..pendingInstall = pending;
        final controller = SelfUpdateController(
          release: _releaseWithApk(),
          platform: platform,
          isVpnConnected: () => true,
          initialState: SelfUpdateState(
            step: SelfUpdateStep.install,
            apkPath: apk.path,
          ),
        );
        addTearDown(controller.dispose);

        final first = controller.installDownloaded();
        final second = controller.installDownloaded();
        await second;

        expect(controller.state.installing, isTrue);
        expect(platform.installedPaths, [apk.path]);
        expect(platform.storedWasConnected, isTrue);

        pending.complete(ApkInstallOutcome.installed);
        await first;

        expect(controller.state.installing, isFalse);
        expect(apk.existsSync(), isFalse);
        expect(platform.storedWasConnected, isTrue);
      },
    );

    test('deletes APK after dismissed installer followed by Later', () async {
      final tempDir = Directory.systemTemp.createTempSync('self_update_2_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final apk = File('${tempDir.path}/update.apk')..writeAsBytesSync([1, 2]);

      final platform =
          _FakeSelfUpdatePlatform()..installOutcome = ApkInstallOutcome.aborted;
      final controller = SelfUpdateController(
        release: _releaseWithApk(),
        platform: platform,
        isVpnConnected: () => true,
        initialState: SelfUpdateState(
          step: SelfUpdateStep.install,
          apkPath: apk.path,
        ),
      );

      await controller.installDownloaded();
      expect(apk.existsSync(), isTrue);
      expect(platform.storedWasConnected, isFalse);

      // User taps Later, which cancels and disposes the controller.
      controller.dispose();
      expect(apk.existsSync(), isFalse);
    });

    test(
      'clears was-on and deletes APK if aborted or refused arrives after dispose',
      () async {
        for (final outcome in [
          ApkInstallOutcome.aborted,
          ApkInstallOutcome.refused,
        ]) {
          final tempDir = Directory.systemTemp.createTempSync('self_update_3_');
          addTearDown(() => tempDir.deleteSync(recursive: true));
          final apk = File('${tempDir.path}/update.apk')
            ..writeAsBytesSync([1, 2]);

          final pending = Completer<ApkInstallOutcome>();
          final platform = _FakeSelfUpdatePlatform()..pendingInstall = pending;
          final controller = SelfUpdateController(
            release: _releaseWithApk(),
            platform: platform,
            isVpnConnected: () => true,
            initialState: SelfUpdateState(
              step: SelfUpdateStep.install,
              apkPath: apk.path,
            ),
          );

          final call = controller.installDownloaded();
          await Future<void>.delayed(Duration.zero);
          expect(platform.storedWasConnected, isTrue);

          // Window closes before Android's installer returns.
          controller.dispose();
          pending.complete(outcome);
          await call;

          expect(platform.storedWasConnected, isFalse);
          expect(apk.existsSync(), isFalse);
        }
      },
    );
  });
}
