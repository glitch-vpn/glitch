// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/app_database.dart';
import '../../data/db/tables.dart';
import '../../data/repositories/server_group.dart';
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

/// The name a group of servers is shown under: its provider's, or the words of
/// the built-in group.
String serverGroupTitle(Translations translations, ServerGroup group) =>
    switch (group.provider) {
      final provider? => providerDisplayName(translations, provider),
      null => translations.serverSelection.favourites,
    };
