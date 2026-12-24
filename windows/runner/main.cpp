#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>
#include <filesystem>

#include "flutter_window.h"
#include "hotspot_switch.h"
#include "system_proxy_windows.h"
#include "utils.h"
#include "win32_window.h"

namespace {

constexpr DWORD kElevationHandoffMilliseconds = 5000;
constexpr DWORD kLinkDeliveryMilliseconds = 2000;
// How long the system proxy may hold a start before its window, and an end after it.
constexpr DWORD kSystemProxyMilliseconds = 3000;

// Whether this process is the first of its executable. The mutex lives as long as the process.
bool IsFirstOfThisCopy() {
  if (::FindWindowW(GlitchWindowClassName().c_str(), nullptr)) return false;
  const std::wstring name = kGlitchInstanceMutex + GlitchWindowClassName();
  return ::CreateMutexW(nullptr, FALSE, name.c_str()) && ::GetLastError() != ERROR_ALREADY_EXISTS;
}

// The first argument that is not a switch: the link the OS passed when it
// opened the registered scheme. What it is worth is Dart's to decide.
std::string FirstLinkArgument(const std::vector<std::string>& args) {
  for (const std::string& arg : args) {
    if (!arg.empty() && arg[0] != '-') return arg;
  }
  return std::string();
}

void ForwardToFirstInstance(bool sign_in, const std::string& link) {
  if (sign_in && link.empty()) return;
  HWND existing_window =
      ::FindWindowW(GlitchWindowClassName().c_str(), nullptr);
  const bool same_copy = existing_window != nullptr;
  if (!existing_window) existing_window = FindRunningGlitchWindow();
  if (!existing_window) return;
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(existing_window, &process_id);
  if (process_id) ::AllowSetForegroundWindow(process_id);
  ::PostMessageW(existing_window, kGlitchVpnRestoreMessage, 0, 0);
  if (same_copy && !link.empty() && link.size() <= kGlitchVpnLinkMaxBytes) {
    COPYDATASTRUCT data = {};
    data.dwData = kGlitchVpnLinkCopyData;
    data.cbData = static_cast<DWORD>(link.size());
    data.lpData = const_cast<char*>(link.data());
    ::SendMessageTimeoutW(existing_window, WM_COPYDATA, 0,
                          reinterpret_cast<LPARAM>(&data),
                          SMTO_ABORTIFHUNG | SMTO_ERRORONEXIT,
                          kLinkDeliveryMilliseconds, nullptr);
  }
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
      std::find(arguments.begin(), arguments.end(), "--glitch-admin-elevated") !=
      arguments.end();
  // Open on Home asks for this copy while another holds the instance (lib/app/connect_steps.dart).
  const bool beside =
      std::find(arguments.begin(), arguments.end(), "--beside-another-copy") !=
      arguments.end();
  const std::string link = FirstLinkArgument(arguments);

  ::SetLastError(ERROR_SUCCESS);
  HANDLE instance_mutex = ::CreateMutexExW(
      nullptr, kGlitchInstanceMutex, CREATE_MUTEX_INITIAL_OWNER,
      SYNCHRONIZE | MUTEX_MODIFY_STATE);
  const DWORD mutex_error = ::GetLastError();
  bool owns_instance = instance_mutex && mutex_error != ERROR_ALREADY_EXISTS;
  if (instance_mutex && !owns_instance && elevation_handoff) {
    // The core's UAC launcher starts this process before it quits its own.
    const DWORD wait =
        ::WaitForSingleObject(instance_mutex, kElevationHandoffMilliseconds);
    owns_instance = wait == WAIT_OBJECT_0 || wait == WAIT_ABANDONED;
  }
  int exit_code = EXIT_FAILURE;
  if (owns_instance || (instance_mutex && beside && IsFirstOfThisCopy())) {
    // A copy that died may have left Windows pointed at a port nobody serves.
    HoldUntil(StartSystemProxyRestore(),
              ::GetTickCount64() + kSystemProxyMilliseconds);
    exit_code = RunWindow(std::move(arguments), link);
    if (owns_instance) ::ReleaseMutex(instance_mutex);
  } else if (instance_mutex || mutex_error == ERROR_ACCESS_DENIED) {
    ForwardToFirstInstance(sign_in && !elevation_handoff, link);
    exit_code = EXIT_SUCCESS;
  }
  if (instance_mutex) {
    ::CloseHandle(instance_mutex);
  }
  ::CoUninitialize();
  return exit_code;
}
