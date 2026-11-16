// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/licences/application/licence_catalogue_provider.dart';
import 'package:glitch_vpn/features/licences/data/component_licences.dart';
import 'package:glitch_vpn/features/licences/data/licence_catalogue.dart';

const _bsd = '''
Copyright 2013 The Dart project authors. All rights reserved.
Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Neither the name of Google Inc. nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.''';

const _mit = '''
MIT License

Copyright (c) 2019 The package authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction.''';

/// The packages K20's frames draw under Flutter packages, with the licence the
/// frames name for each.
const packagesWithLicence = <String, String>{
  'async': 'BSD-3-Clause',
  'camera': 'BSD-3-Clause',
  'collection': 'BSD-3-Clause',
  'crypto': 'BSD-3-Clause',
  'cupertino_icons': 'MIT',
  'drift': 'MIT',
  'ffi': 'BSD-3-Clause',
  'file_selector': 'BSD-3-Clause',
  'flutter': 'BSD-3-Clause',
  'flutter_riverpod': 'MIT',
  'flutter_secure_storage': 'BSD-3-Clause',
  'flutter_svg': 'MIT',
  'intl': 'BSD-3-Clause',
  'package_info_plus': 'BSD-3-Clause',
  'path': 'BSD-3-Clause',
  'path_provider': 'BSD-3-Clause',
  'qr_flutter': 'BSD-3-Clause',
  'riverpod': 'MIT',
  'riverpod_annotation': 'MIT',
  'share_plus': 'BSD-3-Clause',
  'slang': 'MIT',
  'slang_flutter': 'MIT',
  'sqlite3': 'MIT',
  'url_launcher': 'BSD-3-Clause',
  'vector_graphics': 'BSD-3-Clause',
  'window_manager': 'MIT',
  'yaml': 'MIT',
};

/// Replaces Flutter's registry with the components a build for one platform
/// carries and the packages above, short of the engine's many texts, so a
/// frame draws the same list on every run.
void fillLicenceRegistry({required bool windows}) {
  LicenseRegistry.reset();
  registerComponentLicences(windows: windows);
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(:key, :value) in packagesWithLicence.entries) {
      yield LicenseEntryWithLineBreaks([key], value == 'MIT' ? _mit : _bsd);
    }
  });
}

/// The catalogue of [fillLicenceRegistry]'s registry, read outside the test's
/// fake clock, since the files come off the disk, and handed to the screen as
/// the provider's answer.
Future<List<Override>> licenceCatalogueOverrides(
  WidgetTester tester, {
  required bool windows,
}) async {
  final catalogue = await readFilledLicenceCatalogue(tester, windows: windows);
  return [licenceCatalogueProvider.overrideWith((ref) => catalogue)];
}

/// [fillLicenceRegistry], then its catalogue, read outside the test's fake
/// clock.
Future<LicenceCatalogue> readFilledLicenceCatalogue(
  WidgetTester tester, {
  required bool windows,
}) async {
  fillLicenceRegistry(windows: windows);
  return (await tester.runAsync(
    () => readLicenceCatalogue(LicenseRegistry.licenses),
  ))!;
}
