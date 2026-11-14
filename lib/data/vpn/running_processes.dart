// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

/// One executable running now, as the process picker offers it: the exe's file
/// name, the whole path Windows gave, and the name Windows gives the file (its
/// file description), empty where it has none.
class RunningProcess {
  const RunningProcess({
    required this.exeName,
    required this.path,
    this.description = '',
  });

  final String exeName;
  final String path;
  final String description;
}

/// What runs on this machine, each executable once, sorted by the name the
/// picker shows. A process whose path the system does not hand to this app is
/// left out. The seam the tests fake.
abstract interface class RunningProcessesSource {
  Future<List<RunningProcess>> list();
}

/// Nothing is listed where the OS has no process enumeration this app reads.
final class NoRunningProcesses implements RunningProcessesSource {
  const NoRunningProcesses();

  @override
  Future<List<RunningProcess>> list() async => const [];
}

/// Reads Windows' process table through `psapi` and `kernel32`: every id from
/// `EnumProcesses`, its image path from `QueryFullProcessImageNameW` over a
/// handle opened with the least right that answers, and the file description
/// from `version.dll`. It runs on a short-lived isolate, so the UI thread waits
/// on nothing.
final class WindowsRunningProcesses implements RunningProcessesSource {
  const WindowsRunningProcesses();

  @override
  Future<List<RunningProcess>> list() => Isolate.run(_readProcesses);
}

/// The source for the running OS.
RunningProcessesSource defaultRunningProcesses() =>
    Platform.isWindows
        ? const WindowsRunningProcesses()
        : const NoRunningProcesses();

const _processQueryLimitedInformation = 0x1000;
const _maximumProcessIds = 4096;
const _maximumPathCharacters = 32768;

typedef _EnumProcessesNative =
    Int32 Function(Pointer<Uint32>, Uint32, Pointer<Uint32>);
typedef _EnumProcesses = int Function(Pointer<Uint32>, int, Pointer<Uint32>);
typedef _OpenProcessNative = IntPtr Function(Uint32, Int32, Uint32);
typedef _OpenProcess = int Function(int, int, int);
typedef _CloseHandleNative = Int32 Function(IntPtr);
typedef _CloseHandle = int Function(int);
typedef _QueryImageNameNative =
    Int32 Function(IntPtr, Uint32, Pointer<Utf16>, Pointer<Uint32>);
typedef _QueryImageName =
    int Function(int, int, Pointer<Utf16>, Pointer<Uint32>);
typedef _VersionSizeNative = Uint32 Function(Pointer<Utf16>, Pointer<Uint32>);
typedef _VersionSize = int Function(Pointer<Utf16>, Pointer<Uint32>);
typedef _VersionInfoNative =
    Int32 Function(Pointer<Utf16>, Uint32, Uint32, Pointer<Uint8>);
typedef _VersionInfo = int Function(Pointer<Utf16>, int, int, Pointer<Uint8>);
typedef _VersionQueryNative =
    Int32 Function(
      Pointer<Uint8>,
      Pointer<Utf16>,
      Pointer<Pointer<Void>>,
      Pointer<Uint32>,
    );
typedef _VersionQuery =
    int Function(
      Pointer<Uint8>,
      Pointer<Utf16>,
      Pointer<Pointer<Void>>,
      Pointer<Uint32>,
    );

List<RunningProcess> _readProcesses() {
  final psapi = DynamicLibrary.open('psapi.dll');
  final kernel = DynamicLibrary.open('kernel32.dll');
  final version = DynamicLibrary.open('version.dll');
  final enumProcesses = psapi
      .lookupFunction<_EnumProcessesNative, _EnumProcesses>('EnumProcesses');
  final openProcess = kernel.lookupFunction<_OpenProcessNative, _OpenProcess>(
    'OpenProcess',
  );
  final closeHandle = kernel.lookupFunction<_CloseHandleNative, _CloseHandle>(
    'CloseHandle',
  );
  final queryImageName = kernel
      .lookupFunction<_QueryImageNameNative, _QueryImageName>(
        'QueryFullProcessImageNameW',
      );
  final versionSize = version.lookupFunction<_VersionSizeNative, _VersionSize>(
    'GetFileVersionInfoSizeW',
  );
  final versionInfo = version.lookupFunction<_VersionInfoNative, _VersionInfo>(
    'GetFileVersionInfoW',
  );
  final versionQuery = version
      .lookupFunction<_VersionQueryNative, _VersionQuery>('VerQueryValueW');

  return using((arena) {
    final ids = arena<Uint32>(_maximumProcessIds);
    final bytesReturned = arena<Uint32>();
    if (enumProcesses(ids, _maximumProcessIds * 4, bytesReturned) == 0) {
      return const [];
    }
    final count = bytesReturned.value ~/ 4;
    final pathBuffer = arena<Uint16>(_maximumPathCharacters).cast<Utf16>();
    final pathLength = arena<Uint32>();

    final byExe = <String, RunningProcess>{};
    for (var index = 0; index < count; index++) {
      final id = ids[index];
      if (id == 0) continue;
      final handle = openProcess(_processQueryLimitedInformation, 0, id);
      if (handle == 0) continue;
      pathLength.value = _maximumPathCharacters;
      final ok = queryImageName(handle, 0, pathBuffer, pathLength);
      closeHandle(handle);
      if (ok == 0 || pathLength.value == 0) continue;
      final path = pathBuffer.toDartString(length: pathLength.value);
      final exeName = path.substring(path.lastIndexOf(r'\') + 1);
      if (exeName.isEmpty) continue;
      byExe.putIfAbsent(
        exeName.toLowerCase(),
        () => RunningProcess(
          exeName: exeName,
          path: path,
          description: _fileDescription(
            path,
            versionSize,
            versionInfo,
            versionQuery,
          ),
        ),
      );
    }

    return sortedByShownName(byExe.values);
  });
}

/// The name the picker shows for [process]: the file description, or with none
/// the exe's own name.
String shownName(RunningProcess process) =>
    process.description.isEmpty ? process.exeName : process.description;

/// [processes] by the name the picker shows, ignoring case.
List<RunningProcess> sortedByShownName(Iterable<RunningProcess> processes) =>
    processes.toList()..sort(
      (a, b) =>
          shownName(a).toLowerCase().compareTo(shownName(b).toLowerCase()),
    );

/// The file's `FileDescription`, in the language its first translation names,
/// or empty where the file carries none.
String _fileDescription(
  String path,
  _VersionSize versionSize,
  _VersionInfo versionInfo,
  _VersionQuery versionQuery,
) {
  return using((arena) {
    final native = path.toNativeUtf16(allocator: arena);
    final handle = arena<Uint32>();
    final size = versionSize(native, handle);
    if (size == 0) return '';
    final block = arena<Uint8>(size);
    if (versionInfo(native, 0, size, block) == 0) return '';

    final value = arena<Pointer<Void>>();
    final length = arena<Uint32>();
    var language = '040904B0';
    if (versionQuery(
              block,
              r'\VarFileInfo\Translation'.toNativeUtf16(allocator: arena),
              value,
              length,
            ) !=
            0 &&
        length.value >= 4) {
      final pair = value.value.cast<Uint16>();
      language =
          pair[0].toRadixString(16).padLeft(4, '0') +
          pair[1].toRadixString(16).padLeft(4, '0');
    }
    final query = '\\StringFileInfo\\$language\\FileDescription';
    if (versionQuery(
              block,
              query.toNativeUtf16(allocator: arena),
              value,
              length,
            ) ==
            0 ||
        length.value == 0) {
      return '';
    }
    return value.value.cast<Utf16>().toDartString().trim();
  });
}
