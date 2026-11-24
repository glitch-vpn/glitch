// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../i18n/translations.g.dart';
import '../application/link_scan_flow.dart';
import 'link_state_layout.dart';
import 'qr_camera_view.dart';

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
    if (scan == null) return LinkForm(controller: form, onConnect: onConnect);
    return switch (scan.view) {
      ScanShowsCamera() => _LinkCamera(scan: scan),
      ScanShowsFailure(:final failure) => _LinkScanFailure(failure: failure),
      ScanShowsFields() => LinkForm(controller: form, onConnect: onConnect),
    };
  }
}

/// The action under [LinkEntryBody]: Connect for the fields, «Scan again» after
/// a failure, and «Enter address and code» under the camera.
class LinkEntryFooter extends StatelessWidget {
  const LinkEntryFooter({
    required this.form,
    required this.scan,
    required this.onConnect,
    super.key,
  });

  final LinkFormController<ClosableLink> form;
  final LinkScanFlow? scan;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final scan = this.scan;
    if (scan == null) {
      return LinkConnectButton(form: form, onConnect: onConnect);
    }
    return switch (scan.view) {
      ScanShowsCamera() => _EnterAddressAndCode(scan: scan),
      ScanShowsFailure() => _ScanAgainButton(scan: scan),
      ScanShowsFields() => LinkConnectButton(form: form, onConnect: onConnect),
    };
  }
}

/// What the body is showing, so a sheet crossfades between the camera, the
/// failure and the fields.
Object? linkEntryBodyKey(LinkScanFlow? scan) => scan?.view.runtimeType;

class _LinkCamera extends StatelessWidget {
  const _LinkCamera({required this.scan});

  final LinkScanFlow scan;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.deviceLink;

    return QrCameraView(
      camera: scan.camera,
      note:
          scan.wrongDirection
              ? Padding(
                padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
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
              )
              : null,
    );
  }
}

/// AM27 and AM28: what happened in the camera's place.
class _LinkScanFailure extends StatelessWidget {
  const _LinkScanFailure({required this.failure});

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

    return LinkStateLayout.glyph(
      icon: icon,
      color: colors.mutedFg,
      content: ConstrainedBox(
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
    );
  }
}

/// F20's row under the camera.
class _EnterAddressAndCode extends StatelessWidget {
  const _EnterAddressAndCode({required this.scan});

  final LinkScanFlow scan;

  @override
  Widget build(BuildContext context) => QrCameraActions(
    child: GlitchButton.primary(
      label: context.t.deviceLink.enterAddressAndCode,
      block: true,
      onPressed: scan.close,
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
