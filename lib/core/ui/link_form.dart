// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/net/device_link/link_client.dart';
import '../../data/net/device_link/link_code.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/net/device_link/link_invitation.dart';
import '../../i18n/translations.g.dart';
import '../result.dart';
import '../theme/glitch_tokens.dart';
import '../utils/isolated_name.dart';
import 'glitch_button.dart';
import 'glitch_field.dart';

enum LinkFormField { address, code }

/// A failure of the form, on the field it concerns: a wrong code with the tries
/// the TV says are left, an expired code, a TV that did not answer.
sealed class LinkFormFailure {
  const LinkFormFailure();

  LinkFormField get field;
}

final class WrongCodeFailure extends LinkFormFailure {
  const WrongCodeFailure(this.triesLeft);

  final int triesLeft;

  @override
  LinkFormField get field => LinkFormField.code;
}

final class ExpiredCodeFailure extends LinkFormFailure {
  const ExpiredCodeFailure();

  @override
  LinkFormField get field => LinkFormField.code;
}

final class TvNotReachedFailure extends LinkFormFailure {
  const TvNotReachedFailure();

  @override
  LinkFormField get field => LinkFormField.address;
}

/// The payload is over what the link carries, which the TV or this device
/// refused.
final class PayloadTooLargeFailure extends LinkFormFailure {
  const PayloadTooLargeFailure();

  @override
  LinkFormField get field => LinkFormField.address;
}

/// What arrived is not what a TV sends. Its listener's code is spent with its
/// one transfer, so the next try needs a new one.
final class UnreadablePayloadFailure extends LinkFormFailure {
  const UnreadablePayloadFailure();

  @override
  LinkFormField get field => LinkFormField.code;
}

/// The link ended before the payload moved, with the code still good until the
/// TV says otherwise.
final class LinkCutFailure extends LinkFormFailure {
  const LinkCutFailure();

  @override
  LinkFormField get field => LinkFormField.code;
}

/// What a link's failure reads as on the form.
LinkFormFailure linkFormFailureOf(LinkFailure failure) => switch (failure) {
  // The third wrong code closes the TV's listener.
  LinkWrongCode(:final triesLeft) when triesLeft > 0 => WrongCodeFailure(
    triesLeft,
  ),
  LinkWrongCode() ||
  LinkCodeExpired() ||
  LinkAttemptsExhausted() => const ExpiredCodeFailure(),
  LinkClosed() => const LinkCutFailure(),
  LinkPayloadTooLarge() => const PayloadTooLargeFailure(),
  LinkPeerNotReached() || LinkCannotListen() => const TvNotReachedFailure(),
};

/// An open link and the TV it reaches: the name the TV gave itself, which is
/// empty when it gave none, and the host it was reached at.
typedef LinkedTv<Link extends ClosableLink> = ({Link link, LinkPeer peer});

/// The state of K38's address and code: the typed values, the link opened from
/// them and the failure sitting on a field. A failure goes with the edit of its
/// field, and the typed values stay.
class LinkFormController<Link extends ClosableLink> extends ChangeNotifier {
  LinkFormController({required LinkOpener<Link> open}) : _open = open {
    address.addListener(_onAddressEdited);
    code.addListener(_onCodeEdited);
  }

  final LinkOpener<Link> _open;

  final TextEditingController address = TextEditingController();
  final TextEditingController code = TextEditingController();

  LinkFormFailure? _failure;
  bool _connecting = false;
  bool _left = false;

  LinkFormFailure? get failure => _failure;
  bool get connecting => _connecting;

  /// Connect waits for an address and a code that both read, so a failure after
  /// it is a link that was tried.
  bool get canConnect =>
      !_connecting &&
      readLinkEndpoint(address.text) != null &&
      normalizeLinkCode(code.text) != null;

  bool get isUntouched =>
      !_connecting &&
      _failure == null &&
      address.text.isEmpty &&
      code.text.isEmpty;

  /// Writes where [invitation] points and its code into the fields, as typing
  /// them would. A scan and a link from outside both fill the form here.
  void fill(LinkInvitation invitation) {
    address.text = writeLinkEndpoint((
      address: invitation.address,
      port: invitation.port,
    ));
    code.text = displayLinkCode(invitation.code);
  }

  /// Opens the link from the typed address and code: null for a failure, which
  /// is [failure] on its field, and for a form left meanwhile, whose link is
  /// closed.
  Future<LinkedTv<Link>?> connect() async {
    if (!canConnect) return null;
    final endpoint = readLinkEndpoint(address.text)!;
    final symbols = normalizeLinkCode(code.text)!;
    _failure = null;
    _connecting = true;
    notifyListeners();

    final opened = await _open(
      address: endpoint.address,
      port: endpoint.port,
      code: symbols,
    );
    if (_left) {
      if (opened case Ok(:final value)) unawaited(value.close());
      return null;
    }
    _connecting = false;
    switch (opened) {
      case Ok(:final value):
        notifyListeners();
        return (
          link: value,
          peer: (name: value.peerName, host: endpoint.address.address),
        );
      case Err(:final failure):
        _failure = linkFormFailureOf(failure);
        notifyListeners();
        return null;
    }
  }

  /// Puts a failure of the link on its field, as an expired code after the TV
  /// ended the link.
  void fail(LinkFormFailure failure) {
    _failure = failure;
    notifyListeners();
  }

  /// Stops the form acting on an answer that is still on its way. The
  /// controllers stay until [dispose]: the body that holds them is still on
  /// screen while it leaves.
  void leave() => _left = true;

  void _onAddressEdited() => _clearFailure(LinkFormField.address);

  void _onCodeEdited() => _clearFailure(LinkFormField.code);

  void _clearFailure(LinkFormField field) {
    if (_failure?.field == field) _failure = null;
    notifyListeners();
  }

  @override
  void dispose() {
    leave();
    address
      ..removeListener(_onAddressEdited)
      ..dispose();
    code
      ..removeListener(_onCodeEdited)
      ..dispose();
    super.dispose();
  }
}

/// K38's Connect: off until [form] has an address and a code that read, a
/// loader while it opens the link.
class LinkConnectButton extends StatelessWidget {
  const LinkConnectButton({
    required this.form,
    required this.onConnect,
    super.key,
  });

  final LinkFormController<ClosableLink> form;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) => GlitchButton.secondary(
    label: context.t.deviceLink.connect,
    block: true,
    loading: form.connecting,
    onPressed: form.canConnect ? onConnect : null,
  );
}

/// K38's Address and Code fields, each with the message of a failure on it, and
/// the note under them for a TV that was not reached. With [onScan], the phone's
/// «Scan QR code» link stands at the right end of the line saying where the
/// fields' values are shown (AM24, DM6); where both do not fit whole, the link
/// drops under the line, at the left.
class LinkForm extends StatefulWidget {
  const LinkForm({
    required this.controller,
    required this.onConnect,
    this.onScan,
    super.key,
  });

  final LinkFormController<ClosableLink> controller;

  /// Runs when the code field is submitted, as Connect does: the owner of the
  /// link takes what the controller opens.
  final VoidCallback onConnect;

  /// Opens the scanner a step deeper; null where there is no camera.
  final VoidCallback? onScan;

  @override
  State<LinkForm> createState() => _LinkFormState();
}

class _LinkFormState extends State<LinkForm> {
  final _addressFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // The form opens with the focus in Address, also when it replaces a body
    // that held the focus until its fade ended.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _addressFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _addressFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final onScan = widget.onScan;
    final tokens = context.tokens;
    final labels = context.t.deviceLink;
    final failure = controller.failure;

    String? messageOn(LinkFormField field) =>
        failure == null || failure.field != field
            ? null
            : switch (failure) {
              WrongCodeFailure(:final triesLeft) => labels.wrongCode(
                n: triesLeft,
              ),
              ExpiredCodeFailure() => labels.codeExpiredHint,
              TvNotReachedFailure() => labels.tvNotReached,
              PayloadTooLargeFailure() => labels.tooLarge,
              UnreadablePayloadFailure() => labels.unreadableData,
              LinkCutFailure() => labels.connectionLost,
            };
    final secondLine = switch (failure) {
      TvNotReachedFailure() => labels.sameNetwork,
      UnreadablePayloadFailure() => labels.pressNewCode,
      WrongCodeFailure() ||
      ExpiredCodeFailure() ||
      PayloadTooLargeFailure() ||
      LinkCutFailure() ||
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingMd,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.metrics.spacingSm,
          runSpacing: tokens.metrics.spacing2xs,
          children: [
            Text(
              labels.codeSource,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
            if (onScan != null)
              GlitchButton.link(
                label: context.t.scanner.title,
                icon: tokens.icons.scanQr,
                onPressed: onScan,
              ),
          ],
        ),
        _LabelledField(
          label: labels.address,
          controller: controller.address,
          message: messageOn(LinkFormField.address),
          enabled: !controller.connecting,
          focusNode: _addressFocus,
          // Android's date-time class is the number pad that also has the dot
          // and the colon; `url` is the letter layout, and a decimal pad has
          // no colon.
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.next,
        ),
        _LabelledField(
          label: labels.code,
          controller: controller.code,
          message: messageOn(LinkFormField.code),
          enabled: !controller.connecting,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => widget.onConnect(),
        ),
        if (secondLine != null)
          Text(
            secondLine,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
      ],
    );
  }
}

class _LabelledField extends StatelessWidget {
  const _LabelledField({
    required this.label,
    required this.controller,
    required this.message,
    required this.enabled,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? message;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          label,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        GlitchField(
          type: GlitchFieldType.config,
          singleValue: true,
          minLines: 1,
          controller: controller,
          tone: message == null ? GlitchFieldTone.none : GlitchFieldTone.error,
          message: message,
          enabled: enabled,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}

/// A TV as the person is shown it: the name it gives itself and the host it was
/// reached at.
typedef LinkPeer = ({String name, String host});

/// The name that stands for [peer] wherever it is named, isolated for the line
/// it stands in. A TV that sent none reads «TV»: the host under it says which.
String linkPeerName(Translations t, LinkPeer peer) =>
    isolatedName(peer.name.isEmpty ? t.deviceLink.tvName : peer.name);

/// The TV at the other end, at the top of what follows the form: «To TV name»
/// over the configs that may go, «From TV name» over what came, and under the
/// name the host it was reached at. The name came from a device, so it stands
/// in its own isolate on one line, ellipsised; the host is the value the person
/// checks by eye and wraps rather than being cut.
class LinkPeerLine extends StatelessWidget {
  const LinkPeerLine.to(this.peer, {super.key}) : _from = false;

  const LinkPeerLine.from(this.peer, {super.key}) : _from = true;

  final LinkPeer peer;
  final bool _from;

  /// The height of the name's line and the host's one line under it, for a
  /// layout that reserves room for them.
  static double height(GlitchTokens tokens) {
    final body = tokens.typography.body;
    return body.fontSize! * body.height! +
        tokens.metrics.spacing2xs +
        LinkPeerHost.height(tokens);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.deviceLink;
    final name = linkPeerName(context.t, peer);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Text(
          _from ? labels.from(name: name) : labels.to(name: name),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
        ),
        LinkPeerHost(peer.host),
      ],
    );
  }
}

/// The host a TV was reached at, under its name: [LinkPeerLine]'s second line,
/// and the one under «Receiving from».
class LinkPeerHost extends StatelessWidget {
  const LinkPeerHost(this.host, {this.textAlign, super.key});

  final String host;
  final TextAlign? textAlign;

  static double height(GlitchTokens tokens) {
    final style = tokens.typography.codeS;
    return style.fontSize! * style.height!;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      host,
      textAlign: textAlign,
      style: tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg),
    );
  }
}
