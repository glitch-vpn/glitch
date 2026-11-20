// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/process_picker_controller.dart';

/// Rows fixed by the test. Search narrows a ready list and does not ask the
/// installed-apps source, which would replace them with the host's own.
class FixedAppPicker extends AppPickerController {
  FixedAppPicker(
    List<PickableApp> apps, {
    Map<String, Uint8List> icons = const {},
  }) : this._(AppPickerReady(apps: apps, icons: icons));

  FixedAppPicker.unavailable(InstalledAppsFailure failure)
    : this._(AppPickerUnavailable(failure));

  FixedAppPicker.loading() : this._(const AppPickerLoading());

  FixedAppPicker._(this._fixed);

  final AppPickerState _fixed;

  @override
  AppPickerState build() => _fixed;

  @override
  void search(String query) {
    switch (_fixed) {
      case AppPickerReady(:final apps, :final icons):
        state = AppPickerReady(apps: matchingApps(apps, query), icons: icons);
      case AppPickerLoading() || AppPickerUnavailable():
        return;
    }
  }
}
