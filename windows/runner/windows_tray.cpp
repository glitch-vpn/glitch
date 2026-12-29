#include "windows_tray.h"

#include <shellapi.h>
#include <windowsx.h>

#include <flutter/method_result_functions.h>

#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <cwchar>
#include <filesystem>
#include <string_view>

#include "link_forwarding.h"
#include "resource.h"
#include "utils.h"
#include "win32_window.h"

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;

constexpr UINT kTrayCallback = WM_APP + 0x52;
constexpr UINT kTrayIcon = 1;
constexpr UINT kConnectionCommand = 1;
constexpr UINT kShowCommand = 2;
constexpr UINT kQuitCommand = 3;
constexpr UINT kStepCommand = 4;
constexpr wchar_t kRunKey[] = L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr wchar_t kPersonalizeKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize";
#ifdef GLITCH_DEBUG_DATA_FOLDER
constexpr wchar_t kSettingsKey[] = L"Software\\Glitch\\Debug";
#else
constexpr wchar_t kSettingsKey[] = L"Software\\Glitch";
#endif
// The Startup entry Task Manager shows. The name elsewhere is appName in
// lib/i18n, clientName in lib/core/client_name.dart, app_name in
// android/app/src/main/res/values/strings.xml, MyAppName in
// installer/inno/glitch_vpn.iss, kGlitchWindowTitle in win32_window.h,
// FileDescription and ProductName in Runner.rc, and CFBundleDisplayName and CFBundleName in
// ios/Runner/Info.plist.
#ifdef GLITCH_DEBUG_DATA_FOLDER
constexpr wchar_t kRunValue[] = L"GlitchDebug";
#else
constexpr wchar_t kRunValue[] = L"Glitch";
#endif
constexpr wchar_t kMinimizeValue[] = L"MinimizeToTrayOnClose";
constexpr wchar_t kNoticeValue[] = L"FirstTrayCloseNotified";
constexpr wchar_t kTraySettingsSection[] = L"Tray";

// The VPN stop in VpnService.stopForQuit can use up to three seconds. Leave
// time for the rest of Flutter's exit lifecycle before Windows ends the session.

// Each pair is for the Windows taskbar's dark and light modes.
constexpr std::array<std::array<int, 2>, 4> kTrayResources = {{
    {IDI_TRAY_DISCONNECTED_DARK, IDI_TRAY_DISCONNECTED_LIGHT},
    {IDI_TRAY_CONNECTING_DARK, IDI_TRAY_CONNECTING_LIGHT},
    {IDI_TRAY_CONNECTED_DARK, IDI_TRAY_CONNECTED_LIGHT},
    {IDI_TRAY_ERROR_DARK, IDI_TRAY_ERROR_LIGHT},
}};

DWORD ReadFlag(const wchar_t* key, const wchar_t* name, DWORD fallback) {
  DWORD value = 0;
  DWORD size = sizeof(value);
  return RegGetValueW(HKEY_CURRENT_USER, key, name, RRF_RT_REG_DWORD, nullptr,
                      &value, &size) == ERROR_SUCCESS
             ? value
             : fallback;
}

bool WriteSetting(const wchar_t* key, const wchar_t* name, DWORD type,
                  const void* value, DWORD size) {
  HKEY opened = nullptr;
  if (RegCreateKeyExW(HKEY_CURRENT_USER, key, 0, nullptr, 0, KEY_SET_VALUE,
                      nullptr, &opened, nullptr) != ERROR_SUCCESS) {
    return false;
  }
  const auto status = value
                          ? RegSetValueExW(opened, name, 0, type,
                                           static_cast<const BYTE*>(value), size)
                          : RegDeleteValueW(opened, name);
  RegCloseKey(opened);
  return status == ERROR_SUCCESS || (!value && status == ERROR_FILE_NOT_FOUND);
}

std::filesystem::path PortableTraySettingsFile() {
  const auto file = std::filesystem::path(PortableDataDirectory()) / L"tray.ini";
  return ExtendedLengthPath(file.wstring());
}

bool ReadTrayFlag(const wchar_t* name, bool fallback) {
  if (PortableDataDirectory().empty()) {
    return ReadFlag(kSettingsKey, name, fallback) != 0;
  }
  return GetPrivateProfileIntW(kTraySettingsSection, name, fallback,
                               PortableTraySettingsFile().c_str()) != 0;
}

bool WriteTrayFlag(const wchar_t* name, bool enabled) {
  if (PortableDataDirectory().empty()) {
    const DWORD value = enabled;
    return WriteSetting(kSettingsKey, name, REG_DWORD, &value, sizeof(value));
  }
  const auto file = PortableTraySettingsFile();
  std::error_code error;
  std::filesystem::create_directories(file.parent_path(), error);
  return !error && WritePrivateProfileStringW(
                       kTraySettingsSection, name, enabled ? L"1" : L"0",
                       file.c_str());
}

std::wstring SignInValueName() {
  if (PortableDataDirectory().empty()) return kRunValue;

  auto executable = ExecutablePath();
  CharLowerBuffW(executable.data(), static_cast<DWORD>(executable.size()));
  // FNV-1a over the path's UTF-16 code units keeps the name stable across builds.
  std::uint64_t hash = 14695981039346656037ULL;
  for (const wchar_t character : executable) {
    hash ^= static_cast<std::uint64_t>(character);
    hash *= 1099511628211ULL;
  }
  wchar_t suffix[17];
  swprintf_s(suffix, ARRAYSIZE(suffix), L"%016llx",
             static_cast<unsigned long long>(hash));
  return L"Glitch Portable " + std::wstring(suffix);
}

bool LaunchAtSignIn() {
  const auto executable = ExecutablePath();
  if (executable.empty()) return false;
  wchar_t command[kRunCommandLimit + 1] = {};
  DWORD size = sizeof(command);
  if (RegGetValueW(HKEY_CURRENT_USER, kRunKey, SignInValueName().c_str(),
                   RRF_RT_REG_SZ, nullptr, command, &size) != ERROR_SUCCESS ||
      !*command) {
    return false;
  }
  int count = 0;
  auto* arguments = CommandLineToArgvW(command, &count);
  if (!arguments) return false;
  const bool enabled = count == 2 &&
                       std::wstring_view(arguments[1]) == L"--tray" &&
                       SameExecutablePath(arguments[0], executable);
  LocalFree(arguments);
  return enabled;
}

std::wstring WideText(const EncodableMap& args, const char* key) {
  const auto found = args.find(EncodableValue(key));
  if (found == args.end()) return {};
  const auto* text = std::get_if<std::string>(&found->second);
  if (!text || text->empty()) return {};
  const int count = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS,
                                       text->data(), static_cast<int>(text->size()),
                                       nullptr, 0);
  if (!count) return {};
  std::wstring result(count, L'\0');
  MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, text->data(),
                      static_cast<int>(text->size()), result.data(), count);
  return result;
}

template <size_t capacity>
void CopyShellText(wchar_t (&target)[capacity], const std::wstring& text) {
  size_t count = std::min(capacity - 1, text.size());
  if (count < text.size()) {
    --count;
    // Keep a surrogate pair together when the Shell's buffer clips a name.
    if (count > 0 && IS_HIGH_SURROGATE(text[count - 1])) --count;
    std::copy_n(text.begin(), count, target);
    target[count++] = L'\u2026';
  } else {
    std::copy_n(text.begin(), count, target);
  }
  target[count] = L'\0';
}

std::wstring MenuLabel(const std::wstring& label) {
  std::wstring escaped;
  for (const wchar_t character : label) {
    if (character == L'&') escaped += L'&';
    escaped += character;
  }
  return escaped;
}

// Native popup dark mode is opt-in. The ordinal is SetPreferredAppMode from
// Windows 10 1903; earlier versions have a different function at that ordinal.
void UseSystemMenuTheme() {
  OSVERSIONINFOEXW version = {};
  version.dwOSVersionInfoSize = sizeof(version);
  version.dwBuildNumber = 18362;
  const auto mask = VerSetConditionMask(0, VER_BUILDNUMBER, VER_GREATER_EQUAL);
  if (!VerifyVersionInfoW(&version, VER_BUILDNUMBER, mask)) return;
  const auto theme = LoadLibraryExW(L"uxtheme.dll", nullptr,
                                    LOAD_LIBRARY_SEARCH_SYSTEM32);
  if (!theme) return;
  const auto address = GetProcAddress(theme, MAKEINTRESOURCEA(135));
  using SetPreferredAppMode = int(WINAPI*)(int);
  SetPreferredAppMode set_mode = nullptr;
  static_assert(sizeof(set_mode) == sizeof(address));
  std::memcpy(&set_mode, &address, sizeof(set_mode));
  if (set_mode) set_mode(1);  // AllowDark; Windows still chooses the theme.
  FreeLibrary(theme);
}

NOTIFYICONDATAW TrayData(HWND window) {
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = window;
  data.uID = kTrayIcon;
  return data;
}

}  // namespace

WindowsTray::WindowsTray(HWND window, flutter::BinaryMessenger* messenger)
    : window_(window),
      taskbar_created_(RegisterWindowMessageW(L"TaskbarCreated")),
      channel_(messenger, "io.github.glitchvpn/windows_tray",
               &flutter::StandardMethodCodec::GetInstance()) {
  UseSystemMenuTheme();
  ChangeWindowMessageFilterEx(window_, kTrayCallback, MSGFLT_ALLOW, nullptr);
  if (taskbar_created_) {
    ChangeWindowMessageFilterEx(window_, taskbar_created_, MSGFLT_ALLOW, nullptr);
  }
  channel_.SetMethodCallHandler(
      [this](const auto& call, auto result) { HandleCall(call, std::move(result)); });
}

WindowsTray::~WindowsTray() {
  channel_.SetMethodCallHandler(nullptr);
  auto data = TrayData(window_);
  if (registered_) Shell_NotifyIconW(NIM_DELETE, &data);
  if (icon_) DestroyIcon(icon_);
}

void WindowsTray::HandleCall(
    const flutter::MethodCall<EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {
  const auto& method = call.method_name();
  if (method == "listenForWindowClose") {
    handles_window_close_ = true;
    result->Success();
    return;
  }
  if (method == "finishQuit") {
    handles_window_close_ = false;
    if (PostMessageW(window_, WM_CLOSE, 0, 0)) {
      result->Success();
    } else {
      result->Error("WINDOW_CLOSE_FAILED");
    }
    return;
  }
  if (method == "readSettings") {
    result->Success(EncodableValue(EncodableMap{
        {EncodableValue("minimizeOnClose"),
         EncodableValue(ReadTrayFlag(kMinimizeValue, true))},
        {EncodableValue("launchAtSignIn"), EncodableValue(LaunchAtSignIn())},
        {EncodableValue("firstCloseNotified"),
         EncodableValue(ReadTrayFlag(kNoticeValue, false))},
    }));
    return;
  }
  if (method == "setMinimizeOnClose" || method == "setLaunchAtSignIn" ||
      method == "setFirstCloseNotified") {
    const auto* enabled = call.arguments() ? std::get_if<bool>(call.arguments())
                                           : nullptr;
    if (!enabled) {
      result->Error("INVALID_TRAY_SETTINGS");
      return;
    }
    bool written = false;
    if (method == "setLaunchAtSignIn") {
      const auto command = SignInCommand(ExecutablePath(), L"--tray");
      written = !*enabled || !command.empty();
      if (written) {
        written = WriteSetting(kRunKey, SignInValueName().c_str(), REG_SZ,
                               *enabled ? command.c_str() : nullptr,
                               static_cast<DWORD>((command.size() + 1) *
                                                  sizeof(wchar_t)));
      }
    } else {
      written = WriteTrayFlag(
          method == "setMinimizeOnClose" ? kMinimizeValue : kNoticeValue,
          *enabled);
    }
    if (written) {
      result->Success();
    } else {
      result->Error("TRAY_SETTINGS_WRITE_FAILED");
    }
    return;
  }
  const auto* args = call.arguments() ? std::get_if<EncodableMap>(call.arguments())
                                      : nullptr;
  if (method == "update") {
    if (!args) {
      result->Error("INVALID_TRAY_STATE");
      return;
    }
    const auto state = WideText(*args, "icon");
    if (state == L"disconnected") icon_state_ = 0;
    else if (state == L"connecting") icon_state_ = 1;
    else if (state == L"connected") icon_state_ = 2;
    else if (state == L"error") icon_state_ = 3;
    else {
      result->Error("INVALID_TRAY_STATE");
      return;
    }
    tooltip_ = WideText(*args, "tooltip");
    status_ = MenuLabel(WideText(*args, "status"));
    kill_switch_holds_ = MenuLabel(WideText(*args, "killSwitchHolds"));
    server_line_ = MenuLabel(WideText(*args, "serverLine"));
    cause_ = MenuLabel(WideText(*args, "cause"));
    step_label_ = MenuLabel(WideText(*args, "stepLabel"));
    const auto step = args->find(EncodableValue("step"));
    step_ = step == args->end() ? EncodableValue() : step->second;
    action_label_ = MenuLabel(WideText(*args, "action"));
    show_label_ = MenuLabel(WideText(*args, "showWindow"));
    quit_label_ = MenuLabel(WideText(*args, "quit"));
    const auto enabled = args->find(EncodableValue("actionEnabled"));
    action_enabled_ = enabled != args->end() &&
                      enabled->second == EncodableValue(true);
    const auto disconnects = args->find(EncodableValue("actionDisconnects"));
    action_disconnects_ = disconnects != args->end() &&
                          disconnects->second == EncodableValue(true);
    result->Success(EncodableValue(UpdateIcon()));
  } else if (method == "dismissTunnelNotice") {
    if (tunnel_notice_) {
      auto data = TrayData(window_);
      data.uFlags = NIF_INFO;
      Shell_NotifyIconW(NIM_MODIFY, &data);
      tunnel_notice_ = false;
    }
    result->Success();
  } else if (method == "showNotice" && args) {
    auto data = TrayData(window_);
    data.uFlags = NIF_INFO;
    // Explorer can refuse a custom balloon icon even with a registered tray icon.
    data.dwInfoFlags = NIIF_INFO;
    CopyShellText(data.szInfoTitle, WideText(*args, "title"));
    CopyShellText(data.szInfo, WideText(*args, "body"));
    const bool shown = Shell_NotifyIconW(NIM_MODIFY, &data) != FALSE;
    // A refused notice leaves the one still up with its own press.
    if (shown) {
      tunnel_notice_ = args->count(EncodableValue("tunnelGone")) != 0;
      const auto connects = args->find(EncodableValue("connects"));
      notice_connects_ = connects != args->end() &&
                         connects->second == EncodableValue(true);
    }
    result->Success(EncodableValue(shown));
  } else {
    result->NotImplemented();
  }
}

bool WindowsTray::UpdateIcon() {
  if (tooltip_.empty()) return false;
  const bool light = ReadFlag(kPersonalizeKey, L"SystemUsesLightTheme", 1) != 0;
  const HWND taskbar = FindWindowW(L"Shell_TrayWnd", nullptr);
  const UINT taskbar_dpi = taskbar ? GetDpiForWindow(taskbar) : 0;
  const UINT dpi = taskbar_dpi ? taskbar_dpi : GetDpiForSystem();
  const int size = GetSystemMetricsForDpi(SM_CXSMICON, dpi);
  const int resource = kTrayResources[icon_state_][light ? 1 : 0];
  const auto icon = static_cast<HICON>(LoadImageW(
      GetModuleHandleW(nullptr), MAKEINTRESOURCEW(resource), IMAGE_ICON, size,
      size, 0));
  if (!icon) return false;

  auto data = TrayData(window_);
  data.uFlags = NIF_ICON | NIF_TIP | NIF_MESSAGE | NIF_SHOWTIP;
  data.uCallbackMessage = kTrayCallback;
  data.hIcon = icon;
  CopyShellText(data.szTip, tooltip_);
  if (!registered_ || !Shell_NotifyIconW(NIM_MODIFY, &data)) {
    registered_ = Shell_NotifyIconW(NIM_ADD, &data) != FALSE;
    if (registered_) {
      data.uVersion = NOTIFYICON_VERSION_4;
      Shell_NotifyIconW(NIM_SETVERSION, &data);
    }
  }
  if (icon_) DestroyIcon(icon_);
  icon_ = icon;
  return registered_;
}

bool WindowsTray::HandleMessage(UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == WM_CLOSE && handles_window_close_) {
    channel_.InvokeMethod("windowClose", nullptr);
    return true;
  }
  if (taskbar_created_ && message == taskbar_created_) {
    registered_ = false;
    UpdateIcon();
    return true;
  }
  if (message == WM_SETTINGCHANGE || message == WM_DISPLAYCHANGE ||
      message == WM_THEMECHANGED) {
    UpdateIcon();
  }
  if (message != kTrayCallback || HIWORD(lparam) != kTrayIcon) return false;
  switch (LOWORD(lparam)) {
    case NIN_BALLOONUSERCLICK:
      if (notice_connects_) {
        notice_connects_ = false;
        channel_.InvokeMethod("noticeConnect", nullptr);
        break;
      }
      SendMessageW(window_, kGlitchVpnRestoreMessage, 0, 0);
      channel_.InvokeMethod("noticeOpened", nullptr);
      break;
    case NIN_SELECT:
    case NIN_KEYSELECT:
      SendMessageW(window_, kGlitchVpnRestoreMessage, 0, 0);
      break;
    case WM_CONTEXTMENU:
      OpenMenu({GET_X_LPARAM(wparam), GET_Y_LPARAM(wparam)});
      break;
  }
  return true;
}

void WindowsTray::PrepareForEndSession(ULONGLONG deadline) {
  const std::weak_ptr<bool> lifetime = lifetime_;
  const auto completed = std::make_shared<bool>(false);
  const auto finish = [completed](const auto&...) { *completed = true; };
  channel_.InvokeMethod(
      "endSession", nullptr,
      std::make_unique<flutter::MethodResultFunctions<EncodableValue>>(
          finish, finish, finish));

  // Flutter delivers platform-channel replies on this window thread.
  while (!*completed && !lifetime.expired()) {
    const auto now = GetTickCount64();
    if (now >= deadline) break;
    MSG message;
    if (PeekMessageW(&message, nullptr, 0, 0, PM_REMOVE)) {
      if (message.message == WM_QUIT) {
        PostQuitMessage(static_cast<int>(message.wParam));
        break;
      }
      TranslateMessage(&message);
      DispatchMessageW(&message);
    } else {
      MsgWaitForMultipleObjectsEx(0, nullptr, static_cast<DWORD>(deadline - now),
                                  QS_ALLINPUT, MWMO_INPUTAVAILABLE);
    }
  }
}

void WindowsTray::OpenMenu(POINT position) {
  const HMENU menu = CreatePopupMenu();
  if (!menu) return;
  // The failure can change while the menu is open, so a press answers for what the menu said.
  const bool disconnects = action_disconnects_;
  const EncodableValue step = step_;
  AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, status_.c_str());
  if (!cause_.empty()) {
    AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, cause_.c_str());
  }
  if (!server_line_.empty()) {
    AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, server_line_.c_str());
  }
  if (!kill_switch_holds_.empty()) {
    AppendMenuW(menu, MF_STRING | MF_GRAYED, 0, kill_switch_holds_.c_str());
  }
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  if (!step_label_.empty()) {
    AppendMenuW(menu, MF_STRING, kStepCommand, step_label_.c_str());
  }
  AppendMenuW(menu, MF_STRING | (action_enabled_ ? MF_ENABLED : MF_GRAYED),
              kConnectionCommand, action_label_.c_str());
  AppendMenuW(menu, MF_STRING, kShowCommand, show_label_.c_str());
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, kQuitCommand, quit_label_.c_str());
  if (position.x == -1 && position.y == -1) GetCursorPos(&position);
  const HWND window = window_;
  const std::weak_ptr<bool> lifetime = lifetime_;
  SetForegroundWindow(window);
  const auto command = TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON | TPM_BOTTOMALIGN |
                (GetSystemMetrics(SM_MENUDROPALIGNMENT) ? TPM_RIGHTALIGN
                                                       : TPM_LEFTALIGN),
      position.x, position.y, 0, window, nullptr);
  DestroyMenu(menu);
  // The popup runs a nested message loop; destroying the window destroys us.
  if (lifetime.expired()) return;
  PostMessageW(window, WM_NULL, 0, 0);
  if (command == kShowCommand) {
    SendMessageW(window, kGlitchVpnRestoreMessage, 0, 0);
  } else if (command == kStepCommand) {
    SendMessageW(window, kGlitchVpnRestoreMessage, 0, 0);
    channel_.InvokeMethod("step", std::make_unique<EncodableValue>(step));
  } else if (command == kConnectionCommand) {
    channel_.InvokeMethod(disconnects ? "disconnect" : "connect", nullptr);
  } else if (command == kQuitCommand) {
    channel_.InvokeMethod("quit", nullptr);
  } else {
    auto data = TrayData(window);
    Shell_NotifyIconW(NIM_SETFOCUS, &data);
  }
}
