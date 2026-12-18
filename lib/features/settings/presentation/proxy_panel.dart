// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/proxy_settings.dart';
import '../../../data/vpn/vpn_service.dart' show ConnectFailure;
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';

/// The check the panel uses for a port another program holds. Tests replace
/// it; the default asks the loopback address.
final proxyPortProbeProvider = Provider<Future<bool> Function(int port)>(
  (ref) => loopbackProxyPortIsTaken,
);

/// A stand-in for the running session's port. Null reads [runningProxyProvider].
final proxySessionHoldsPortProvider = Provider<bool Function(int port)?>(
  (ref) => null,
);

/// Whether [port] is already taken on this device's loopback. A failure to
/// bind for any other reason is not reported as taken: Connect says what
/// happened.
Future<bool> loopbackProxyPortIsTaken(int port) async {
  try {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    await socket.close();
    return false;
  } on SocketException catch (error) {
    final code = error.osError?.errorCode;
    return code == 48 || code == 98 || code == 10048;
  }
}

/// Runs the panel's writes before the close decides whether to reconnect, so
/// a field that still has focus is stored first.
class _PanelCommit {
  Future<void> Function()? run;

  Future<void> call() => run?.call() ?? Future<void>.value();
}

/// K15's Proxy panel: one body in the desktop's drawer and the phone's sheet.
/// Fields are stored when they lose focus. Closing a changed panel reconnects
/// an active session if the close is the latest connection action.
Future<void> showProxyPanel(BuildContext context, WidgetRef ref) {
  final opened = ref.read(preferencesProvider).value;
  final commit = _PanelCommit();
  final portIsTaken = ref.read(proxyPortProbeProvider);
  final holds =
      ref.read(proxySessionHoldsPortProvider) ??
      (int port) => _runningSessionHolds(ref, port);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    onClosed: () {
      final report = connectFailureReporter(context);
      final starts = ref.read(sessionStartProvider.notifier);
      final closingGeneration = starts.generation;
      unawaited(() async {
        await commit();
        if (!context.mounted) return;
        // The preferences stream can still be on its way. The row is what
        // was stored.
        final now = await ref.read(settingsRepositoryProvider).read();
        if (!context.mounted || opened == null) return;
        if (now.connectionMode != opened.connectionMode ||
            now.proxy == opened.proxy) {
          return;
        }
        // A connection action can finish while the panel's writes settle.
        if (starts.cancelledSince(closingGeneration) ||
            ref.read(sessionStartProvider) != PendingStart.none ||
            !sessionIsLive(ref)) {
          return;
        }
        final Result<void, ConnectFailure> result = await ref.read(
          proxyPanelReconnectProvider,
        )(opened.connectionMode);
        if (context.mounted) report(result);
      }());
    },
    builder: (panel) {
      final labels = panel.t.proxy;
      return GlitchPanelContent(
        title: labels.mode.proxy,
        icon: panel.tokens.icons.device,
        focusesField: false,
        body: _ProxyPanel(
          commit: commit,
          portIsTaken: portIsTaken,
          sessionHoldsPort: holds,
        ),
      );
    },
  );
}

bool _runningSessionHolds(WidgetRef ref, int port) {
  final running = ref.read(runningProxyProvider);
  return running != null && running.port == port;
}

/// Digits only, five at most: 65535 is the longest port the field can hold.
String proxyPortFieldText(String value) {
  final digits = String.fromCharCodes(
    value.codeUnits.where((unit) => unit >= 0x30 && unit <= 0x39),
  );
  return digits.length > 5 ? digits.substring(0, 5) : digits;
}

/// The characters a login or a password may hold, cut at the SOCKS5 length.
String proxyCredentialFieldText(String value) {
  final kept = String.fromCharCodes(
    value.codeUnits.where(isProxyCredentialCharacter),
  );
  return kept.length > maximumProxyCredentialLength
      ? kept.substring(0, maximumProxyCredentialLength)
      : kept;
}

class _ProxyPanel extends ConsumerStatefulWidget {
  const _ProxyPanel({
    required this.commit,
    required this.portIsTaken,
    required this.sessionHoldsPort,
  });

  final _PanelCommit commit;
  final Future<bool> Function(int port) portIsTaken;
  final bool Function(int port) sessionHoldsPort;

  @override
  ConsumerState<_ProxyPanel> createState() => _ProxyPanelState();
}

class _ProxyPanelState extends ConsumerState<_ProxyPanel> {
  late final TextEditingController _port;
  late final TextEditingController _login;
  late final TextEditingController _password;
  late final FocusNode _portFocus;
  late final FocusNode _loginFocus;
  late final FocusNode _passwordFocus;

  var _portOutOfRange = false;
  var _portTaken = false;
  var _probeSerial = 0;

  /// The proxy the preferences hold, which a blur compares before it writes.
  ProxySettings get _stored =>
      ref.read(preferencesProvider).value?.proxy ?? const ProxySettings();

  @override
  void initState() {
    super.initState();
    final proxy = _stored;
    _port = TextEditingController(text: '${proxy.port}');
    _login = TextEditingController(text: proxy.login ?? '');
    _password = TextEditingController(text: proxy.password ?? '');
    _portFocus = FocusNode()..addListener(_portBlurred);
    _loginFocus = FocusNode()..addListener(_loginBlurred);
    _passwordFocus = FocusNode()..addListener(_passwordBlurred);
    widget.commit.run = _commitAll;
    unawaited(_probe(proxy.port));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(preferencesProvider, (_, next) {
      final proxy = next.value?.proxy;
      if (proxy != null) _showStored(proxy);
    });
    return _panel(context);
  }

  @override
  void dispose() {
    if (widget.commit.run != null) widget.commit.run = null;
    _portFocus.dispose();
    _loginFocus.dispose();
    _passwordFocus.dispose();
    _port.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  void _portBlurred() {
    if (!_portFocus.hasFocus) unawaited(_commitPort());
  }

  void _loginBlurred() {
    if (!_loginFocus.hasFocus) {
      unawaited(_commitCredentials(savePassword: false));
    }
  }

  void _passwordBlurred() {
    if (!_passwordFocus.hasFocus) {
      unawaited(_commitCredentials(saveLogin: false));
    }
  }

  Future<void> _commitAll() async {
    // Both writes read their fields before the closing route can dispose them.
    await Future.wait([
      _commitPort(checkAvailability: false),
      _commitCredentials(),
    ]);
  }

  void _keepPort(String value) {
    final kept = proxyPortFieldText(value);
    if (kept == _port.text) return;
    _port.value = TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }

  void _keepCredential(TextEditingController controller, String value) {
    final kept = proxyCredentialFieldText(value);
    if (kept == controller.text) return;
    controller.value = TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }

  Future<void> _commitPort({bool checkAvailability = true}) async {
    final stored = _stored.port;
    final text = _port.text;
    if (text.isEmpty) {
      _port.text = '$stored';
      if (mounted) setState(() => _portOutOfRange = false);
      if (checkAvailability) await _probe(stored);
      return;
    }
    final port = int.tryParse(text);
    if (port == null || !isValidProxyPort(port)) {
      if (mounted) {
        setState(() {
          _portOutOfRange = true;
          _portTaken = false;
        });
      }
      return;
    }
    if (mounted) setState(() => _portOutOfRange = false);
    if (port != stored) {
      final result = await ref
          .read(settingsRepositoryProvider)
          .setProxyPort(port);
      if (!mounted) return;
      repositoryFailureReporter(context)(result);
      if (result is Err) {
        _port.text = '$stored';
        return;
      }
    }
    if (checkAvailability) await _probe(port);
  }

  Future<void> _probe(int port) async {
    if (!isValidProxyPort(port)) return;
    final serial = ++_probeSerial;
    if (widget.sessionHoldsPort(port)) {
      if (mounted && serial == _probeSerial) setState(() => _portTaken = false);
      return;
    }
    final taken = await widget.portIsTaken(port);
    if (!mounted || serial != _probeSerial) return;
    setState(() => _portTaken = taken);
  }

  Future<void> _commitCredentials({
    bool saveLogin = true,
    bool savePassword = true,
  }) async {
    final stored = _stored;
    final storedLogin = stored.login ?? '';
    final storedPassword = stored.password ?? '';
    final login =
        saveLogin ? _credentialOrStored(_login, storedLogin) : storedLogin;
    final password =
        savePassword
            ? _credentialOrStored(_password, storedPassword)
            : storedPassword;
    if (!isValidProxyCredential(login) || !isValidProxyCredential(password)) {
      if (saveLogin) _login.text = storedLogin;
      if (savePassword) _password.text = storedPassword;
      return;
    }
    if (login == storedLogin && password == storedPassword) return;
    final result = await ref
        .read(settingsRepositoryProvider)
        .setProxyCredentials(login: login, password: password);
    if (!mounted) return;
    repositoryFailureReporter(context)(result);
    if (result case Err()) {
      if (saveLogin && _login.text == login) _login.text = storedLogin;
      if (savePassword && _password.text == password) {
        _password.text = storedPassword;
      }
    }
  }

  String _credentialOrStored(TextEditingController field, String stored) {
    final draft = field.text;
    if (isValidProxyCredential(draft)) return draft;
    field.text = stored;
    return stored;
  }

  Future<void> _setLogin(bool on) async {
    if (!on) {
      final labels = context.t.proxy.disableAuth;
      final turnedOff = await showGlitchDialog(
        context,
        title: labels.title,
        body: labels.body,
        cancel: context.t.common.cancel,
        verb: context.t.settings.killSwitch.keep.turnOff,
        icon: context.tokens.icons.proxyLogin,
        mode: context.shellMode,
        tone: GlitchDialogTone.neutral,
      );
      if (!turnedOff || !mounted) return;
    }
    final result = await ref.read(settingsRepositoryProvider).setProxyAuth(on);
    if (!mounted) return;
    repositoryFailureReporter(context)(result);
  }

  Future<void> _newPassword() async {
    final login = _stored.login;
    if (login == null || !isValidProxyCredential(login)) return;
    final password = mintProxyPassword();
    final result = await ref
        .read(settingsRepositoryProvider)
        .setProxyCredentials(login: login, password: password);
    if (!mounted) return;
    repositoryFailureReporter(context)(result);
    if (result is Ok && !_passwordFocus.hasFocus) _password.text = password;
  }

  Widget _panel(BuildContext context) {
    final preferences = ref.watch(preferencesProvider).value;
    final proxy = preferences?.proxy ?? const ProxySettings();
    final system = preferences?.connectionMode == ConnectionMode.systemProxy;
    final login = !system && proxy.auth;
    final labels = context.t.proxy;
    final tokens = context.tokens;

    final portMessage =
        _portOutOfRange
            ? labels.port.range
            : _portTaken
            ? labels.port.inUse
            : null;

    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          label: context.t.record.port,
          description: portMessage,
          descriptionColor: portMessage == null ? null : tokens.colors.dangerFg,
          control: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: 96 * tokens.metrics.scale,
              child: GlitchField(
                key: const Key('proxy-port-field'),
                type: GlitchFieldType.config,
                controller: _port,
                focusNode: _portFocus,
                minLines: 1,
                singleValue: true,
                messageLine: false,
                keyboardType: TextInputType.number,
                tone:
                    portMessage == null
                        ? GlitchFieldTone.none
                        : GlitchFieldTone.error,
                onChanged: _keepPort,
              ),
            ),
          ),
        ),
        if (!system)
          GlitchSettingsRow(
            key: const Key('proxy-auth'),
            label: labels.auth,
            control: GlitchRowToggle(value: proxy.auth),
            onTap: () => _setLogin(!proxy.auth),
          ),
        if (login)
          GlitchSettingsValueRow(
            label: labels.login,
            actions: [
              GlitchButton.icon(
                icon: tokens.icons.copy,
                semanticLabel: context.t.accessibility.copy,
                confirmsCopy: true,
                onPressed:
                    () => Clipboard.setData(ClipboardData(text: _login.text)),
              ),
            ],
            control: true,
            child: GlitchField(
              key: const Key('proxy-login-field'),
              type: GlitchFieldType.config,
              controller: _login,
              focusNode: _loginFocus,
              minLines: 1,
              singleValue: true,
              messageLine: false,
              onChanged: (value) => _keepCredential(_login, value),
            ),
          ),
        if (login)
          GlitchSettingsValueRow(
            label: context.t.hotspot.password,
            actions: [
              GlitchButton.icon(
                icon: tokens.icons.refresh,
                semanticLabel: context.t.hotspot.newPassword,
                onPressed: _newPassword,
              ),
              GlitchButton.icon(
                icon: tokens.icons.copy,
                semanticLabel: context.t.accessibility.copy,
                confirmsCopy: true,
                onPressed:
                    () =>
                        Clipboard.setData(ClipboardData(text: _password.text)),
              ),
            ],
            control: true,
            child: GlitchField(
              key: const Key('proxy-password-field'),
              type: GlitchFieldType.config,
              controller: _password,
              focusNode: _passwordFocus,
              minLines: 1,
              singleValue: true,
              messageLine: false,
              onChanged: (value) => _keepCredential(_password, value),
            ),
          ),
      ],
    );
  }

  /// A stored value the user is not editing replaces what the field shows, so
  /// a new password appears, and a refused write does not stay on screen.
  void _showStored(ProxySettings proxy) {
    if (!_portFocus.hasFocus &&
        !_portOutOfRange &&
        _port.text != '${proxy.port}') {
      _port.text = '${proxy.port}';
    }
    if (!_loginFocus.hasFocus &&
        isValidProxyCredential(_login.text) &&
        _login.text != (proxy.login ?? '')) {
      _login.text = proxy.login ?? '';
    }
    if (!_passwordFocus.hasFocus &&
        isValidProxyCredential(_password.text) &&
        _password.text != (proxy.password ?? '')) {
      _password.text = proxy.password ?? '';
    }
  }
}
