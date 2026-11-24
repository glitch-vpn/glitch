// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_effects.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_camera_view.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../i18n/translations.g.dart';
import '../application/link_scan_flow.dart';
import 'scanner_preview.dart';

/// How K38's Send to TV and Receive from TV take the TV's code: on the phone
/// F20's camera with «Enter address and code» under it (AM24, DM6), after a
/// failed scan the failure in the camera's place (AM27, AM28), and where there
/// is no camera, or the person chose the fields, the address and code form.
class LinkEntryBody extends StatelessWidget {
  const LinkEntryBody({
    required this.form,
    required this.scan,
    required this.onConnect,
    super.key,
  });

  final LinkFormController<ClosableLink> form;

  /// Null where there is no camera: the form alone.
  final LinkScanFlow? scan;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final scan = this.scan;
    return switch (scan?.view) {
      LinkScanView.camera => _LinkCamera(scan: scan!),
      LinkScanView.failure => _LinkScanFailure(failure: scan!.failure!),
      LinkScanView.fields ||
      null => LinkForm(controller: form, onConnect: onConnect),
    };
  }
}

/// The action under [LinkEntryBody]: Connect for the fields, «Scan again» after
/// a failure, and «Enter address and code» under the camera.
Widget linkEntryFooter({
  required LinkFormController<ClosableLink> form,
  required LinkScanFlow? scan,
  required VoidCallback onConnect,
}) => switch (scan?.view) {
  LinkScanView.camera => _EnterAddressAndCode(scan: scan!),
  LinkScanView.failure => _ScanAgainButton(scan: scan!),
  LinkScanView.fields ||
  null => LinkConnectButton(form: form, onConnect: onConnect),
};

/// What the body is showing, so a sheet crossfades between the camera, the
/// failure and the fields.
Object? linkEntryBodyKey(LinkScanFlow? scan) => scan?.view;

class _LinkCamera extends StatefulWidget {
  const _LinkCamera({required this.scan});

  final LinkScanFlow scan;

  @override
  State<_LinkCamera> createState() => _LinkCameraState();
}

class _LinkCameraState extends State<_LinkCamera> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the system's settings, where access may have been given.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.scan.camera == LinkScanCamera.denied) {
          unawaited(widget.scan.start());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scan = widget.scan;
    final camera = context.t.addConfig.camera;
    final labels = context.t.deviceLink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchCameraView(
          state: switch (scan.camera) {
            LinkScanCamera.denied => GlitchCameraState.denied,
            LinkScanCamera.unavailable => GlitchCameraState.unavailable,
            LinkScanCamera.starting ||
            LinkScanCamera.reading ||
            null => GlitchCameraState.scanning,
          },
          deniedLabel: camera.off,
          unavailableLabel: camera.unavailable,
          allowLabel: camera.allow,
          feed: switch ((scan.camera, scan.cameraController)) {
            (LinkScanCamera.reading, final controller?) => ScannerPreview(
              controller: controller,
            ),
            _ => null,
          },
          onAllow: scan.allow,
        ),
        if (scan.wrongDirection)
          Padding(
            padding: EdgeInsets.only(top: metrics.spacingSm),
            child: Text(
              labels.wrongDirection(
                action: switch (scan.expected) {
                  LinkDirection.toListener => labels.receiveFromTv,
                  LinkDirection.fromListener => labels.sendToTv,
                },
              ),
              style: tokens.typography.bodyS.copyWith(
                color: tokens.colors.dangerFg,
              ),
            ),
          ),
        // The footer sits `spacing-sm` below; the design leaves `spacing-md`.
        SizedBox(height: metrics.spacing2xs),
      ],
    );
  }
}

/// AM27 and AM28: what happened in the camera's place, as K3's empty state is
/// laid out.
class _LinkScanFailure extends StatelessWidget {
  const _LinkScanFailure({required this.failure});

  static const _glyphSize = 32.0;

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
      LinkScanFailure.unreached => (
        tokens.icons.tvNotReached,
        labels.tvNotReached,
        labels.sameNetwork,
      ),
    };

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: metrics.spacing2xl,
        horizontal: metrics.spacingMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingSm,
        children: [
          GlyphSlot(icon: icon, size: _glyphSize, color: colors.mutedFg),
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
                  style: tokens.typography.body.copyWith(color: colors.mutedFg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// F20's row under the camera, inset so the primary's aberration stays in the
/// column, as AM8's.
class _EnterAddressAndCode extends StatelessWidget {
  const _EnterAddressAndCode({required this.scan});

  final LinkScanFlow scan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: GlitchEffects.buttonPrimaryReach * context.tokens.metrics.scale,
    ),
    child: GlitchButton.primary(
      label: context.t.deviceLink.enterAddressAndCode,
      block: true,
      onPressed: scan.enterAddressAndCode,
    ),
  );
}

class _ScanAgainButton extends StatelessWidget {
  const _ScanAgainButton({required this.scan});

  final LinkScanFlow scan;

  @override
  Widget build(BuildContext context) => GlitchButton.secondary(
    label: context.t.deviceLink.scanAgain,
    icon: context.tokens.icons.scanQr,
    block: true,
    onPressed: () => unawaited(scan.scanAgain()),
  );
}
