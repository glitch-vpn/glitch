// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The name a user reads where no translation is in reach. The other copies
/// are `appName` in `lib/i18n`, `app_name` in
/// `android/app/src/main/res/values/strings.xml`, `MyAppName` in
/// `installer/inno/glitch_vpn.iss`, `kGlitchWindowTitle` in
/// `windows/runner/win32_window.h`, FileDescription and ProductName in
/// `windows/runner/Runner.rc`, `kRunValue` in `windows/runner/windows_tray.cpp`,
/// the title in `web/index.html`, `name` in `web/manifest.json`, and
/// `CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist`.
const clientName = 'Glitch';
