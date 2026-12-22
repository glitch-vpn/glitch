// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/tables.dart';
import '../../data/live_session.dart';
import '../../data/repositories/proxy_settings.dart';
import '../../i18n/translations.g.dart';
import '../l10n/proxy_session.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import '../utils/secret_clipboard.dart';
import 'glitch_button.dart';
import 'glitch_container_route.dart';
import 'glitch_settings_group.dart';

/// The address and credentials of the proxy, the same content in a drawer on
/// a wide shell and a sheet on a phone.
Future<void> showProxyAccess(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  final running = container.read(runningProxyProvider);
  if (running == null || running.port == null) return;
  final mode = running.mode;
  final wide = context.shellMode.isWide;
  return showGlitchPanel(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: proxyModeWord(panel.t, mode),
          icon: wide ? null : panel.tokens.icons.ipAddress,
          focusesField: false,
          body: _ProxyAccessRows(mode: mode),
          footer: _ProxyAccessUrlButton(mode: mode),
        ),
  );
}

SessionProxy? _listeningProxy(WidgetRef ref, ConnectionMode mode) {
  if (!ref.watch(connectionPhaseProvider).carriesSession) {
    return null;
  }
  final running = ref.watch(runningProxyProvider);
  return running?.mode == mode ? running : null;
}

class _ProxyAccessRows extends ConsumerWidget {
  const _ProxyAccessRows({required this.mode});

  final ConnectionMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final running = _listeningProxy(ref, mode);
    if (running == null) return Text(proxyNotRunning(translations, mode));
    final address = proxyListenAddress(running.port);
    if (address == null) return const SizedBox.shrink();
    final credentials = running.credentials;
    return GlitchSettingsGroup(
      children: [
        _CopyRow(label: translations.deviceLink.address, value: address),
        if (credentials != null) ...[
          _CopyRow(
            label: translations.proxy.login,
            value: credentials.login,
            secret: true,
          ),
          _CopyRow(
            label: translations.hotspot.password,
            value: credentials.password,
            secret: true,
          ),
        ],
      ],
    );
  }
}

class _ProxyAccessUrlButton extends ConsumerWidget {
  const _ProxyAccessUrlButton({required this.mode});

  final ConnectionMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = _listeningProxy(ref, mode);
    if (running == null || !running.canCopyUrl) return const SizedBox.shrink();
    final address = proxyListenAddress(running.port);
    if (address == null) return const SizedBox.shrink();
    return GlitchButton.secondary(
      label: context.t.proxy.copyAsUrl,
      icon: context.tokens.icons.copy,
      confirmsCopy: true,
      block: true,
      onPressed:
          () => copySecret(
            proxyAccessUrl(address: address, credentials: running.credentials),
          ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    this.secret = false,
  });

  final String label;
  final String value;

  /// Copied as a secret, and drawn but never read out: another app's service
  /// can read what a screen reader is given.
  final bool secret;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GlitchSettingsValueRow(
      label: label,
      actions: [
        GlitchButton.icon(
          icon: tokens.icons.copy,
          semanticLabel: '${context.t.accessibility.copy}: $label',
          confirmsCopy: true,
          onPressed:
              () =>
                  secret
                      ? copySecret(value)
                      : Clipboard.setData(ClipboardData(text: value)),
        ),
      ],
      child: ExcludeSemantics(
        excluding: secret,
        child: Text(
          value,
          style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
        ),
      ),
    );
  }
}
