// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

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
import '../../../core/utils/secret_clipboard.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/proxy_settings.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';

/// The check the panel uses for a port another program holds. Tests replace
/// it; the default asks the loopback address.
final proxyPortProbeProvider = Provider<Future<bool> Function(int port)>(
  (ref) => loopbackProxyPortIsTaken,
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

/// K15's Proxy panel: one body in the drawer and the phone's sheet.
/// Fields are stored when they lose focus, and at the close. A running session
/// then takes up what was stored, once. [atPort] opens it with the port ready
/// to be typed over.
Future<void> showProxyPanel(BuildContext context, {bool atPort = false}) {
  // The rail stays live beside the desktop's drawer, so the page that opened
  // the panel can be gone before the panel is.
  final container = ProviderScope.containerOf(context, listen: false);
  final report = connectFailureReporter(context);
  final opened = container.read(preferencesProvider).value?.proxy;
  final commit = _PanelCommit();

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    onClosed: () {
      unawaited(() async {
        await commit();
        if (opened == null) return;
        report(await container.read(proxyPanelReconnectProvider)(opened));
      }());
    },
    builder: (panel) {
      final labels = panel.t.proxy;
      return GlitchPanelContent(
        title: labels.mode.proxy,
        icon: panel.tokens.icons.device,
        focusesField: atPort,
        body: _ProxyPanel(commit: commit, atPort: atPort),
      );
    },
  );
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

/// Leaves in a field what [keep] allows. Text an input method is still composing
/// stays as it is until it is done with.
class _KeptText extends TextInputFormatter {
  _KeptText(this.keep, {this.onLeftOut});

  final String Function(String) keep;

  /// Told the whole text something was left out of.
  final ValueChanged<String>? onLeftOut;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    final typed = newValue.text;
    final kept = keep(typed);
    if (kept == typed) return newValue;
    onLeftOut?.call(typed);
    final caret = math.max(0, newValue.selection.end);
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(
        offset: keep(typed.substring(0, caret)).length,
      ),
    );
  }
}

/// Why a login or a password holds less than was entered.
enum _LeftOut { characters, length }

class _ProxyPanel extends ConsumerStatefulWidget {
  const _ProxyPanel({required this.commit, required this.atPort});

  final _PanelCommit commit;
  final bool atPort;

  static const portFieldWidth = 96.0;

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

  /// The fields that left something out since they were last entered.
  final _leftOut = <TextEditingController, _LeftOut>{};

  /// What each field last took from the store or wrote to it. A field that still
  /// holds it has nothing to write. [preferencesProvider] cannot say that: it
  /// brings a write after the next edit can be made.
  late final Map<TextEditingController, String> _saved;

  late final _portText = _KeptText(proxyPortFieldText);
  late final _loginText = _credentialText(_login);
  late final _passwordText = _credentialText(_password);

  @override
  void initState() {
    super.initState();
    final proxy =
        ref.read(preferencesProvider).value?.proxy ?? const ProxySettings();
    _port = TextEditingController(text: '${proxy.port}');
    _login = TextEditingController(text: proxy.login ?? '');
    _password = TextEditingController(text: proxy.password ?? '');
    _saved = {
      for (final field in [_port, _login, _password]) field: field.text,
    };
    _portFocus = FocusNode()..addListener(_portBlurred);
    _loginFocus =
        FocusNode()..addListener(
          () => _credentialFocusChanged(_login, focused: _loginFocus.hasFocus),
        );
    _passwordFocus =
        FocusNode()..addListener(
          () => _credentialFocusChanged(
            _password,
            focused: _passwordFocus.hasFocus,
          ),
        );
    widget.commit.run = _commitAll;
    unawaited(_probe(proxy.port));
    if (widget.atPort) {
      _port.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _port.text.length,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _portFocus.requestFocus();
      });
    }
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

  void _credentialFocusChanged(
    TextEditingController field, {
    required bool focused,
  }) {
    if (focused) {
      setState(() => _leftOut.remove(field));
    } else {
      unawaited(_commitCredential(field));
    }
  }

  Future<void> _commitAll() async {
    // Every write reads its field before the closing route can dispose it.
    await Future.wait([
      _commitPort(checkAvailability: false),
      _commitCredential(_login),
      _commitCredential(_password),
    ]);
  }

  _KeptText _credentialText(TextEditingController field) => _KeptText(
    proxyCredentialFieldText,
    onLeftOut: (typed) {
      if (!mounted) return;
      setState(
        () =>
            _leftOut[field] =
                typed.codeUnits.every(isProxyCredentialCharacter)
                    ? _LeftOut.length
                    : _LeftOut.characters,
      );
    },
  );

  /// Ends what an input method was still composing in [field]: leaving a field
  /// passes no formatter.
  void _endComposing(TextEditingController field, _KeptText kept) {
    field.value = kept.formatEditUpdate(
      field.value,
      field.value.copyWith(composing: TextRange.empty),
    );
  }

  Future<void> _commitPort({bool checkAvailability = true}) async {
    _endComposing(_port, _portText);
    final saved = _saved[_port]!;
    if (_port.text.isEmpty) {
      _port.text = saved;
      if (mounted) setState(() => _portOutOfRange = false);
      if (checkAvailability) await _probe(int.parse(saved));
      return;
    }
    final port = int.parse(_port.text);
    if (!isValidProxyPort(port)) {
      if (mounted) {
        setState(() {
          _portOutOfRange = true;
          _portTaken = false;
        });
      }
      return;
    }
    if (mounted) setState(() => _portOutOfRange = false);
    if ('$port' != saved) {
      final stored = await _save(
        _port,
        '$port',
        (settings) => settings.setProxyPort(port),
      );
      if (!mounted || !stored) return;
    }
    if (checkAvailability) await _probe(port);
  }

  /// Shows [value] in [field] and writes it. A refused write puts back what the
  /// field had saved before. Answers whether it was stored.
  Future<bool> _save(
    TextEditingController field,
    String value,
    Future<Result<void, RepositoryFailure>> Function(SettingsRepository) write,
  ) async {
    final before = _saved[field]!;
    final report = repositoryFailureReporter(context);
    _saved[field] = value;
    if (field.text != value) field.text = value;
    final result = await write(ref.read(settingsRepositoryProvider));
    report(result);
    if (result is Ok) return true;
    if (mounted && _saved[field] == value) {
      _saved[field] = before;
      if (field.text == value) field.text = before;
    }
    return false;
  }

  Future<void> _probe(int port) async {
    if (!isValidProxyPort(port)) return;
    final serial = ++_probeSerial;
    // The session's own listener may already hold the port while it is still
    // coming up, so the phase is not asked.
    if (ref.read(runningProxyProvider)?.port == port) {
      if (mounted && serial == _probeSerial) setState(() => _portTaken = false);
      return;
    }
    final taken = await ref.read(proxyPortProbeProvider)(port);
    if (!mounted || serial != _probeSerial) return;
    setState(() => _portTaken = taken);
  }

  Future<void> _commitCredential(TextEditingController field) async {
    _endComposing(field, field == _login ? _loginText : _passwordText);
    final saved = _saved[field]!;
    final draft = field.text;
    if (draft.isEmpty) field.text = saved;
    if (draft.isEmpty || draft == saved) return;
    await _saveCredential(field, draft);
  }

  Future<bool> _saveCredential(TextEditingController field, String value) =>
      _save(
        field,
        value,
        (settings) =>
            field == _login
                ? settings.setProxyCredentials(login: value)
                : settings.setProxyCredentials(password: value),
      );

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
    final report = repositoryFailureReporter(context);
    report(await ref.read(settingsRepositoryProvider).setProxyAuth(on));
  }

  Future<void> _newPassword() async {
    setState(() => _leftOut.remove(_password));
    await _saveCredential(_password, mintProxyPassword());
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
          excludeLabelSemantics: true,
          control: SizedBox(
            width: _ProxyPanel.portFieldWidth * tokens.metrics.scale,
            child: GlitchField(
              semanticLabel: context.t.record.port,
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
              inputFormatters: [_portText],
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
            excludeLabelSemantics: true,
            actions: [
              GlitchButton.icon(
                icon: tokens.icons.copy,
                semanticLabel: context.t.accessibility.copy,
                confirmsCopy: true,
                onPressed: () => copySecret(_login.text),
              ),
            ],
            control: true,
            child: GlitchField(
              key: const Key('proxy-login-field'),
              semanticLabel: labels.login,
              type: GlitchFieldType.config,
              controller: _login,
              focusNode: _loginFocus,
              minLines: 1,
              singleValue: true,
              tone: _credentialTone(_login),
              message: _leftOutMessage(context, _login),
              inputFormatters: [_loginText],
            ),
          ),
        if (login)
          GlitchSettingsValueRow(
            label: context.t.hotspot.password,
            excludeLabelSemantics: true,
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
                onPressed: () => copySecret(_password.text),
              ),
            ],
            control: true,
            child: GlitchField(
              key: const Key('proxy-password-field'),
              semanticLabel: context.t.hotspot.password,
              type: GlitchFieldType.config,
              controller: _password,
              focusNode: _passwordFocus,
              minLines: 1,
              singleValue: true,
              tone: _credentialTone(_password),
              message: _leftOutMessage(context, _password),
              inputFormatters: [_passwordText],
            ),
          ),
      ],
    );
  }

  /// The value a field holds is good and is saved, so what it left out is a
  /// warning.
  GlitchFieldTone _credentialTone(TextEditingController field) =>
      _leftOut.containsKey(field)
          ? GlitchFieldTone.warning
          : GlitchFieldTone.none;

  String? _leftOutMessage(BuildContext context, TextEditingController field) =>
      switch (_leftOut[field]) {
        _LeftOut.characters => context.t.proxy.characters,
        _LeftOut.length => context.t.hotspot.passwordLong(
          max: maximumProxyCredentialLength,
        ),
        null => null,
      };

  /// A stored value the user is not editing replaces what the field shows, so
  /// a new password appears, and a refused write does not stay on screen.
  void _showStored(ProxySettings proxy) {
    if (!_portFocus.hasFocus && !_portOutOfRange) _take(_port, '${proxy.port}');
    if (!_loginFocus.hasFocus) _take(_login, proxy.login ?? '');
    if (!_passwordFocus.hasFocus) _take(_password, proxy.password ?? '');
  }

  void _take(TextEditingController field, String stored) {
    _saved[field] = stored;
    if (field.text != stored) field.text = stored;
  }
}
