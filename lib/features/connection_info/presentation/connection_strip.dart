// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/country_names.dart';
import '../../../core/l10n/proxy_session.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import 'connection_values.dart';

/// K22's strip, IP1–IP3, IS1 and IS2: the Info page's first line, under the
/// window header across the body. Server, session time, the two exit addresses, the
/// protocol, the traffic and, at the right edge, the status. Slots stand 24
/// apart with no separator glyph; the server's name takes all the width the
/// other slots leave. Under [oneLineWidth] it is two lines, the addresses whole
/// on the second, and under [twoLinesWidth], where a larger interface scale
/// leaves the first no room, three: the server with the status, the figures and
/// the addresses.
class ConnectionStrip extends ConsumerWidget {
  const ConnectionStrip({this.selection = ConnectionSelection.none, super.key});

  /// The strip's height on one line.
  static const height = 48.0;

  /// One line of the two-line strip, in design pixels.
  static const lineHeight = 24.0;

  /// The strip's height in two lines: [lineHeight] twice and 12 above and below.
  static const twoLinesHeight = 72.0;

  static const threeLinesHeight = twoLinesHeight + lineHeight;

  /// The width, in design pixels, from which the server and the figures stand on
  /// one line.
  static const twoLinesWidth = 520.0;

  /// The width, in design pixels, from which every slot stands on one line.
  static const oneLineWidth = 1000.0;

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(connectionInfoProvider(selection));
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final units = translations.notification.units;
    final stats = info.stats;
    final node = info.node;
    final label = tokens.typography.labelS.copyWith(color: colors.mutedFg);

    // An address slot gives way in proportion to the text it holds, so when
    // everything fits each keeps its own width and when it does not they
    // shrink together. On its own line an address keeps its whole value.
    Widget labelled(
      String text,
      AddressReading reading, {
      required bool whole,
    }) {
      final valueLength = switch (reading) {
        _ when !info.live => 1,
        AddressReported(:final value) => value.length,
        AddressUnavailable(:final phrase) =>
          addressPhrase(translations, phrase).length,
      };
      final value =
          info.live ? AddressValue(reading: reading) : const NoValue();
      final slot = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingXs,
        children: [
          Text(text, maxLines: 1, style: label),
          if (whole) value else Flexible(child: value),
        ],
      );
      return whole
          ? slot
          : Flexible(flex: text.length + valueLength, child: slot);
    }

    Widget figure(IconData icon, String? text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacing2xs,
      children: [
        GlyphSlot(icon: icon, size: 12, color: colors.mutedFg),
        text == null ? const NoValue() : SessionFigure(text),
      ],
    );

    final sessionTime = figure(
      tokens.icons.sessionTime,
      info.live && stats != null ? formatDuration(stats.durationMs) : null,
    );
    final protocol = switch (node?.protocol) {
      final protocol? => ProtocolLine(
        protocol: protocol,
        rawLink: node?.rawLink,
        transport: node?.transport,
        marksUnverifiedTls: true,
      ),
      null => null,
    };
    final downloaded = figure(
      tokens.icons.download,
      stats == null ? null : formatBytes(stats.downloadBytes, units),
    );
    final uploaded = figure(
      tokens.icons.upload,
      stats == null ? null : formatBytes(stats.uploadBytes, units),
    );
    final proxyAddress = proxyListenAddress(
      ref.watch(runningProxyProvider)?.port,
    );
    final mode = ref.watch(statusModeProvider);
    final isProxy = mode != ConnectionMode.vpn;
    final status =
        info.phase == ConnectionPhase.connected && isProxy
            ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: metrics.spacingXs,
              children: [
                Text(
                  translations.proxy.mode.proxy,
                  maxLines: 1,
                  style: tokens.typography.labelS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
                if (proxyAddress != null)
                  ProxyAddressLink(
                    address: proxyAddress,
                    onPressed: () => showProxyAccess(context),
                  ),
              ],
            )
            : Text(
              info.phase == ConnectionPhase.disconnected && isProxy
                  ? proxyNotRunning(translations, mode)
                  : phaseWord(translations, info.phase),
              maxLines: 1,
              style: tokens.typography.labelS.copyWith(
                color: phaseColor(colors, info.phase),
              ),
            );

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.border, width: metrics.scale),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < oneLineWidth * metrics.scale) {
              // A proxy's address makes the status wide, and the standard
              // window then holds the line only with its slots closer.
              final gap = isProxy ? metrics.spacingSm : metrics.spacingLg;
              final figures = [
                sessionTime,
                if (protocol != null) Flexible(child: protocol),
                downloaded,
                uploaded,
              ];
              final figuresApart =
                  constraints.maxWidth < twoLinesWidth * metrics.scale;
              return SizedBox(
                height:
                    (figuresApart ? threeLinesHeight : twoLinesHeight) *
                    metrics.scale,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.spacingMd,
                    vertical: metrics.spacingSm,
                  ),
                  child: Column(
                    children: [
                      _StripLine(
                        gap: gap,
                        children: [
                          Expanded(
                            child:
                                figuresApart
                                    ? _ServerSlot(node: node)
                                    : _ServerAndFigures(
                                      node: node,
                                      gap: gap,
                                      children: figures,
                                    ),
                          ),
                          status,
                        ],
                      ),
                      if (figuresApart) _StripLine(gap: gap, children: figures),
                      _StripLine(
                        gap: metrics.spacingLg,
                        children: [
                          labelled(
                            translations.connectionInfo.ipv4,
                            info.ipv4,
                            whole: true,
                          ),
                          labelled(
                            translations.connectionInfo.ipv6,
                            info.ipv6,
                            whole: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }
            return SizedBox(
              height: height * metrics.scale,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
                child: Row(
                  spacing: metrics.spacingLg,
                  children: [
                    Expanded(
                      child: _ServerAndFigures(
                        node: node,
                        gap: metrics.spacingLg,
                        children: [
                          sessionTime,
                          labelled(
                            translations.connectionInfo.ipv4,
                            info.ipv4,
                            whole: false,
                          ),
                          labelled(
                            translations.connectionInfo.ipv6,
                            info.ipv6,
                            whole: false,
                          ),
                          if (protocol != null) protocol,
                          downloaded,
                          uploaded,
                        ],
                      ),
                    ),
                    status,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The server's name, which takes what [children] leave. They are held to the
/// line's width less [nameMinWidth], so a strip too narrow for them takes the
/// name's room down to that and then shrinks the ones that can.
class _ServerAndFigures extends StatelessWidget {
  const _ServerAndFigures({
    required this.node,
    required this.gap,
    required this.children,
  });

  /// The flag, the gap and a few letters of the name.
  static const nameMinWidth = 84.0;

  final LiveNode? node;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return LayoutBuilder(
      builder:
          (context, box) => Row(
            spacing: gap,
            children: [
              Expanded(child: _ServerSlot(node: node)),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(
                    0,
                    box.maxWidth - gap - nameMinWidth * metrics.scale,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: gap,
                  children: children,
                ),
              ),
            ],
          ),
    );
  }
}

/// One of the two-line strip's 24 lines: [children] on its centre line, [gap]
/// apart.
class _StripLine extends StatelessWidget {
  const _StripLine({required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return SizedBox(
      height: ConnectionStrip.lineHeight * metrics.scale,
      child: Row(spacing: gap, children: children),
    );
  }
}

class _ServerSlot extends StatelessWidget {
  const _ServerSlot({required this.node});

  final LiveNode? node;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final bodyS = tokens.typography.bodyS;

    Text name(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: bodyS.copyWith(color: color),
    );

    final node = this.node;
    if (node == null) {
      return name(translations.connectionInfo.notSelected, colors.mutedFg);
    }
    if (node.balancer) {
      return name(
        node.poolSize == null
            ? translations.home.balancer
            : translations.connectionInfo.live.balancing(n: node.poolSize!),
        colors.fg,
      );
    }

    final scale = tokens.metrics.scale;
    final countryText = switch (node.countryCode) {
      final code? => countryName(code, translations.$meta.locale.flutterLocale),
      null => null,
    };
    final nodeName = node.name ?? '';

    final gap = tokens.metrics.spacingXs;
    final flagWidth = CountryFlag.rowWidth * scale;
    final countryWidth =
        countryText == null
            ? 0.0
            : measureLineWidth(context, countryText, bodyS);

    // The name takes what the flag and the country leave, which keep their own
    // width; a slot too narrow for the country drops it, and one narrower than
    // its flag shows nothing.
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < flagWidth) return const SizedBox.shrink();
        final showCountry =
            countryText != null &&
            box.maxWidth >= flagWidth + 2 * gap + countryWidth;

        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            CountryFlag.row(countryCode: node.countryCode),
            Flexible(
              // The tooltip carries the whole name where the line ends in an
              // ellipsis, and a selection copies the whole name.
              child: Tooltip(
                message: nodeName,
                child: SelectionArea(child: name(nodeName, colors.fg)),
              ),
            ),
            if (showCountry) name(countryText, colors.mutedFg),
          ],
        );
      },
    );
  }
}
