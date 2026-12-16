// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Also listed under assets in pubspec.yaml.
const commonRootsAsset = 'assets/certificates/common_roots.pem';

/// Trusts the certificates in [commonRootsAsset].
///
/// When the bundle cannot be read or parsed, the roots already trusted stay.
Future<void> addCommonRoots({
  @visibleForTesting SecurityContext? context,
  @visibleForTesting AssetBundle? bundle,
}) async {
  final target = context ?? SecurityContext.defaultContext;
  final source = bundle ?? rootBundle;
  try {
    final data = await source.load(commonRootsAsset);
    target.setTrustedCertificatesBytes(Uint8List.sublistView(data));
  } on Object catch (error) {
    // The text can name a path.
    debugPrint('Common roots were not added: ${error.runtimeType}');
  }
}
