// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_button_loader.dart';
import '../../../core/ui/glitch_camera_view.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/link_form.dart';
import '../../../i18n/translations.g.dart';
import '../application/qr_scan_flow.dart';
import 'qr_camera_view.dart';

/// F20's «Scan QR code» sheet (AM8): the camera, one reserved line under it and
/// no buttons. [onBack] makes it a step deeper than the place it was opened
/// from (AM34), with ← in the icon's place, and [holdsChoice] says whether that
/// place holds something of the person's.
GlitchPanelContent qrScanContent(
  BuildContext context,
  QrScanFlow scan, {
  VoidCallback? onBack,
  bool? holdsChoice,
}) => GlitchPanelContent(
  title: context.t.scanner.title,
  icon: onBack == null ? context.tokens.icons.scanQr : null,
  onBack: onBack,
  holdsChoice: holdsChoice,
  bodyKey: 'scan',
  focusesField: false,
  body: QrScanBody(scan: scan),
);

/// The camera and the line under it; a TV's code connecting or failing takes
/// the camera's place, and the square keeps its size.
class QrScanBody extends StatelessWidget {
  const QrScanBody({required this.scan, super.key});

  final QrScanFlow scan;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final phase = scan.phase;

    return QrCameraView(
      camera: scan.camera,
      content: switch (phase) {
        ScanReading() => null,
        ScanConnecting(:final host) => _Connecting(host: host),
        ScanFailed(:final failure) => _Failed(scan: scan, failure: failure),
      },
      note: Padding(
        padding: EdgeInsets.only(top: tokens.metrics.spacingXs),
        child: SizedBox(
          height:
              tokens.typography.bodyS.fontSize! *
              tokens.typography.bodyS.height!,
          child: Text(
            switch (phase) {
              ScanReading(notGlitchCode: true) =>
                context.t.scanner.notGlitchCode,
              _ => '',
            },
            textAlign: TextAlign.center,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.dangerFg,
            ),
          ),
        ),
      ),
    );
  }
}

/// AM33: the link opening, before the TV has named itself, so only its address
/// says where.
class _Connecting extends StatelessWidget {
  const _Connecting({required this.host});

  final String host;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingSm,
      children: [
        const GlitchButtonLoader(),
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: tokens.metrics.spacing2xs,
          children: [
            Text(
              context.t.scanner.connecting,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.strongMuted,
              ),
            ),
            LinkPeerHost(host, textAlign: TextAlign.center),
          ],
        ),
      ],
    );
  }
}

/// AM27 and AM28: what happened, and «Scan again» under it.
class _Failed extends StatelessWidget {
  const _Failed({required this.scan, required this.failure});

  final QrScanFlow scan;
  final LinkScanFailure failure;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;
    final labels = context.t.deviceLink;
    final (icon, title, hint) = switch (failure) {
      LinkScanFailure.expired => (
        tokens.icons.linkClosed,
        labels.codeExpired,
        labels.pressNewCode,
      ),
      LinkScanFailure.tvNotReached => (
        tokens.icons.tvNotReached,
        labels.tvNotReached,
        labels.sameNetwork,
      ),
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.spacingLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingLg,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingSm,
            children: [
              GlyphSlot(
                icon: icon,
                size: GlitchCameraView.noticeIconSize,
                color: colors.mutedFg,
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: EmptyState.textWidth * metrics.scale,
                ),
                child: Column(
                  spacing: metrics.spacing2xs,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: tokens.typography.title.copyWith(color: colors.fg),
                    ),
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: tokens.typography.body.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          GlitchButton.secondary(
            label: labels.scanAgain,
            icon: tokens.icons.scanQr,
            onPressed: () => unawaited(scan.scanAgain()),
          ),
        ],
      ),
    );
  }
}
