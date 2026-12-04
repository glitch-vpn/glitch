// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_container_route.dart';
import '../core/ui/glitch_content_warning.dart';
import '../core/ui/glitch_dialog.dart';
import '../core/utils/open_url.dart';
import '../data/data_providers.dart';
import '../data/updates/app_update.dart';
import '../data/updates/release_manifest.dart';
import '../i18n/translations.g.dart';

/// K47's window, F13's news kind: «Glitch VPN 1.4.0», what is installed, the
/// release's notes and where Update leads. The security fix takes the warning
/// tone and F5's line. Resolves true when Update was chosen.
Future<bool> showAppUpdateWindow(
  BuildContext context,
  WidgetRef ref,
  ReleaseManifest release,
) async {
  final words = context.t.appUpdate;
  final target = await ref.read(appUpdateTargetProvider.future);
  if (!context.mounted) return false;

  final paragraphs = release.paragraphsIn(
    LocaleSettings.currentLocale.languageCode,
  );
  final update = await showGlitchDialog(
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
        release.security ? GlitchDialogTone.newsWarning : GlitchDialogTone.news,
    content: _UpdateContent(
      installedVersion: ref.read(appVersionProvider),
      security: release.security,
      paragraphs: paragraphs,
      opens:
          target == AppUpdateTarget.play
              ? words.opens.play
              : words.opens.release,
    ),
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

class _UpdateContent extends StatelessWidget {
  const _UpdateContent({
    required this.installedVersion,
    required this.security,
    required this.paragraphs,
    required this.opens,
  });

  final String installedVersion;
  final bool security;
  final List<String> paragraphs;
  final String opens;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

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
        Text(
          opens,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}
