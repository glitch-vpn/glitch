// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "hotspot_switch.h"

#include <flutter/dart_project.h>
#include <flutter/flutter_engine.h>
#include <glitch_vpn_core/glitch_vpn_core_plugin_c_api.h>
#include <windows.h>

#include <cstdlib>
#include <filesystem>

#include "utils.h"
#include "win32_window.h"

namespace {

// Both also in installer/inno/glitch_vpn.iss.
constexpr char kStopHotspotSwitch[] = "--stop-hotspot";
constexpr int kHotspotOfAnotherCopy = 3;

// In lib/main.dart. It ends the process with the exit code.
constexpr char kStopHotspotEntryPoint[] = "stopHotspotForUninstall";

// One Glitch runs in a session and Windows has one hotspot, so while a portable
// copy runs the hotspot is that copy's. A copy with no window yet may be either:
// the uninstaller asks again once it has ended its own.
bool AnotherCopyRuns() {
  const HWND window = FindRunningGlitchWindow();
  if (!window) {
    const HANDLE instance =
        ::OpenMutexW(SYNCHRONIZE, FALSE, kGlitchInstanceMutex);
    if (!instance) return ::GetLastError() == ERROR_ACCESS_DENIED;
    ::CloseHandle(instance);
    return true;
  }
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(window, &process_id);
  const HANDLE process =
      ::OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process_id);
  if (!process) return true;
  constexpr DWORD kLongestPath = 32768;
  std::wstring path(kLongestPath, L'\0');
  DWORD length = kLongestPath;
  if (!::QueryFullProcessImageNameW(process, 0, path.data(), &length)) length = 0;
  ::CloseHandle(process);
  path.resize(length);
  return !SameExecutablePath(path, ExecutablePath());
}

int StopHotspot() {
  if (AnotherCopyRuns()) return kHotspotOfAnotherCopy;
  flutter::DartProject project(
      (std::filesystem::path(ExecutablePath()).parent_path() / L"data").wstring());
  flutter::FlutterEngine engine(project);
  // The only plugin the entry point calls: the others expect a window.
  GlitchVpnCorePluginCApiRegisterWithRegistrar(
      engine.GetRegistrarForPlugin("GlitchVpnCorePluginCApi"));
  if (!engine.Run(kStopHotspotEntryPoint)) return EXIT_FAILURE;
  MSG message;
  while (::GetMessageW(&message, nullptr, 0, 0) > 0) {
    ::TranslateMessage(&message);
    ::DispatchMessageW(&message);
  }
  return EXIT_FAILURE;
}

}  // namespace

std::optional<int> RunHotspotSwitch(const std::vector<std::string>& arguments) {
  if (arguments.size() != 1 || arguments.front() != kStopHotspotSwitch) {
    return std::nullopt;
  }
  return StopHotspot();
}
