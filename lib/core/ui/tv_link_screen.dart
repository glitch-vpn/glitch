// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/net/device_link/link_code.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/net/device_link/link_invitation.dart';
import '../../data/net/device_link/link_listener.dart';
import '../../i18n/translations.g.dart';
import '../layout/tv_layout.dart';
import '../result.dart';
import '../theme/glitch_tokens.dart';
import '../time/clock.dart';
import '../utils/isolated_name.dart';
import '../utils/timestamp_format.dart';
import 'app_icons.dart';
import 'glitch_button.dart';
import 'glitch_button_loader.dart';
import 'glitch_qr_code.dart';
import 'glyph_slot.dart';
import 'own_route.dart';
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

/// The arrival cannot be used, and the screen keeps listening: [reason] stands
/// under the steps, and another arrival replaces it.
final class KeepListening extends LinkHandOff {
  const KeepListening(this.reason);

  final LinkReason reason;
}

/// What the TV sent was taken: TV30 says [headline], who took it already named
/// in it.
final class Delivered extends LinkHandOff {
  const Delivered({required this.headline});

  final String headline;
}

/// What a sending screen puts on the left: the thing that goes, as a card.
class OutgoingItem {
  const OutgoingItem({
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
/// names what goes in [item] and may hold a control in [extra]; [head] stands
/// over the lines where there is no [item]; [onOutcome]
/// answers [Delivered] once it was taken. A receiving screen names nothing
/// unless [item] is the server a replacement is for, and [refusal] is a line
/// already standing under the steps while it listens.
class TvLinkScreen<Outcome extends Object> extends StatefulWidget {
  const TvLinkScreen({
    required this.backLabel,
    required this.title,
    required this.lines,
    required this.qrCaption,
    required this.servingLine,
    required this.open,
    required this.onOutcome,
    this.item,
    this.head,
    this.refusal,
    this.extra,
    this.lead,
    this.actions = const [],
    super.key,
  });

  const TvLinkScreen.sending({
    required this.backLabel,
    required this.title,
    required this.lines,
    required this.qrCaption,
    required this.servingLine,
    required this.open,
    required this.onOutcome,
    required OutgoingItem this.item,
    this.head,
    this.extra,
    super.key,
  }) : lead = null,
       refusal = null,
       actions = const [];

  final String backLabel;
  final String title;

  /// What the person does on the other device: the headline, then the rest.
  final List<String> lines;

  /// What the code's QR is read with, under it.
  final String qrCaption;

  /// The line on the card that stands where the QR was while a proven peer is
  /// served, given the peer's name already isolated, or null when the peer
  /// sent none.
  final String Function(String? isolatedName) servingLine;

  final ListeningLinkOpener<Outcome> open;
  final LinkArrival<Outcome> onOutcome;

  final OutgoingItem? item;

  /// A block over the lines: the first run's subscriptions with no servers.
  final Widget? head;

  /// A line under the steps, in danger, while the code is still open.
  final LinkReason? refusal;

  /// A control under the lines (TV33's «Hide app names», the first run's
  /// «Other ways»).
  final Widget? extra;

  /// A first screen's own band (`TvScreen.lead`, `TvScreen.actions`): the
  /// receiving screen of the first run stands with no page below it.
  final Widget? lead;
  final List<Widget> actions;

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

/// A payload has arrived and is being read: the link is done, but the card of
/// the peer that sent it stays where it was until what comes next is known.
final class _Reading extends _Phase {
  const _Reading(this.link);

  final ListeningLink<Object> link;
}

/// What was sent has been taken (TV30).
final class _Delivered extends _Phase {
  const _Delivered(this.headline, this.itemName);

  final String headline;
  final String itemName;
}

final class _Closed extends _Phase {
  const _Closed(this.reason) : glyph = _expiredGlyph, hint = null;

  /// A TV with no address to listen on: its own glyph, and a hint under the
  /// reason (TV69, TV70).
  const _Closed.noNetwork()
    : reason = _noNetworkReason,
      glyph = _noNetworkGlyph,
      hint = _noNetworkHint;

  final LinkReason reason;
  final IconData Function(AppIcons icons) glyph;

  /// What to do about it, under the reason, when the reason alone does not say.
  final LinkReason? hint;
}

String _noNetworkReason(Translations t) => t.deviceLink.noNetwork;
String _noNetworkHint(Translations t) => t.deviceLink.noNetworkHint;
IconData _expiredGlyph(AppIcons icons) => icons.linkClosed;
IconData _noNetworkGlyph(AppIcons icons) => icons.tvNoNetwork;

class _TvLinkScreenState<Outcome extends Object>
    extends State<TvLinkScreen<Outcome>>
    with WidgetsBindingObserver {
  _Phase _phase = const _Opening();
  ListeningLink<Outcome>? _link;
  StreamSubscription<String?>? _peerNamesSubscription;
  String? _peer;
  int _generation = 0;
  FocusNode? _ringBeforeServing;
  final _back = FocusNode(debugLabel: 'tv screen back');
  final _firstAction = FocusNode(canRequestFocus: false, skipTraversal: true);
  LinkReason? _refusal;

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
    _firstAction.dispose();
    super.dispose();
  }

  /// Nothing listens in the background: the code closes, and TV22 is what the
  /// person finds on return. An arrival still being read is dropped with it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    switch (_phase) {
      case _Closed() || _Delivered():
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
        setState(() => _phase = _closedBy(failure));
      case Ok(:final value):
        _link = value;
        _peer = null;
        _peerNamesSubscription = value.peerNames.listen((name) {
          if (!mounted) return;
          if (name != null) {
            _holdRingOnTheBand();
          } else {
            _returnRing();
          }
          setState(() => _peer = name);
        });
        setState(() => _phase = _Listening(value));
        unawaited(_awaitOutcome(value, generation));
    }
  }

  /// The stop of the band a served peer leaves open: the way back, or on a
  /// screen with a [TvLinkScreen.lead] in its place, the first action.
  FocusNode? get _bandStop =>
      widget.lead == null
          ? _back
          : _firstAction.traversalDescendants.firstOrNull;

  /// What a peer being served locks may hold the ring: it goes to the band
  /// before the lock lands, and is remembered for when the code returns.
  void _holdRingOnTheBand() {
    final stop = _bandStop;
    final held = FocusManager.instance.primaryFocus;
    if (held != null && held != stop) _ringBeforeServing = held;
    stop?.requestFocus();
  }

  void _returnRing() {
    final held = _ringBeforeServing;
    _ringBeforeServing = null;
    if (held == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && held.context != null && (_bandStop?.hasFocus ?? false)) {
        held.requestFocus();
      }
    });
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
        setState(() => _phase = _Reading(link));
        final handOff = await widget.onOutcome(value);
        if (!mounted || reading != _generation) {
          if (handOff case GoOn(:final discard)) discard();
          return;
        }
        switch (handOff) {
          case GoOn(:final go):
            go();
          case LeaveScreen():
            unawaited(askOwnRouteToClose(context));
          case Refuse(:final reason):
            _closeWith(reason);
          case KeepListening(:final reason):
            setState(() {
              _refusal = reason;
              _phase = const _Opening();
              _peer = null;
            });
            unawaited(_open());
          case Delivered(:final headline):
            final item = widget.item;
            assert(item != null, 'only a sending screen answers Delivered');
            setState(() => _phase = _Delivered(headline, item!.name));
            // The control that held the ring is gone; the way back takes it.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _back.requestFocus();
            });
        }
      case Err(:final failure):
        _close(_closedBy(failure));
    }
  }

  void _closeWith(LinkReason reason) => _close(_Closed(reason));

  void _close(_Closed closed) {
    _release();
    setState(() {
      _phase = closed;
      _peer = null;
    });
  }

  _Closed _closedBy(LinkFailure failure) => switch (failure) {
    LinkCodeExpired() ||
    LinkAttemptsExhausted() => _Closed((t) => t.deviceLink.codeExpired),
    LinkPayloadTooLarge() => _Closed((t) => t.deviceLink.tooLarge),
    LinkCannotListen() => const _Closed.noNetwork(),
    LinkClosed() ||
    LinkWrongCode() ||
    LinkPeerNotReached() => _Closed((t) => t.deviceLink.closed),
  };

  void _newCode() {
    _release();
    setState(() => _phase = const _Opening());
    unawaited(_open());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final translations = context.t;
    final peer = _peer;
    final phase = _phase;
    final refusal = (_refusal ?? widget.refusal)?.call(translations);
    final serving =
        peer != null &&
        switch (phase) {
          _Listening() || _Reading() => true,
          _Opening() || _Delivered() || _Closed() => false,
        };

    return TvScreen(
      backLabel: widget.backLabel,
      title: widget.title,
      main: false,
      lead: widget.lead,
      actions: [
        if (widget.actions case [final first, ...final rest]) ...[
          Focus(
            focusNode: _firstAction,
            canRequestFocus: false,
            skipTraversal: true,
            child: first,
          ),
          ...rest,
        ],
      ],
      backFocusNode: _back,
      child: switch (phase) {
        _Delivered(:final headline, :final itemName) => _DeliveredCard(
          headline: headline,
          itemName: itemName,
        ),
        _Opening() || _Listening() || _Reading() || _Closed() => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TvLayout.gutter * scale,
          children: [
            Expanded(
              child: _LinkLines(
                item: widget.item,
                head: widget.head,
                extra: widget.extra,
                lines: widget.lines,
                refusal: refusal,
                locked: serving,
              ),
            ),
            SizedBox(
              width: _codeColumnWidth * scale,
              child: switch (_phase) {
                _Opening() || _Delivered() => null,
                _Reading() when peer == null => null,
                _Listening(:final link) || _Reading(:final link) => _Code(
                  link: link,
                  caption: widget.qrCaption,
                  serving:
                      peer == null
                          ? null
                          : _Serving(
                            line: widget.servingLine(
                              peer.isEmpty ? null : isolatedName(peer),
                            ),
                          ),
                ),
                _Closed(:final reason, :final glyph, :final hint) =>
                  _ClosedCode(
                    glyph: glyph(tokens.icons),
                    reason: reason(translations),
                    hint: hint?.call(translations),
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

/// How much of the code's words and facts show once the code is spent. The
/// serving tests state the same 0.4.
const _spentOpacity = 0.4;

/// The glyph of a state that replaces the code: TV30's sent and TV22's closed.
const _stateGlyphSize = 32.0;

/// The left of a link screen: what goes, when something does, then the
/// headline and the lines under it, and the control of a sending screen.
class _LinkLines extends StatelessWidget {
  const _LinkLines({
    required this.item,
    required this.head,
    required this.extra,
    required this.lines,
    required this.refusal,
    required this.locked,
  });

  final OutgoingItem? item;
  final Widget? head;
  final Widget? extra;
  final List<String> lines;
  final String? refusal;

  /// The code is spent on a peer being served: the control is shown as the
  /// code is, and cannot be reached or changed.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final item = this.item;
    final head = this.head;
    final extra = this.extra;
    final refusal = this.refusal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingMd,
      children: [
        if (item != null) _OutgoingItemCard(item: item),
        if (head != null)
          _Spent(
            spent: locked,
            child: ExcludeFocus(
              excluding: locked,
              child: IgnorePointer(ignoring: locked, child: head),
            ),
          ),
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
        if (refusal != null)
          Text(
            refusal,
            style: tokens.typography.body.copyWith(color: colors.dangerFg),
          ),
        if (extra != null)
          _Spent(
            spent: locked,
            child: ExcludeFocus(
              excluding: locked,
              child: IgnorePointer(ignoring: locked, child: extra),
            ),
          ),
      ],
    );
  }
}

/// What leaves the TV, as a card (`cards/K34-tv-link.jsx` `TvPayload`).
class _OutgoingItemCard extends StatelessWidget {
  const _OutgoingItemCard({required this.item});

  static const _tile = 40.0;
  static const _glyph = 24.0;

  final OutgoingItem item;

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
            child: GlyphSlot(icon: item.icon, size: _glyph, color: colors.fg),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.metrics.spacing2xs,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.label.copyWith(color: colors.fg),
                ),
                Text(
                  item.facts,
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

/// TV30: the glyph, who took it and what went, centred in what the band leaves.
class _DeliveredCard extends StatelessWidget {
  const _DeliveredCard({required this.headline, required this.itemName});

  final String headline;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: TvLayout.band * tokens.metrics.scale),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: tokens.metrics.spacingSm,
          children: [
            GlyphSlot(
              icon: tokens.icons.sent,
              size: _stateGlyphSize,
              color: colors.accentGreenFg,
            ),
            Text(
              headline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: tokens.typography.headline.copyWith(color: colors.fg),
            ),
            Text(
              itemName,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(color: colors.mutedFg),
            ),
          ],
        ),
      ),
    );
  }
}

/// A proven peer being served: the card that takes the QR's place says who.
class _Serving {
  const _Serving({required this.line});

  final String line;
}

/// K38's code: the QR, and the address and the code, then the time the
/// listener stays open. While a proven peer is served ([serving], TV71 and
/// TV72) a card stands in the QR's square, the rest stays where it is, dimmed,
/// and the time's line keeps its height with nothing in it.
class _Code extends StatelessWidget {
  const _Code({
    required this.link,
    required this.caption,
    required this.serving,
  });

  final ListeningLink<Object> link;
  final String caption;
  final _Serving? serving;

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

    final serving = this.serving;
    final spent = serving != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: tokens.metrics.spacingSm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: tokens.metrics.spacingXs,
          children: [
            if (serving != null)
              _ServingCard(
                line: serving.line,
                side: GlitchQrCode.televisionSide,
              )
            else
              GlitchQrCode(data: invitation, side: GlitchQrCode.televisionSide),
            _Spent(
              spent: spent,
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: tokens.typography.body.copyWith(
                  color: colors.strongMuted,
                ),
              ),
            ),
          ],
        ),
        _Spent(
          spent: spent,
          child: Table(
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
        ),
        Visibility(
          visible: !spent,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: _Countdown(link: link),
        ),
      ],
    );
  }
}

/// What of the code stays on screen once it is spent: dimmed, and said to no
/// screen reader, since nobody can use it any more.
class _Spent extends StatelessWidget {
  const _Spent({required this.spent, required this.child});

  final bool spent;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: spent,
    child: Opacity(opacity: spent ? _spentOpacity : 1, child: child),
  );
}

/// How long the code has left, redrawn each second on its own so the QR beside
/// it is not.
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown({required this.link});

  /// The longest time the line shows.
  static const _longest = Duration(minutes: 99, seconds: 59);

  /// Its `closesAt` is read afresh each second: a proven peer moves it.
  final ListeningLink<Object> link;

  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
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
    final left = widget.link.closesAt.difference(ref.read(clockProvider)());
    final time = formatTimeLeft(
      left > _Countdown._longest ? _Countdown._longest : left,
    );

    return Text(
      context.t.deviceLink.closesIn(time: time),
      style: tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg),
    );
  }
}

/// TV22's card: the glyph and the reason where the QR stood, and New code,
/// which holds the ring.
class _ClosedCode extends StatefulWidget {
  const _ClosedCode({
    required this.glyph,
    required this.reason,
    required this.hint,
    required this.onNewCode,
  });

  /// The card's height (`cards/K34-tv-link.jsx` `TvLinkClosed`).
  static const _height = 300.0;

  final IconData glyph;
  final String reason;

  /// What to do about it, under the reason, when the reason is not self-evident.
  final String? hint;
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
    final hint = widget.hint;

    return Container(
      height: _ClosedCode._height * scale,
      padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingMd),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(TvLayout.rowRadius * scale),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: tokens.metrics.spacingSm,
        children: [
          GlyphSlot(
            icon: widget.glyph,
            size: _stateGlyphSize,
            color: colors.mutedFg,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: tokens.metrics.spacing2xs,
            children: [
              Text(
                widget.reason,
                textAlign: TextAlign.center,
                style: tokens.typography.body.copyWith(
                  color: colors.strongMuted,
                ),
              ),
              if (hint != null)
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: tokens.typography.body.copyWith(color: colors.mutedFg),
                ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
            child: _remote.stop(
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
          ),
        ],
      ),
    );
  }
}

/// TV71 and TV72: the loader and who the TV is receiving from or sending to,
/// on a card the QR's size.
class _ServingCard extends StatelessWidget {
  const _ServingCard({required this.line, required this.side});

  static const _maxLines = 3;

  final String line;
  final double side;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Container(
      width: side * scale,
      height: side * scale,
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        borderRadius: BorderRadius.circular(TvLayout.rowRadius * scale),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: tokens.metrics.spacingSm,
        children: [
          const GlitchButtonLoader(),
          Text(
            line,
            maxLines: _maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
        ],
      ),
    );
  }
}
