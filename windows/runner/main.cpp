#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>
#include <filesystem>

#include "flutter_window.h"
#include "utils.h"

// Whether [window] belongs to a process running this same executable, so a
// link and the restore request only ever go to this app's own first instance.
static bool WindowBelongsToThisExecutable(HWND window) {
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(window, &process_id);
  if (process_id == 0) return false;

  HANDLE process =
      ::OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process_id);
  if (!process) return false;

  wchar_t other[MAX_PATH];
  DWORD other_length = MAX_PATH;
  const bool read =
      ::QueryFullProcessImageNameW(process, 0, other, &other_length) != 0;
  ::CloseHandle(process);
  if (!read) return false;

  const auto own = ExecutablePath();
  if (own.empty()) return false;

  return ::CompareStringOrdinal(own.data(), static_cast<int>(own.size()), other,
                                static_cast<int>(other_length), TRUE) ==
         CSTR_EQUAL;
}

// The first argument that is not a switch: the link the OS passed when it
// opened the registered scheme. What it is worth is Dart's to decide.
static std::string FirstLinkArgument(const std::vector<std::string>& args) {
  for (const std::string& arg : args) {
    if (!arg.empty() && arg[0] != '-') return arg;
  }
  return std::string();
}

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  auto arguments = GetCommandLineArguments();
  const bool sign_in = std::find(arguments.begin(), arguments.end(), "--tray") !=
                       arguments.end();
  const std::string link = FirstLinkArgument(arguments);

  HANDLE instance_mutex =
      ::CreateMutexW(nullptr, FALSE, L"Local\\GlitchDesktopInstance");
  if (!instance_mutex) {
    ::CoUninitialize();
    return EXIT_FAILURE;
  }
  const DWORD mutex_error = ::GetLastError();
  if (mutex_error == ERROR_ALREADY_EXISTS) {
    HWND existing_window = ::FindWindowW(kGlitchWindowClassName, nullptr);
    if ((!sign_in || !link.empty()) && existing_window &&
        WindowBelongsToThisExecutable(existing_window)) {
      ::PostMessageW(existing_window, kGlitchVpnRestoreMessage, 0, 0);
      if (!link.empty()) {
        COPYDATASTRUCT data = {};
        data.dwData = kGlitchVpnLinkCopyData;
        data.cbData = static_cast<DWORD>(link.size());
        data.lpData = const_cast<char*>(link.data());
        ::SendMessageW(existing_window, WM_COPYDATA, 0,
                       reinterpret_cast<LPARAM>(&data));
      }
    }
    ::CloseHandle(instance_mutex);
    ::CoUninitialize();
    return 0;
  }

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

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CloseHandle(instance_mutex);
  ::CoUninitialize();
  return EXIT_SUCCESS;
}
