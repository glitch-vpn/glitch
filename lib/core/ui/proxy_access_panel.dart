// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/db/tables.dart';
import '../../data/live_session.dart';
import '../../data/repositories/proxy_settings.dart';
import '../../data/repositories/settings_repository.dart';
import '../../i18n/translations.g.dart';
import '../l10n/proxy_session.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_container_route.dart';
import 'glitch_settings_group.dart';

/// The address and credentials of the proxy, the same content in a drawer on
/// a wide shell and a sheet on a phone.
Future<void> showProxyAccess(BuildContext context) {
  final wide = context.shellMode.isWide;
  return showGlitchPanel(
    context,
    mode: context.shellMode,
    builder: (panel) {
      final shown = _shown(panel);
      return GlitchPanelContent(
        title: proxyModeWord(panel.t, shown.mode),
        icon: wide ? null : panel.tokens.icons.ipAddress,
        focusesField: false,
        body: const ProxyAccessRows(),
        footer: const ProxyAccessUrlButton(),
      );
    },
  );
}

class _ShownProxy {
  const _ShownProxy({
    required this.mode,
    required this.address,
    required this.credentials,
  });

  final ConnectionMode mode;
  final String address;
  final ProxyCredentials? credentials;
}

_ShownProxy _shown(BuildContext context) {
  final container = ProviderScope.containerOf(context);
  final preferences = container.read(preferencesProvider).value;
  final running = container.read(runningProxyProvider);
  return _proxyOf(preferences, running);
}

_ShownProxy _proxyOf(AppPreferences? preferences, SessionProxy? running) {
  final mode =
      running?.mode ?? preferences?.connectionMode ?? ConnectionMode.proxy;
  final port = running?.port ?? preferences?.proxy.port ?? defaultProxyPort;
  final credentials =
      proxyAsksLogin(mode, auth: preferences?.proxy.auth ?? false)
          ? preferences?.proxy.credentials
          : null;
  return _ShownProxy(
    mode: mode,
    address: proxyListenAddress(port),
    credentials: credentials,
  );
}

class ProxyAccessRows extends ConsumerWidget {
  const ProxyAccessRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final shown = _proxyOf(
      ref.watch(preferencesProvider).value,
      ref.watch(runningProxyProvider),
    );
    final credentials = shown.credentials;
    return GlitchSettingsGroup(
      children: [
        _CopyRow(label: translations.deviceLink.address, value: shown.address),
        if (credentials != null) ...[
          _CopyRow(label: translations.proxy.login, value: credentials.login),
          _CopyRow(
            label: translations.hotspot.password,
            value: credentials.password,
          ),
        ],
      ],
    );
  }
}

class ProxyAccessUrlButton extends ConsumerWidget {
  const ProxyAccessUrlButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = _proxyOf(
      ref.watch(preferencesProvider).value,
      ref.watch(runningProxyProvider),
    );
    return GlitchButton.secondary(
      label: context.t.proxy.copyAsUrl,
      icon: context.tokens.icons.copy,
      confirmsCopy: true,
      block: true,
      onPressed:
          () => Clipboard.setData(
            ClipboardData(
              text: proxyAccessUrl(
                address: shown.address,
                credentials: shown.credentials,
              ),
            ),
          ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GlitchSettingsValueRow(
      label: label,
      actions: [
        GlitchButton.icon(
          icon: tokens.icons.copy,
          semanticLabel: context.t.accessibility.copy,
          confirmsCopy: true,
          onPressed: () => Clipboard.setData(ClipboardData(text: value)),
        ),
      ],
      child: Text(
        value,
        style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
      ),
    );
  }
}
