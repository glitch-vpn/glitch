// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../core/format/units.dart';
import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_container_route.dart';
import '../core/ui/glitch_content_warning.dart';
import '../core/ui/glitch_dialog.dart';
import '../core/ui/glitch_progress_bar.dart';
import '../core/ui/own_route.dart';
import '../core/utils/open_url.dart';
import '../data/data_providers.dart';
import '../data/live_session.dart';
import '../data/updates/app_update.dart';
import '../data/updates/app_update_checker.dart';
import '../data/updates/release_manifest.dart';
import '../data/updates/self_update_platform.dart';
import '../i18n/translations.g.dart';
import 'autostart_update_line.dart';
import 'self_update_flow.dart';
import 'system_start_readiness.dart';
import 'tv_app_update.dart';

/// Whether [status] counts as the tunnel being up for the install step's line.
bool vpnWasOnForUpdate(VpnStatus status) =>
    status == VpnStatus.connected || status == VpnStatus.connecting;

/// Opens K47's update window for a version notice, reusing the live manifest
/// in memory when it is for the same version (carrying its APK list and size)
/// and otherwise reading the notes stored on the notice. Records the version as
/// shown so the daily listener does not reopen the window once the drawer closes.
Future<bool> showAppUpdateWindowForNotice(
  BuildContext context,
  WidgetRef ref, {
  required String version,
  required bool security,
  String? storedNotes,
}) async {
  if (!isNewerVersion(version, ref.read(appVersionProvider))) {
    return false;
  }
  final known = ref.read(appUpdateProvider).release;
  final release =
      known != null && known.version == version
          ? known
          : ReleaseManifest.fromStoredNotes(
            version: version,
            security: security,
            stored: storedNotes,
          );
  await ref.read(appUpdateProvider.notifier).windowShown(version);
  if (!context.mounted) return false;
  return showAppUpdateWindow(context, ref, release);
}

/// K47's window, F13's news kind: «Glitch 1.4.0», what is installed, the
/// release's notes and where Update leads. The security fix takes the warning
/// tone and F5's line. Resolves true when Update was chosen.
Future<bool> showAppUpdateWindow(
  BuildContext context,
  WidgetRef ref,
  ReleaseManifest release,
) async {
  final hold = ref.listenManual(appUpdateTargetProvider, (_, _) {});
  final AppUpdateTarget target;
  try {
    target = await ref.read(appUpdateTargetProvider.future);
  } finally {
    hold.close();
  }
  if (!context.mounted) return false;

  if (target == AppUpdateTarget.selfUpdate) {
    final platform = ref.read(selfUpdatePlatformProvider);
    final abis = await platform.supportedAbis();
    if (!context.mounted) return false;
    final apk = release.apkForAbis(abis);
    final controller = SelfUpdateController(
      release: release,
      platform: platform,
      isVpnConnected: () {
        final status = ref.read(reportedStatusProvider)?.status;
        return status != null && vpnWasOnForUpdate(status);
      },
      refreshManifest: () => _describedRelease(release.version),
      initialState: SelfUpdateState(apkSizeMb: apk?.sizeMb),
    );
    try {
      if (context.shellMode.isTelevision) {
        await showTvSelfUpdate(
          context,
          release: release,
          installedVersion: ref.read(appVersionProvider),
          controller: controller,
        );
      } else {
        await showGlitchDialogWidget<void>(
          context,
          mode: context.shellMode,
          scrimCancels: true,
          child: SelfUpdateDialog(
            release: release,
            installedVersion: ref.read(appVersionProvider),
            controller: controller,
            mode: context.shellMode,
            onOpenRelease:
                () => openExternalUrl(releasePageUrl(release.version)),
          ),
        );
      }
    } finally {
      controller.dispose();
    }
    return false;
  }

  final words = context.t.appUpdate;
  final content = AppUpdateContent(
    installedVersion: ref.read(appVersionProvider),
    security: release.security,
    paragraphs: release.paragraphsIn(LocaleSettings.currentLocale.languageCode),
    opens:
        target == AppUpdateTarget.play ? words.opens.play : words.opens.release,
  );
  final update =
      context.shellMode.isTelevision
          ? await showTvAppUpdate(context, release: release, content: content)
          : await showGlitchDialog(
            context,
            title: words.title(version: release.version),
            cancel: words.later,
            verb: words.update,
            mode: context.shellMode,
            icon:
                release.security
                    ? context.tokens.icons.shieldLock
                    : context.tokens.icons.download,
            tone:
                release.security
                    ? GlitchDialogTone.newsWarning
                    : GlitchDialogTone.news,
            content: content,
            scrimCancels: true,
          );
  if (update) {
    await openExternalUrl(
      target == AppUpdateTarget.play
          ? playPageUrl
          : releasePageUrl(release.version),
    );
  }
  return update;
}

Future<ReleaseManifest?> _describedRelease(String version) async {
  try {
    final body = await fetchReleaseAnswer(releaseManifestUri(version));
    return body == null ? null : ReleaseManifest.tryParse(body);
  } on Object {
    return null;
  }
}

/// Phone and tablet F13 dialog for the GitHub flavour's self-update
/// (VM1, VM13, VM15–VM19).
class SelfUpdateDialog extends StatefulWidget {
  const SelfUpdateDialog({
    required this.release,
    required this.installedVersion,
    required this.controller,
    required this.mode,
    required this.onOpenRelease,
    super.key,
  });

  final ReleaseManifest release;
  final String installedVersion;
  final SelfUpdateController controller;
  final ShellMode mode;
  final Future<void> Function() onOpenRelease;

  @override
  State<SelfUpdateDialog> createState() => _SelfUpdateDialogState();
}

class _SelfUpdateDialogState extends State<SelfUpdateDialog> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: widget.controller.onAppResumed);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _close() {
    widget.controller.cancel();
    closeOwnRoute(context);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final words = context.t.appUpdate;
    final desktop = widget.mode.isDesktopScope;
    final tablet = widget.mode == ShellMode.tablet;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        if (state.step == SelfUpdateStep.allow) {
          return GlitchDialog(
            title: words.allow.title,
            cancel: context.t.common.cancel,
            verb: words.openSettings,
            icon: tokens.icons.settings,
            tone: GlitchDialogTone.news,
            desktop: desktop,
            tablet: tablet,
            onCancel: _close,
            onVerb: widget.controller.openInstallSettings,
            content: Text(
              words.allow.line,
              style: tokens.typography.body.copyWith(color: colors.strongMuted),
            ),
          );
        }

        final (cancelLabel, verbLabel, verbEnabled, onVerb) = switch (state
            .step) {
          SelfUpdateStep.offer => (
            words.later,
            words.update,
            true,
            widget.controller.start,
          ),
          SelfUpdateStep.downloading => (
            context.t.common.cancel,
            words.update,
            false,
            null,
          ),
          SelfUpdateStep.install => (
            words.later,
            words.install,
            !state.installing,
            state.installing ? null : widget.controller.installDownloaded,
          ),
          SelfUpdateStep.network || SelfUpdateStep.damaged => (
            words.later,
            words.tryAgain,
            true,
            widget.controller.start,
          ),
          SelfUpdateStep.refused => (
            words.later,
            words.openRelease,
            true,
            () async {
              closeOwnRoute(context);
              await widget.onOpenRelease();
            },
          ),
          SelfUpdateStep.allow => (words.later, words.update, true, null),
        };

        return GlitchDialog(
          title: words.title(version: widget.release.version),
          cancel: cancelLabel,
          verb: verbLabel,
          verbEnabled: verbEnabled,
          icon:
              widget.release.security
                  ? tokens.icons.shieldLock
                  : tokens.icons.download,
          tone:
              widget.release.security
                  ? GlitchDialogTone.newsWarning
                  : GlitchDialogTone.news,
          desktop: desktop,
          tablet: tablet,
          onCancel: _close,
          onVerb: onVerb,
          content: Consumer(
            builder:
                (context, ref, _) => AppUpdateContent(
                  installedVersion: widget.installedVersion,
                  security: widget.release.security,
                  paragraphs: widget.release.paragraphsIn(
                    LocaleSettings.currentLocale.languageCode,
                  ),
                  status: selfUpdateStatusWidget(context, ref, state),
                ),
          ),
        );
      },
    );
  }
}

/// The status line over the buttons for a self-update step (shared by phone,
/// tablet and TV). The install step follows [systemStartReadinessProvider].
Widget? selfUpdateStatusWidget(
  BuildContext context,
  WidgetRef ref,
  SelfUpdateState state,
) {
  final tokens = context.tokens;
  final colors = tokens.colors;
  final words = context.t.appUpdate;
  final muted = tokens.typography.bodyS.copyWith(color: colors.mutedFg);
  final danger = tokens.typography.bodyS.copyWith(color: colors.dangerFg);

  return switch (state.step) {
    SelfUpdateStep.offer =>
      state.apkSizeMb == null
          ? null
          : Text(words.opens.download(size: state.apkSizeMb!), style: muted),
    SelfUpdateStep.downloading => AppUpdateDownloadProgress(
      receivedBytes: state.receivedBytes,
      totalBytes: state.totalBytes,
    ),
    SelfUpdateStep.install => autostartInstallStatus(
      context,
      ref,
      vpnConnected: state.vpnConnected,
      readiness: shownStartReadiness(ref.watch(systemStartReadinessProvider)),
    ),
    SelfUpdateStep.network => Text(words.failed.network, style: danger),
    SelfUpdateStep.damaged => Text(words.failed.damaged, style: danger),
    SelfUpdateStep.refused => Text(words.failed.refused, style: danger),
    SelfUpdateStep.allow => null,
  };
}

/// K17's download progress bar and tally line (VM15, TV146).
class AppUpdateDownloadProgress extends StatelessWidget {
  const AppUpdateDownloadProgress({
    required this.receivedBytes,
    this.totalBytes,
    super.key,
  });

  final int receivedBytes;
  final int? totalBytes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final units = context.t.notification.units;
    final total = totalBytes;
    final value =
        total == null || total <= 0 || receivedBytes >= total
            ? null
            : receivedBytes / total;
    final tally =
        total == null
            ? formatBytes(receivedBytes, units)
            : '${formatBytes(receivedBytes, units)} / ${formatBytes(total, units)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacing2xs,
      children: [
        GlitchProgressBar(value: value),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                context.t.settings.routing.geo.downloading,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
              ),
            ),
            SizedBox(width: tokens.metrics.spacingXs),
            Text(
              tally,
              style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
            ),
          ],
        ),
      ],
    );
  }
}

/// What the window carries under its title, on every shell: the security fix's
/// F5 warning, the installed version, the notes and where Update leads (or the
/// live self-update status widget).
class AppUpdateContent extends StatelessWidget {
  const AppUpdateContent({
    required this.installedVersion,
    required this.security,
    required this.paragraphs,
    this.opens,
    this.status,
    super.key,
  });

  final String installedVersion;
  final bool security;
  final List<String> paragraphs;
  final String? opens;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final footer =
        status ??
        (opens == null
            ? null
            : Text(
              opens!,
              style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
            ));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingMd,
      children: [
        if (security)
          GlitchContentWarning(text: context.t.appUpdate.securityNote),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: metrics.spacingXs,
          children: [
            Text(
              context.t.appUpdate.installed,
              style: tokens.typography.labelS.copyWith(color: colors.mutedFg),
            ),
            Flexible(
              child: Text(
                installedVersion,
                style: tokens.typography.codeS.copyWith(
                  color: colors.strongMuted,
                ),
              ),
            ),
          ],
        ),
        if (paragraphs.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingXs,
            children: [
              for (final paragraph in paragraphs)
                Text(
                  paragraph,
                  style: tokens.typography.body.copyWith(
                    color: colors.strongMuted,
                  ),
                ),
            ],
          ),
        if (footer != null) footer,
      ],
    );
  }
}
