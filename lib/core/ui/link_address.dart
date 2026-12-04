// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glitch_tokens.dart';
import '../utils/untrusted_input.dart';
import 'badges/protocol_line.dart';
import 'config_editor/config_editor_body.dart';
import 'keyboard_focus.dart';

/// A link a provider's notice carries, split for showing it: the [host] on a
/// line of its own, so a long address cannot push the real domain out of sight,
/// and the whole [address] under it.
class LinkAddress {
  const LinkAddress({
    required this.address,
    required this.host,
    required this.insecure,
  });

  /// [address] must be one `isOpenableNoticeAddress` accepted.
  factory LinkAddress.of(String address) {
    final uri = Uri.parse(address);
    return LinkAddress(
      address: clampedForDisplay(address, maximum: maximumDocumentLine),
      host: displayedText(uri.host),
      insecure: uri.isScheme('http'),
    );
  }

  final String address;
  final String host;

  /// The address opens without encryption, which K8's mark says after the host.
  final bool insecure;
}

/// The host row of the bubble and the warning: the host in `row-title` `fg`,
/// then K8's unencrypted mark for an http address.
class _HostLine extends StatelessWidget {
  const _HostLine(this.link);

  final LinkAddress link;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: metrics.spacingXs,
      children: [
        Text(
          link.host,
          style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
        ),
        if (link.insecure) const UnencryptedMark(),
      ],
    );
  }
}

TextStyle _addressStyle(BuildContext context) {
  final tokens = context.tokens;
  return tokens.typography.codeS.copyWith(color: tokens.colors.strongMuted);
}

/// K48's box for an address: `bg`, a `border` ring, radius 12 and no shadow,
/// padding 8 12 with 4 between its lines.
class _AddressBox extends StatelessWidget {
  const _AddressBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.bg,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        border: Border.all(color: tokens.colors.border, width: metrics.scale),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingSm,
          vertical: metrics.spacingXs,
        ),
        child: child,
      ),
    );
  }
}

/// The bubble a long press, the pointer's rest or the D-pad's focus shows over a
/// link: its host, then the whole address, wrapped and never cut.
class LinkAddressBubble extends StatelessWidget {
  const LinkAddressBubble({required this.link, super.key});

  final LinkAddress link;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return _AddressBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.metrics.spacing2xs,
        children: [
          _HostLine(link),
          Text(link.address, style: _addressStyle(context)),
        ],
      ),
    );
  }
}

/// The warning's scope: the host, then the address, which wraps to one line, two,
/// or 2.5 lines with a scroll down and a thumb, so the half line says there is
/// more. The address scrolls, not the dialog.
///
/// With [remote] the box is a stop of the D-pad while the address overflows:
/// ↑ and ↓ scroll it a line, and ↓ from its end is left to the focus order.
class LinkAddressScope extends StatefulWidget {
  const LinkAddressScope({required this.link, this.remote = false, super.key});

  /// Address lines the box shows before it scrolls.
  static const visibleLines = 2.5;
  static const lineHeight = 16.0;

  final LinkAddress link;

  /// A remote's D-pad reaches the box.
  final bool remote;

  @override
  State<LinkAddressScope> createState() => _LinkAddressScopeState();
}

class _LinkAddressScopeState extends State<LinkAddressScope> {
  final _scroll = ScrollController();
  final _ownNode = FocusNode(debugLabel: 'link address');
  bool _scrolls = false;

  @override
  void dispose() {
    _scroll.dispose();
    _ownNode.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_scroll.hasClients) {
      return KeyEventResult.ignored;
    }
    final line = LinkAddressScope.lineHeight * context.tokens.metrics.scale;
    final position = _scroll.position;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (position.pixels >= position.maxScrollExtent) {
        return KeyEventResult.ignored;
      }
      _scroll.jumpTo(
        (position.pixels + line).clamp(0, position.maxScrollExtent),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (position.pixels <= 0) return KeyEventResult.ignored;
      _scroll.jumpTo(
        (position.pixels - line).clamp(0, position.maxScrollExtent),
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    final scrolls = notification.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _scrolls = scrolls);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final tv = widget.remote;

    final address = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            LinkAddressScope.visibleLines *
            LinkAddressScope.lineHeight *
            metrics.scale,
      ),
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: ConfigEditorBody.scrollbar(
          context,
          controller: _scroll,
          child: SingleChildScrollView(
            controller: _scroll,
            primary: false,
            child: Padding(
              padding: EdgeInsets.only(right: metrics.spacingSm),
              child: SizedBox(
                width: double.infinity,
                child: Text(widget.link.address, style: _addressStyle(context)),
              ),
            ),
          ),
        ),
      ),
    );

    final box = _AddressBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacing2xs,
        children: [_HostLine(widget.link), address],
      ),
    );
    if (!tv) return box;

    return Focus(
      focusNode: _ownNode,
      canRequestFocus: _scrolls,
      skipTraversal: !_scrolls,
      onKeyEvent: _onKey,
      child: Builder(
        builder:
            (context) => GlitchFocusRing.around(
              visible: Focus.of(context).hasFocus,
              radius: metrics.roundCard,
              child: box,
            ),
      ),
    );
  }
}
