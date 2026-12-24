// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'routing_rules_service.dart' show ownExecutableNames;

/// The app installed on this Windows, which its VPN service stands beside.
/// Null where there is none, or it is this very copy.
String? installedCopyPath() {
  if (!Platform.isWindows) return null;
  final command = _serviceCommand();
  if (command == null) return null;
  final folder = p.windows.dirname(executableOf(command));
  if (p.windows.equals(
    folder,
    p.windows.dirname(Platform.resolvedExecutable),
  )) {
    return null;
  }
  for (final name in ownExecutableNames) {
    final executable = p.windows.join(folder, name);
    if (File(executable).existsSync()) return executable;
  }
  return null;
}

/// The program a service's command line starts, quoted there or not.
@visibleForTesting
String executableOf(String command) =>
    RegExp(
      r'^\s*"?(.*?\.exe)',
      caseSensitive: false,
    ).firstMatch(command)?.group(1) ??
    command;

/// `ImagePath` of the service the installer registers (`glitch_vpn.iss`).
String? _serviceCommand() {
  const localMachine = 0x80000002;
  const stringTypes = 0x00000002 | 0x00000004;
  const maximumLength = 1024;
  return using((arena) {
    final text = arena<Uint16>(maximumLength);
    final size = arena<Uint32>()..value = maximumLength * sizeOf<Uint16>();
    final read = DynamicLibrary.open('advapi32.dll').lookupFunction<
      Int32 Function(
        IntPtr,
        Pointer<Utf16>,
        Pointer<Utf16>,
        Uint32,
        Pointer<Uint32>,
        Pointer<Uint16>,
        Pointer<Uint32>,
      ),
      int Function(
        int,
        Pointer<Utf16>,
        Pointer<Utf16>,
        int,
        Pointer<Uint32>,
        Pointer<Uint16>,
        Pointer<Uint32>,
      )
    >('RegGetValueW');
    final error = read(
      localMachine,
      r'SYSTEM\CurrentControlSet\Services\GlitchVpnCore'.toNativeUtf16(
        allocator: arena,
      ),
      'ImagePath'.toNativeUtf16(allocator: arena),
      stringTypes,
      nullptr,
      text,
      size,
    );
    return error == 0 ? text.cast<Utf16>().toDartString() : null;
  });
}
