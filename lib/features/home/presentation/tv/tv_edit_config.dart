// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/shell_mode.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_container_route.dart';
import '../../../../core/ui/glitch_toast.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_link_screen.dart';
import '../../../../core/ui/tv_remote_controls.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/utils/untrusted_input.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/live_session.dart';
import '../../../../data/net/device_link/link_listener.dart';
import '../../../../data/repositories/config_repository.dart';
import '../../../../data/server_display_name.dart';
import '../../../../data/sources/incoming_link.dart';
import '../../../../data/sources/link_syntax.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/config_receiver.dart';
import '../../application/home_notifier.dart';
import '../permission_flow.dart';
import '../edit_config_panel.dart';
import '../link_confirm.dart';
import 'tv_add_config.dart';

const _remote = TvRemoteControls();

/// Edit config on the television (TV162–TV164). The screen waits for a config
/// from another device, names the server it replaces, and confirms what
/// arrived without its text: a room can see the screen, and a remote does not
/// type a config. Save writes through the same replace the editor uses. Back
/// from the code returns; Back from the confirmation asks first.
Future<void> pushTvEditConfig(BuildContext context, SavedServer server) =>
    pushTvScreen<void>(context, (_) => TvEditConfig(server: server));

class TvEditConfig extends ConsumerStatefulWidget {
  const TvEditConfig({required this.server, super.key});

  final SavedServer server;

  @override
  ConsumerState<TvEditConfig> createState() => _TvEditConfigState();
}

class _TvEditConfigState extends ConsumerState<TvEditConfig> {
  IncomingServer? _arrived;
  LinkReason? _refusal;
  var _listenRound = 0;
  var _saving = false;

  LinkReason _refusalLine(ReplaceServerConfigResult result) =>
      (translations) => switch (result) {
        ServerConfigUnreadable() ||
        ServerConfigSeveral() ||
        ServerConfigDuplicate() => editConfigRefusalText(translations, result)!,
        ServerConfigReplaced() =>
          throw StateError('A replaced server has no refusal line'),
      };

  Future<LinkHandOff> _received(LinkReceived received) async {
    final String text;
    try {
      text = utf8.decode(received.payload);
    } on FormatException {
      return KeepListening(_refusalLine(const ServerConfigUnreadable([])));
    }
    final incoming = await ref.read(receivedConfigReaderProvider)(text);
    return switch (incoming) {
      IncomingServer() => GoOn(
        go: () {
          if (!mounted) return;
          setState(() {
            _arrived = incoming;
            _refusal = null;
          });
        },
        discard: () {},
      ),
      IncomingConfigs(:final servers) => KeepListening(
        _refusalLine(ServerConfigSeveral(servers.length)),
      ),
      IncomingSubscription() ||
      IncomingRoutingProfile() ||
      IncomingDeviceLink() ||
      IncomingRefused() => KeepListening(
        _refusalLine(const ServerConfigUnreadable([])),
      ),
    };
  }

  Future<void> _onPop(bool didPop) async {
    if (didPop || _saving || _arrived == null) return;
    final translations = context.t;
    final discard = await showGlitchDialog(
      context,
      title: translations.editConfig.discard.title,
      body: translations.editConfig.discard.body,
      cancel: translations.common.cancel,
      verb: translations.editConfig.discard.verb,
      icon: context.tokens.icons.editConfig,
      mode: context.shellMode,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  Future<void> _save(IncomingServer arrived) async {
    if (_saving) return;
    final report = repositoryFailureReporter(context);
    final connectReport = connectFailureReporter(context);
    final messenger = GlitchToastMessenger.maybeOf(context);
    final translations = context.t;
    final home = ref.read(homeControllerProvider.notifier);
    final live = ref.read(liveConnectionProvider);
    final connectedHere = tunnelCarriesServer(live, widget.server.id);
    final repository = ref.read(configRepositoryProvider);

    setState(() => _saving = true);
    final result = await repository.replaceServerConfig(
      widget.server.id,
      arrived.blob,
      wireguardConfigName: arrived.wireguardConfigName,
    );
    if (!mounted) return;

    switch (result) {
      case Err():
        setState(() => _saving = false);
        report(result);
      case Ok(value: ServerConfigReplaced(:final server)):
        Navigator.of(context).pop();
        home.measureServerWhenAddressMoved(widget.server, server);
        if (!connectedHere) return;
        messenger?.show(
          type: GlitchToastType.warning,
          message: translations.settings.routing.appliesOnNextConnection,
          actionLabel: translations.settings.routing.reconnect,
          onAction: () async {
            final result = await connectThroughDisclosure(
              context,
              ref,
              replace: true,
            );
            if (result != null && context.mounted) connectReport(result);
          },
        );
      case Ok(:final value):
        setState(() {
          _saving = false;
          _arrived = null;
          _refusal = _refusalLine(value);
          _listenRound++;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final arrived = _arrived;
    return PopScope<Object?>(
      canPop: arrived == null && !_saving,
      onPopInvokedWithResult: (didPop, _) => unawaited(_onPop(didPop)),
      child:
          arrived == null ? _waiting(context) : _confirmation(context, arrived),
    );
  }

  Widget _waiting(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final server = widget.server;
    return TvLinkScreen<LinkReceived>(
      key: ValueKey(_listenRound),
      backLabel: translations.navigation.home,
      title: translations.editConfig.title,
      lines: [
        translations.deviceLink.chooseSendToTv,
        translations.deviceLink.sameNetwork,
      ],
      qrCaption: translations.deviceLink.scanWithCamera,
      servingLine:
          (name) =>
              name == null
                  ? translations.deviceLink.receivingFromAnotherDevice
                  : translations.deviceLink.receivingFrom(name: name),
      item: OutgoingItem(
        icon: tokens.icons.dns,
        name: serverDisplayName(server),
        facts: displayedText(hostAndPort(server.host, server.port)),
      ),
      refusal: _refusal,
      open: ref.read(configReceiverOpenerProvider),
      onOutcome: _received,
    );
  }

  Widget _confirmation(BuildContext context, IncomingServer arrived) {
    final tokens = context.tokens;
    final translations = context.t;
    final reach = TvLayout.focusRoom * tokens.metrics.scale;
    return TvScreen(
      backLabel: translations.navigation.home,
      title: translations.editConfig.title,
      actions: [
        _remote.stop(
          label: translations.common.save,
          radius: tokens.metrics.roundControl,
          autofocus: true,
          onSelect: () => unawaited(_save(arrived)),
          builder:
              (focused) => GlitchButton.secondary(
                label: translations.common.save,
                icon: tokens.icons.check,
                loading: _saving,
                onPressed: () => unawaited(_save(arrived)),
              ),
        ),
      ],
      child: TvFocusRoom(
        child: Padding(
          padding: EdgeInsets.all(reach),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: TvServerReadingBlock(
                  title: translations.linkConfirm.section.server,
                  rows: serverConfirmRows(
                    context,
                    arrived,
                    name: serverDisplayName(widget.server),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
