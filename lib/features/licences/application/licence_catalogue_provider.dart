// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/documentation_addresses.dart';
import '../../../data/data_providers.dart';
import '../data/licence_catalogue.dart';

part 'licence_catalogue_provider.g.dart';

/// Flutter's registry, grouped for the list.
@riverpod
Future<LicenceCatalogue> licenceCatalogue(Ref ref) =>
    readLicenceCatalogue(LicenseRegistry.licenses);

/// The address «Source code» opens: the repository at the running version's
/// tag, where the core and the engines are reached by their pinned refs.
@riverpod
String licencesSourceUrl(Ref ref) =>
    '${DocumentationAddresses.sourceRepositoryUrl}/tree/v${ref.watch(appVersionProvider)}';
