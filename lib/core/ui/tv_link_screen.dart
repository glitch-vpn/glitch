// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/net/device_link/link_code.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/net/device_link/link_invitation.dart';
import '../../data/net/device_link/link_listener.dart';
import '../../i18n/translations.g.dart';
import '../layout/tv_layout.dart';
import '../result.dart';
import '../theme/glitch_tokens.dart';
import '../utils/isolated_name.dart';
import 'glitch_button.dart';
import 'glitch_qr_code.dart';
import 'glyph_slot.dart';
import 'tv_remote_controls.dart';
import 'tv_screen.dart';

const _remote = TvRemoteControls();

/// Why a code closed, as the line on TV22's card.
typedef LinkReason = String Function(Translations t);

/// What the caller made of what arrived, which the screen acts on only while it
/// is still shown: a person who left meanwhile gets nothing opened.
sealed class LinkHandOff {
  const LinkHandOff();
}

/// The arrival is good: [go] opens what comes next, and [discard] drops what
/// the arrival put in the caller's hands when the screen was left first.
final class GoOn extends LinkHandOff {
  const GoOn({required this.go, required this.discard});

  final VoidCallback go;
  final VoidCallback discard;
}

/// The arrival was taken elsewhere; the screen goes back to the page below.
final class LeaveScreen extends LinkHandOff {
  const LeaveScreen();
}

/// The arrival cannot be used; the closed code says [reason].
final class Refuse extends LinkHandOff {
  const Refuse(this.reason);

  final LinkReason reason;
}

/// A payload left the TV and [peerName] took it: the screen says so (TV30).
final class Delivered extends LinkHandOff {
  const Delivered(this.peerName);

  final String peerName;
}

/// What a sending screen puts on the left: the thing that goes, as a card.
class LinkPayload {
  const LinkPayload({
    required this.icon,
    required this.name,
    required this.facts,
  });

  final IconData icon;
  final String name;
  final String facts;
}

/// Reads what arrived and answers; it opens nothing the person would see.
typedef LinkArrival<Outcome extends Object> =
    Future<LinkHandOff> Function(Outcome outcome);

/// The television's device-link screen, receiving (TV19, TV22) or sending
/// (TV29, TV30, TV33): a listener opens with the screen and closes with it, on
/// every way out and when the app goes to the background. While it waits it
/// shows its code as a QR and the address and the six symbols with the time it
/// stays open; once it has closed it shows why, and New code opens another.
///
/// What the link moves and where it goes on from arrival are the caller's:
/// [open] makes the listener, [onOutcome] takes its result. A sending screen
/// names what goes in [payload], may hold a control in [extra], and ends in
/// [deliveredLine] when [onOutcome] answers [Delivered].
class TvLinkScreen<Outcome extends Object> extends StatefulWidget {
  const TvLinkScreen({
    required this.backLabel,
    required this.title,
    required this.lines,
    required this.qrCaption,
    required this.peerLine,
    required this.open,
    required this.onOutcome,
    this.payload,
    this.extra,
    this.deliveredLine,
    super.key,
  });

  final String backLabel;
  final String title;

  /// What the person does on the other device: the headline, then the rest.
  final List<String> lines;

  /// What the code's QR is read with, under it.
  final String qrCaption;

  /// The line naming the proven peer, given its name already isolated.
  final String Function(String isolatedName) peerLine;

  final ListeningLinkOpener<Outcome> open;
  final LinkArrival<Outcome> onOutcome;

  final LinkPayload? payload;

  /// A control under the lines (TV33's «Hide app names»).
  final Widget? extra;

  /// TV30's headline, given the peer's name already isolated.
  final String Function(String isolatedName)? deliveredLine;

  @override
  State<TvLinkScreen<Outcome>> createState() => _TvLinkScreenState<Outcome>();
}

sealed class _Phase {
  const _Phase();
}

final class _Opening extends _Phase {
  const _Opening();
}

final class _Listening extends _Phase {
  const _Listening(this.link);

  final ListeningLink<Object> link;
}

/// A payload has arrived and is being read: the link is done, so no code is
/// shown.
final class _Reading extends _Phase {
  const _Reading();
}

/// The payload has been taken (TV30).
final class _Done extends _Phase {
  const _Done(this.peerName);

  final String peerName;
}

final class _Closed extends _Phase {
  const _Closed(this.reason);

  final LinkReason reason;
}

class _TvLinkScreenState<Outcome extends Object>
    extends State<TvLinkScreen<Outcome>>
    with WidgetsBindingObserver {
  _Phase _phase = const _Opening();
  ListeningLink<Outcome>? _link;
  StreamSubscription<String?>? _peerNamesSubscription;
  String? _peer;
  int _generation = 0;
  final _back = FocusNode(debugLabel: 'tv screen back');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    _back.dispose();
    super.dispose();
  }

  /// Nothing listens in the background: the code closes, and TV22 is what the
  /// person finds on return. An arrival still being read is dropped with it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    switch (_phase) {
      case _Closed() || _Done():
        break;
      case _Opening() || _Listening() || _Reading():
        _closeWith((t) => t.deviceLink.closed);
    }
  }

  /// Closes the listener and makes every answer still on its way stale.
  void _release() {
    _generation++;
    unawaited(_peerNamesSubscription?.cancel());
    _peerNamesSubscription = null;
    final link = _link;
    _link = null;
    if (link != null) unawaited(link.close());
  }

  Future<void> _open() async {
    final generation = ++_generation;
    final opened = await widget.open();
    if (!mounted || generation != _generation) {
      if (opened case Ok(:final value)) unawaited(value.close());
      return;
    }
    switch (opened) {
      case Err(:final failure):
        setState(() => _phase = _Closed(_reasonOf(failure)));
      case Ok(:final value):
        _link = value;
        _peer = null;
        _peerNamesSubscription = value.peerNames.listen((name) {
          if (mounted) setState(() => _peer = name);
        });
        setState(() => _phase = _Listening(value));
        unawaited(_awaitOutcome(value, generation));
    }
  }

  Future<void> _awaitOutcome(
    ListeningLink<Outcome> link,
    int generation,
  ) async {
    final result = await link.outcome;
    if (!mounted || generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        _release();
        final reading = _generation;
        setState(() {
          _phase = const _Reading();
          _peer = null;
        });
        final handOff = await widget.onOutcome(value);
        if (!mounted || reading != _generation) {
          if (handOff case GoOn(:final discard)) discard();
          return;
        }
        switch (handOff) {
          case GoOn(:final go):
            go();
          case LeaveScreen():
            unawaited(Navigator.of(context).maybePop());
          case Refuse(:final reason):
            _closeWith(reason);
          case Delivered(:final peerName):
            setState(() => _phase = _Done(peerName));
            // The control that held the ring is gone; the way back takes it.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _back.requestFocus();
            });
        }
      case Err(:final failure):
        _closeWith(_reasonOf(failure));
    }
  }

  void _closeWith(LinkReason reason) {
    _release();
    setState(() {
      _phase = _Closed(reason);
      _peer = null;
    });
  }

  LinkReason _reasonOf(LinkFailure failure) => switch (failure) {
    LinkCodeExpired() ||
    LinkAttemptsExhausted() => (t) => t.deviceLink.codeExpired,
    LinkPayloadTooLarge() => (t) => t.deviceLink.tooLarge,
    LinkCannotListen() ||
    LinkClosed() ||
    LinkWrongCode() ||
    LinkPeerNotReached() => (t) => t.deviceLink.closed,
  };

  void _newCode() {
    _release();
    setState(() => _phase = const _Opening());
    unawaited(_open());
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.tokens.metrics.scale;
    final translations = context.t;
    final peer = _peer;
    final phase = _phase;

    return TvScreen(
      backLabel: widget.backLabel,
      title: widget.title,
      main: false,
      backFocusNode: _back,
      child: switch (phase) {
        _Done(:final peerName) => _DeliveredCard(
          headline: widget.deliveredLine!(isolatedName(peerName)),
          payloadName: widget.payload?.name,
        ),
        _Opening() || _Listening() || _Reading() || _Closed() => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TvLayout.gutter * scale,
          children: [
            Expanded(
              child: _LinkLines(
                payload: widget.payload,
                extra: widget.extra,
                lines: widget.lines,
                peerLine:
                    peer == null || peer.isEmpty
                        ? null
                        : widget.peerLine(isolatedName(peer)),
              ),
            ),
            SizedBox(
              width: _codeColumnWidth * scale,
              child: switch (_phase) {
                _Opening() || _Reading() || _Done() => null,
                _Listening(:final link) => _Code(
                  link: link,
                  caption: widget.qrCaption,
                ),
                _Closed(:final reason) => _ClosedCode(
                  reason: reason(translations),
                  onNewCode: _newCode,
                ),
              },
            ),
          ],
        ),
      },
    );
  }
}

/// The width of the code's column (K38).
const _codeColumnWidth = 232.0;

/// The left of a link screen: the headline and the lines under it, then the
/// proven peer's line, on one clipped line.
class _LinkLines extends StatelessWidget {
  const _LinkLines({
    required this.payload,
    required this.extra,
    required this.lines,
    required this.peerLine,
  });

  final LinkPayload? payload;
  final Widget? extra;
  final List<String> lines;
  final String? peerLine;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final peer = peerLine;
    final payload = this.payload;
    final extra = this.extra;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingMd,
      children: [
        if (payload != null) _PayloadCard(payload: payload),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.spacingXs,
          children: [
            for (final (index, line) in lines.indexed)
              Text(
                line,
                style:
                    index == 0
                        ? tokens.typography.title.copyWith(color: colors.fg)
                        : tokens.typography.body.copyWith(
                          color: colors.mutedFg,
                        ),
              ),
          ],
        ),
        if (extra != null) extra,
        if (peer != null)
          Text(
            peer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.body.copyWith(color: colors.mutedFg),
          ),
      ],
    );
  }
}

/// What leaves the TV, as a card (kit-tv.jsx `TvPayload`): its glyph on
/// `surface2`, the name in label and the facts in body-s muted.
class _PayloadCard extends StatelessWidget {
  const _PayloadCard({required this.payload});

  static const _tile = 40.0;
  static const _glyph = 24.0;

  final LinkPayload payload;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return Container(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(TvLayout.rowRadius * scale),
      ),
      child: Row(
        spacing: tokens.metrics.spacingSm,
        children: [
          Container(
            width: _tile * scale,
            height: _tile * scale,
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
            ),
            child: GlyphSlot(
              icon: payload.icon,
              size: _glyph,
              color: colors.fg,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.metrics.spacing2xs,
              children: [
                Text(
                  payload.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.label.copyWith(color: colors.fg),
                ),
                Text(
                  payload.facts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.bodyS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// TV30: the glyph, who took it and what went, centred above the band's height.
class _DeliveredCard extends StatelessWidget {
  const _DeliveredCard({required this.headline, required this.payloadName});

  static const _glyphSize = 32.0;

  final String headline;
  final String? payloadName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final payloadName = this.payloadName;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.metrics.spacingSm,
        children: [
          GlyphSlot(
            icon: tokens.icons.sent,
            size: _glyphSize,
            color: colors.accentGreenFg,
          ),
          Text(
            headline,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.headline.copyWith(color: colors.fg),
          ),
          if (payloadName != null)
            Text(
              payloadName,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(color: colors.mutedFg),
            ),
        ],
      ),
    );
  }
}

/// K38's code: the QR, and the address and the code, then the time the
/// listener stays open.
class _Code extends StatelessWidget {
  const _Code({required this.link, required this.caption});

  /// The QR's side in design pixels.
  static const _qrSide = 200.0;

  final ListeningLink<Object> link;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final invitation = writeLinkInvitation((
      address: link.address,
      port: link.port,
      code: link.code,
      direction: link.direction,
    ));
    final facts = [
      (
        translations.deviceLink.address,
        writeLinkEndpoint((address: link.address, port: link.port)),
      ),
      (translations.deviceLink.code, displayLinkCode(link.code)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchQrCode(data: invitation, side: _qrSide),
        Text(
          caption,
          textAlign: TextAlign.center,
          style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
        ),
        Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
          defaultColumnWidth: const IntrinsicColumnWidth(),
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (final (label, value) in facts)
              TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      right: tokens.metrics.spacingSm,
                      bottom: tokens.metrics.spacing2xs,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.right,
                      style: tokens.typography.labelS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    softWrap: false,
                    style: tokens.typography.code.copyWith(color: colors.fg),
                  ),
                ],
              ),
          ],
        ),
        _Countdown(link: link),
      ],
    );
  }
}

/// How long the code has left, redrawn each second on its own so the QR beside
/// it is not.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.link});

  /// The longest time the line shows, 99:59, in seconds.
  static const _longest = 5999;

  /// Its `closesAt` is read afresh each second: a proven peer moves it.
  final ListeningLink<Object> link;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final left = widget.link.closesAt.difference(DateTime.now());
    final seconds = (left.inMilliseconds / 1000).ceil().clamp(
      0,
      _Countdown._longest,
    );
    final time =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

    return Text(
      context.t.deviceLink.closesIn(time: time),
      style: tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg),
    );
  }
}

/// TV22's card: the glyph and the reason where the QR stood, and New code,
/// which holds the ring.
class _ClosedCode extends StatefulWidget {
  const _ClosedCode({required this.reason, required this.onNewCode});

  /// The card's height and its glyph's size (kit-tv.jsx `TvLinkClosed`).
  static const _height = 300.0;
  static const _glyphSize = 32.0;

  final String reason;
  final VoidCallback onNewCode;

  @override
  State<_ClosedCode> createState() => _ClosedCodeState();
}

class _ClosedCodeState extends State<_ClosedCode> {
  final _newCodeButton = FocusNode(debugLabel: 'tv link new code');

  @override
  void initState() {
    super.initState();
    // The card appears while the ring is on the way back: autofocus would not
    // move it, so the button asks once it is in the tree.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _newCodeButton.requestFocus();
    });
  }

  @override
  void dispose() {
    _newCodeButton.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final scale = tokens.metrics.scale;

    return Container(
      height: _ClosedCode._height * scale,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(TvLayout.rowRadius * scale),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: tokens.metrics.spacingSm,
        children: [
          GlyphSlot(
            icon: tokens.icons.linkClosed,
            size: _ClosedCode._glyphSize,
            color: colors.mutedFg,
          ),
          Text(
            widget.reason,
            textAlign: TextAlign.center,
            style: tokens.typography.body.copyWith(color: colors.strongMuted),
          ),
          SizedBox(height: tokens.metrics.spacingSm),
          _remote.stop(
            label: translations.deviceLink.newCode,
            radius: tokens.metrics.roundControl,
            focusNode: _newCodeButton,
            onSelect: widget.onNewCode,
            builder:
                (focused) => GlitchButton.secondary(
                  label: translations.deviceLink.newCode,
                  icon: tokens.icons.refresh,
                  onPressed: widget.onNewCode,
                ),
          ),
        ],
      ),
    );
  }
}
