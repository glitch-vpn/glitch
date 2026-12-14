// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/net/device_link/link_envelope.dart';
import '../../data/net/device_link/link_listener.dart';
import '../../data/vpn/received_document.dart' show clippedToDocumentLimits;
import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import '../utils/isolated_name.dart';
import '../utils/off_ui_thread.dart';
import 'glitch_button.dart';
import 'glitch_toggle.dart';
import 'sending_listener_opener.dart';
import 'tv_link_screen.dart';
import 'tv_remote_controls.dart';
import 'tv_screen.dart';
import 'tv_settings_rows.dart';

export 'tv_link_screen.dart' show OutgoingItem;

const _remote = TvRemoteControls();

/// What a sending screen hands over: the body, the bytes the phone's own Save or
/// Share of the same thing writes, for either position of «Hide app names»
/// (which a body with no names ignores).
typedef LinkBodyWriter =
    FutureOr<Uint8List> Function({required bool hideAppNames});

/// TV29, TV30 and TV33: the television sends [item] to a phone or computer that
/// proves the code. [backLabel] names the screen it returns to.
///
/// Nothing is written before a proven peer asks: [write] runs once per proven
/// peer, at that moment, with «Hide app names» as the person has it then, and
/// its body goes out in the envelope of [kind]. A control for it is shown only
/// when [offersHideAppNames] is true, off each time the screen opens.
/// [onDelivered] runs when a peer has taken it.
Future<void> pushTvLinkSend(
  BuildContext context, {
  required LinkDocumentKind kind,
  required String backLabel,
  required OutgoingItem item,
  required LinkBodyWriter write,
  bool offersHideAppNames = false,
  VoidCallback? onDelivered,
}) => pushTvScreen<void>(
  context,
  (_) => _TvLinkSend(
    kind: kind,
    backLabel: backLabel,
    item: item,
    write: write,
    offersHideAppNames: offersHideAppNames,
    onDelivered: onDelivered,
  ),
);

/// [pushTvLinkSend] for a screen that shares text as the phone's Share does:
/// [textFor] is the same writer, called when a proven peer asks, over what was
/// on screen when Send was pressed. The text is clipped to what the receiver
/// accepts ([clippedToDocumentLimits]): the oldest lines go first.
Future<void> pushTvTextSend(
  BuildContext context, {
  required LinkDocumentKind kind,
  required String backLabel,
  required OutgoingItem item,
  required FutureOr<String> Function({required bool hideAppNames}) textFor,
}) {
  final offUiThread = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(offUiThreadProvider);
  return pushTvLinkSend(
    context,
    kind: kind,
    backLabel: backLabel,
    item: item,
    offersHideAppNames: true,
    write: ({required hideAppNames}) async {
      final text = await textFor(hideAppNames: hideAppNames);
      return offUiThread(() => _encodeDocumentText(text));
    },
  );
}

Uint8List _encodeDocumentText(String text) =>
    Uint8List.fromList(utf8.encode(clippedToDocumentLimits(text)));

/// Send, the band's action on a screen that opens [pushTvLinkSend]: the
/// primary one holds the D-pad where the screen opens on it, the secondary
/// waits at the band's end (TV28, TV32, TV36). A null [onSelect] is Send with
/// nothing to send: off, and the D-pad passes it. A screen that sends the
/// D-pad here from its content keeps [focusNode].
Widget tvSendAction(
  BuildContext context, {
  required VoidCallback? onSelect,
  bool primary = false,
  FocusNode? focusNode,
}) {
  final tokens = context.tokens;
  final label = context.t.deviceLink.send;
  return _remote.stop(
    label: label,
    radius: tokens.metrics.roundControl,
    autofocus: primary,
    focusNode: focusNode,
    onSelect: onSelect,
    builder:
        (focused) =>
            primary
                ? GlitchButton.primary(
                  label: label,
                  icon: tokens.icons.sendToDevice,
                  onPressed: onSelect,
                )
                : GlitchButton.secondary(
                  label: label,
                  icon: tokens.icons.sendToDevice,
                  onPressed: onSelect,
                ),
  );
}

class _TvLinkSend extends ConsumerStatefulWidget {
  const _TvLinkSend({
    required this.kind,
    required this.backLabel,
    required this.item,
    required this.write,
    required this.offersHideAppNames,
    required this.onDelivered,
  });

  final LinkDocumentKind kind;
  final String backLabel;
  final OutgoingItem item;
  final LinkBodyWriter write;
  final bool offersHideAppNames;
  final VoidCallback? onDelivered;

  @override
  ConsumerState<_TvLinkSend> createState() => _TvLinkSendState();
}

class _TvLinkSendState extends ConsumerState<_TvLinkSend> {
  final _hideAppNames = ValueNotifier(false);

  @override
  void dispose() {
    _hideAppNames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final opener = ref.read(sendingListenerOpenerProvider);

    return TvLinkScreen<LinkSent>.sending(
      backLabel: widget.backLabel,
      title: t.deviceLink.sendToAnotherDevice,
      lines: [t.deviceLink.chooseReceiveFromTv, t.deviceLink.sameNetwork],
      qrCaption: t.deviceLink.scanWithCamera,
      servingLine:
          (name) =>
              name == null
                  ? t.deviceLink.sendingToAnotherDevice
                  : t.deviceLink.sendingTo(name: name),
      item: widget.item,
      extra:
          widget.offersHideAppNames
              ? _HideAppNamesRow(hidden: _hideAppNames)
              : null,
      open:
          () => opener(
            () async => writeLinkEnvelope(
              widget.kind,
              await widget.write(hideAppNames: _hideAppNames.value),
            ),
          ),
      onOutcome: (sent) async {
        widget.onDelivered?.call();
        return Delivered(
          headline: t.deviceLink.sentTo(name: isolatedName(sent.peerName)),
        );
      },
    );
  }
}

/// TV33's «Hide app names»: OK toggles it, and the code does not change.
class _HideAppNamesRow extends StatelessWidget {
  const _HideAppNamesRow({required this.hidden});

  final ValueNotifier<bool> hidden;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ValueListenableBuilder<bool>(
      valueListenable: hidden,
      builder:
          (context, value, _) => TvSettingsRow(
            icon: tokens.icons.hideAppNames,
            label: context.t.shareSheet.hideAppNames,
            autofocus: true,
            control: GlitchRowToggle(value: value),
            onSelect: () => hidden.value = !value,
          ),
    );
  }
}
