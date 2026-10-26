// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../i18n/translations.g.dart';

/// Hands slang the language the user chose; a stored `null` follows the device.
Future<AppLocale> applyStoredLocale(String? code) =>
    code == null
        ? LocaleSettings.useDeviceLocale()
        : LocaleSettings.setLocale(AppLocaleUtils.parse(code));
