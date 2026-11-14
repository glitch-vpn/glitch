// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'executable_file.g.dart';

/// Where a process rule takes a name from a file on disk. The seam a test
/// overrides, as the system's dialog cannot be driven there. Only the exe's
/// name leaves it: a rule never stores a path.
abstract interface class ExecutableFile {
  /// The file name of the program the user picks, or null when the dialog is
  /// closed.
  Future<String?> pickName();
}

final class SystemExecutableFile implements ExecutableFile {
  const SystemExecutableFile();

  static const _programs = XTypeGroup(label: 'exe', extensions: ['exe']);

  @override
  Future<String?> pickName() async {
    final file = await openFile(acceptedTypeGroups: const [_programs]);
    final name = file?.name;
    return name == null || name.isEmpty ? null : name;
  }
}

@Riverpod(keepAlive: true)
ExecutableFile executableFile(Ref ref) => const SystemExecutableFile();
