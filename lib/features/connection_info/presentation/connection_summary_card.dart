// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/country_names.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/l10n/proxy_session.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_tap_reach.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/proxy_access_panel.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import 'connection_values.dart';

/// K22's connection card, IM1: the phone's Info screen. A `surface` card with
/// the status word in its colour on its header and, under it, a row of 24 for
/// each fact: the label at the left, the value at the right edge. It does not
/// collapse; it is the screen's main content. A proxy mode is named in the
/// status word's place, with its address on the first row (IM15).
class ConnectionSummaryCard extends ConsumerWidget {
  const ConnectionSummaryCard({
    this.selection = ConnectionSelection.none,
    super.key,
  });

  static const headerHeight = 32.0;
  static const rowHeight = 24.0;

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
    final bodyS = tokens.typography.bodyS.copyWith(color: colors.fg);

    Widget name(String text) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: bodyS);

    Widget figure(String? text) =>
        text == null ? const NoValue() : SessionFigure(text);

    final labels = translations.connectionInfo;
    final mode = ref.watch(statusModeProvider);
    final isProxy = mode != ConnectionMode.vpn;
    final proxyAddress = proxyListenAddress(
      ref.watch(runningProxyProvider)?.port,
    );
    final word = switch (info.phase) {
      ConnectionPhase.connected when isProxy => proxyModeWord(
        translations,
        mode,
      ),
      ConnectionPhase.disconnected when isProxy => proxyNotRunning(
        translations,
        mode,
      ),
      _ => phaseWord(translations, info.phase),
    };
    final rows = <(String, Widget)>[
      if (node != null && isProxy)
        (
          translations.deviceLink.address,
          info.live && proxyAddress != null
              ? ProxyAddressLink(
                address: proxyAddress,
                onPressed: () => showProxyAccess(context),
                compact: true,
              )
              : const NoValue(),
        ),
      if (node != null) ...[
        (
          labels.provider,
          node.provider == null
              ? const NoValue()
              : name(providerDisplayName(translations, node.provider!)),
        ),
        (
          labels.serverName,
          name(
            node.balancer
                ? node.poolSize == null
                    ? translations.home.balancer
                    : labels.live.balancing(n: node.poolSize!)
                : node.name ?? '',
          ),
        ),
        if (!node.balancer)
          (
            labels.country,
            switch (node.countryCode) {
              final code? => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.spacingXs,
                children: [
                  CountryFlag.row(countryCode: code),
                  Flexible(
                    child: name(
                      countryName(
                        code,
                        translations.$meta.locale.flutterLocale,
                      ),
                    ),
                  ),
                ],
              ),
              null => const NoValue(),
            },
          ),
        (
          labels.protocol,
          switch (node.protocol) {
            final protocol? => ProtocolLine(
              protocol: protocol,
              rawLink: node.rawLink,
              transport: node.transport,
              marksUnverifiedTls: true,
            ),
            null => const NoValue(),
          },
        ),
      ],
      (
        labels.ipv4,
        info.live
            ? AddressValue(reading: info.ipv4, wraps: true)
            : const NoValue(),
      ),
      (
        labels.ipv6,
        info.live
            ? AddressValue(reading: info.ipv6, wraps: true)
            : const NoValue(),
      ),
      (
        labels.downloaded,
        figure(stats == null ? null : formatBytes(stats.downloadBytes, units)),
      ),
      (
        labels.uploaded,
        figure(stats == null ? null : formatBytes(stats.uploadBytes, units)),
      ),
      (
        labels.duration,
        figure(
          info.live && stats != null ? formatDuration(stats.durationMs) : null,
        ),
      ),
    ];

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(metrics.roundCard),
      child: GlitchTapReach(
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingSm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingXs,
            children: [
              SizedBox(
                height: textRowExtent(
                  context: context,
                  designHeight: headerHeight * metrics.scale,
                  style: tokens.typography.label,
                  lines: 1,
                ),
                child: Row(
                  spacing: metrics.spacingXs,
                  children: [
                    GlyphSlot(icon: tokens.icons.info, size: 16, box: 32),
                    Expanded(
                      child: Text(
                        word,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.label.copyWith(
                          color: phaseColor(colors, info.phase),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (node == null)
                Text(
                  labels.notSelected,
                  style: tokens.typography.body.copyWith(color: colors.mutedFg),
                )
              else
                for (final (label, value) in rows)
                  _Row(label: label, value: value),
            ],
          ),
        ),
      ),
    );
  }
}

bool _addressWraps(Widget value) => value is AddressValue && value.wraps;

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labelStyle = tokens.typography.labelS.copyWith(
      color: tokens.colors.mutedFg,
    );
    return _FactLine(
      gap: metrics.spacingSm,
      minHeight: textRowExtent(
        context: context,
        designHeight: ConnectionSummaryCard.rowHeight * metrics.scale,
        style: labelStyle,
        lines: 1,
      ),
      wrapValue: _addressWraps(value),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: labelStyle,
      ),
      value: value,
    );
  }
}

/// The label at the left and the value at the right edge. A label that does
/// not fit yields with an ellipsis and the value keeps its width. A value
/// wider than the line takes the line and its own overflow applies: a name
/// ellipsises (F7), a figure is clipped on its one line. An address that does
/// not fit takes the room beside the label and wraps onto another line,
/// because an address is never cut.
class _FactLine extends MultiChildRenderObjectWidget {
  _FactLine({
    required this.gap,
    required this.minHeight,
    required this.wrapValue,
    required Widget label,
    required Widget value,
  }) : super(children: [label, value]);

  final double gap;
  final double minHeight;
  final bool wrapValue;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFactLine(gap: gap, minHeight: minHeight, wrapValue: wrapValue);

  @override
  void updateRenderObject(BuildContext context, _RenderFactLine renderObject) {
    renderObject
      ..gap = gap
      ..minHeight = minHeight
      ..wrapValue = wrapValue;
  }
}

class _FactLineParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFactLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FactLineParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FactLineParentData> {
  _RenderFactLine({
    required double gap,
    required double minHeight,
    required bool wrapValue,
  }) : _gap = gap,
       _minHeight = minHeight,
       _wrapValue = wrapValue;

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _minHeight;
  double get minHeight => _minHeight;
  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    markNeedsLayout();
  }

  bool _wrapValue;
  bool get wrapValue => _wrapValue;
  set wrapValue(bool value) {
    if (_wrapValue == value) return;
    _wrapValue = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FactLineParentData) {
      child.parentData = _FactLineParentData();
    }
  }

  @override
  void performLayout() {
    final label = firstChild!;
    final value = childAfter(label)!;
    final maxWidth = constraints.maxWidth;
    final labelWidth = label.getMaxIntrinsicWidth(double.infinity);
    final rawValueWidth = value.getMaxIntrinsicWidth(double.infinity);
    final valueWidth = rawValueWidth.isFinite ? rawValueWidth : maxWidth;

    final double labelMax;
    final double valueMax;
    if (!maxWidth.isFinite) {
      labelMax = labelWidth;
      valueMax = rawValueWidth.isFinite ? rawValueWidth : 0;
    } else if (labelWidth + _gap + valueWidth <= maxWidth) {
      labelMax = labelWidth;
      valueMax = valueWidth;
    } else if (_wrapValue || !rawValueWidth.isFinite) {
      // An address, and a value with no finite intrinsic width, keep the
      // label and take the room beside it.
      labelMax = math.min(labelWidth, math.max(0.0, maxWidth - _gap));
      valueMax = math.max(0.0, maxWidth - _gap - labelMax);
    } else {
      valueMax = math.min(valueWidth, maxWidth);
      labelMax = math.max(0.0, maxWidth - _gap - valueMax);
    }

    label.layout(
      BoxConstraints(maxWidth: labelMax, maxHeight: constraints.maxHeight),
      parentUsesSize: true,
    );
    value.layout(
      BoxConstraints(
        maxWidth: valueMax,
        maxHeight: _wrapValue ? double.infinity : constraints.maxHeight,
      ),
      parentUsesSize: true,
    );

    // The frame's padding is what [minHeight] keeps around one line of the label.
    final padding = math.max(0.0, _minHeight - label.size.height);
    final content = math.max(label.size.height, value.size.height);
    final height = math.max(_minHeight, content + padding);
    final width =
        maxWidth.isFinite
            ? maxWidth
            : label.size.width + _gap + value.size.width;
    size = constraints.constrain(Size(width, height));

    (label.parentData! as _FactLineParentData).offset = Offset(
      0,
      (size.height - label.size.height) / 2,
    );
    (value.parentData! as _FactLineParentData).offset = Offset(
      size.width - value.size.width,
      (size.height - value.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
