#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>
#include <filesystem>

#include "flutter_window.h"
#include "hotspot_switch.h"
#include "link_forwarding.h"
#include "system_proxy_windows.h"
#include "utils.h"
#include "win32_window.h"

namespace {

constexpr DWORD kElevationHandoffMilliseconds = 5000;
// How long the system proxy may hold a start before its window, and an end after it.
constexpr DWORD kSystemProxyMilliseconds = 3000;

// Whether this process is the first of its executable. The mutex lives as long as the process.
bool IsFirstOfThisCopy() {
  if (::FindWindowW(GlitchWindowClassName().c_str(), nullptr)) return false;
  const std::wstring name = kGlitchInstanceMutex + GlitchWindowClassName();
  return ::CreateMutexW(nullptr, FALSE, name.c_str()) && ::GetLastError() != ERROR_ALREADY_EXISTS;
}

int RunWindow(std::vector<std::string> arguments, const std::string& link) {
  // Explorer does not start Run entries from the executable's directory.
  const auto data_path = std::filesystem::path(ExecutablePath()).parent_path() /
                         L"data";
  flutter::DartProject project(data_path.wstring());
  project.set_dart_entrypoint_arguments(std::move(arguments));

  FlutterWindow window(project);
  window.SetInitialLink(link);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(kGlitchWindowTitle, origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  MSG message;
  while (::GetMessageW(&message, nullptr, 0, 0) > 0) {
    ::TranslateMessage(&message);
    ::DispatchMessageW(&message);
  }
  // What Dart restored, or could not. The watcher does it past the deadline.
  HoldUntil(StartSystemProxyRestore(),
            ::GetTickCount64() + kSystemProxyMilliseconds);
  return EXIT_SUCCESS;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  auto arguments = GetCommandLineArguments();
  if (const auto exit_code = RunSystemProxySwitch(arguments)) return *exit_code;
  if (const auto exit_code = RunHotspotSwitch(arguments)) return *exit_code;

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  const bool sign_in = std::find(arguments.begin(), arguments.end(), "--tray") !=
                       arguments.end();
  const bool elevation_handoff =
      std::find(arguments.begin(), arguments.end(), kElevatedArgument) !=
      arguments.end();
  // Open on Home asks for this copy while another holds the instance (lib/app/connect_steps.dart).
  const bool beside =
      std::find(arguments.begin(), arguments.end(), "--beside-another-copy") !=
      arguments.end();
  const std::string link = LaunchLink(arguments);

  InstanceMutex instance_mutex = OpenInstanceMutex(kGlitchInstanceMutex);
  if (instance_mutex.held_elsewhere && elevation_handoff) {
    // The core's UAC launcher starts this process before it quits its own.
    WaitForInstance(&instance_mutex, kGlitchInstanceMutex,
                    kElevationHandoffMilliseconds);
  }
  const bool runs_beside = !instance_mutex.owned && instance_mutex.handle &&
                           beside && IsFirstOfThisCopy();
  const bool only_signs_in = sign_in && !elevation_handoff && link.empty();
  if (!instance_mutex.owned && !runs_beside && instance_mutex.held_elsewhere &&
      !only_signs_in) {
    ForwardToFirstInstance(&instance_mutex, kGlitchInstanceMutex,
                           GlitchWindowClassName(), FindRunningGlitchWindow,
                           link);
  }
  int exit_code = EXIT_FAILURE;
  if (instance_mutex.owned || runs_beside) {
    // A copy that died may have left Windows pointed at a port nobody serves.
    HoldUntil(StartSystemProxyRestore(),
              ::GetTickCount64() + kSystemProxyMilliseconds);
    exit_code = RunWindow(std::move(arguments), link);
    if (instance_mutex.owned) ::ReleaseMutex(instance_mutex.handle);
  } else if (instance_mutex.held_elsewhere) {
    exit_code = EXIT_SUCCESS;
  }
  if (instance_mutex.handle) {
    ::CloseHandle(instance_mutex.handle);
  }
  ::CoUninitialize();
  return exit_code;
}
