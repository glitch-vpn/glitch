// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:file_selector/file_selector.dart';

/// The text of the file the user picks in the system's dialog, or null when
/// none was picked, the file is larger than [maximumBytes], or it is not UTF-8:
/// such a file is no file, not a parse failure.
Future<String?> pickTextFile({required int maximumBytes}) async {
  final file = await openFile();
  if (file == null || await file.length() > maximumBytes) return null;
  try {
    return await file.readAsString();
  } on FormatException {
    return null;
  }
}
