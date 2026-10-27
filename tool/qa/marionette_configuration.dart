// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:glitch_vpn/core/ui/chevron_text_button.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_checkbox.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_tap_target.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:marionette_flutter/marionette_flutter.dart';

/// What Marionette needs to know about the app's own controls: which widgets
/// answer a tap, and what text names them. Text is matched exactly, so a field
/// is found by its placeholder and a rail item by its tooltip.
MarionetteConfiguration glitchMarionetteConfiguration(
  PrintLogCollector logCollector,
) => MarionetteConfiguration(
  logCollector: logCollector,
  isInteractiveElement:
      (element) => switch (element.widget) {
        GlitchSurface(:final onTap, :final enabled) => onTap != null && enabled,
        GlitchSurfaceTarget(:final onTap) => onTap != null,
        GlitchTapTarget(:final onTap) => onTap != null,
        GlitchButton(:final onPressed) => onPressed != null,
        ConnectButton(:final onPressed) => onPressed != null,
        SelectServerButton() ||
        ChevronTextButton() ||
        GlitchField() ||
        GlitchToggle() ||
        GlitchCheckbox() => true,
        _ => false,
      },
  extractText:
      (element) => switch (element.widget) {
        GlitchField(:final placeholder) => placeholder,
        GlitchButton(:final label, :final semanticLabel) =>
          label ?? semanticLabel,
        ConnectButton(:final label) => label,
        SelectServerButton(:final title) => title,
        GlitchToggle(:final value) ||
        GlitchCheckbox(:final value) => value ? 'on' : 'off',
        Tooltip(:final message) => message,
        // Marionette lists a Semantics label but does not match on it, so a
        // control named only by one (the bottom bar's icons) would be untappable.
        Semantics(:final properties) => properties.label,
        _ => null,
      },
);

/// Routes `debugPrint` into `get_logs` and still prints it, so the throttling
/// stays and the console shows the same lines. Flutter's own error report goes
/// through `debugPrint`, which is how an overflow reaches the collector.
PrintLogCollector collectDebugPrint() {
  final collector = PrintLogCollector();
  final print = debugPrint;
  debugPrint = (message, {wrapWidth}) {
    if (message != null) collector.addLog(message);
    print(message, wrapWidth: wrapWidth);
  };
  return collector;
}
