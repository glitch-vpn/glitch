#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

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

  HANDLE instance_mutex =
      ::CreateMutexW(nullptr, FALSE, L"Global\\GlitchDesktopInstance");
  if (!instance_mutex) {
    ::CoUninitialize();
    return EXIT_FAILURE;
  }
  const DWORD mutex_error = ::GetLastError();
  if (mutex_error == ERROR_ALREADY_EXISTS) {
    HWND existing_window = ::FindWindowW(kFlutterWindowClassName, nullptr);
    if (!existing_window) {
      existing_window = ::FindWindowW(nullptr, kGlitchWindowTitle);
    }
    if (existing_window) {
      ::PostMessageW(existing_window, kGlitchVpnRestoreMessage, 0, 0);
      const std::string link = FirstLinkArgument(GetCommandLineArguments());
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

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  window.SetInitialLink(FirstLinkArgument(GetCommandLineArguments()));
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
