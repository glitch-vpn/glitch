// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/app_database.dart';
import '../../data/db/tables.dart';
import '../../i18n/translations.g.dart';
import '../utils/untrusted_input.dart';

/// The name a provider is shown under: the manual group's default name is the
/// words the design draws, and a name the user chose stays theirs.
String providerDisplayName(
  Translations translations,
  ConfigProvider provider,
) =>
    provider.kind == ProviderKind.manual &&
            provider.name == manualProviderDefaultName
        ? translations.serverSelection.myOwnServers
        : displayedText(provider.name);
