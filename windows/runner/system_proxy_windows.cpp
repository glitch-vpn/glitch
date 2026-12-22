// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// First: it brings winsock2.h, which has to come before windows.h.
#include "port_listeners.h"

#include "system_proxy_windows.h"

#include <exdisp.h>
#include <ras.h>
#include <raserror.h>
#include <sddl.h>
#include <servprov.h>
#include <shldisp.h>
#include <shlguid.h>
#include <shlobj.h>
#include <wininet.h>
#include <wrl/client.h>

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <future>
#include <thread>

#include "proxy_thread.h"
#include "utils.h"

namespace {

// Each is the only argument of its process. installer/inno/glitch_vpn.iss runs
// kRestoreSwitch and recognises all four by SYSTEM_PROXY_SWITCH_PATTERN.
// Followed by the process to wait for, `<id>:<start>`.
constexpr char kWatchSwitch[] = "--watch-system-proxy=";
constexpr char kRestoreSwitch[] = "--restore-system-proxy";
constexpr char kRestoreAtSignInSwitch[] = "--restore-system-proxy-at-sign-in";
// Followed by the process the sign-in entry ran, `<id>:<start>`.
constexpr char kKeepSignInEntrySwitch[] = "--keep-system-proxy-sign-in=";

// One key for every copy and build, unlike the app's other settings: each of them
// has to find the record another left. Also in installer/inno/glitch_vpn.iss.
constexpr wchar_t kSavedProxyKey[] = L"Software\\Glitch\\SystemProxy";
constexpr wchar_t kSavedProxyValue[] = L"Saved";

// Windows keeps the account's proxy in it and in its key Connections. Other
// programs write either.
constexpr wchar_t kInternetSettingsKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings";

// Volatile, made before the record: Windows drops it when the account's registry
// unloads at the end of its last session, and when Windows stops.
constexpr wchar_t kThisSignInKey[] = L"Software\\Glitch\\SystemProxy\\ThisSignIn";

constexpr wchar_t kRunOnceKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce";
// Windows deletes the value as it runs the command, whatever comes of it: the
// leading mark does not keep it until the command ends.
constexpr wchar_t kRunOnceValue[] = L"!GlitchSystemProxy";

// With the account's SID after it: the record is the account's, in every session.
constexpr wchar_t kTurnMutexPrefix[] = L"Global\\GlitchSystemProxy-";
constexpr DWORD kTurnMilliseconds = 5000;
// Once the Windows session ends: its deadline is
// kEndSessionMilliseconds in flutter_window.cpp.
constexpr DWORD kTurnMillisecondsAtSessionEnd = 500;
constexpr DWORD kRetryMilliseconds = 250;
constexpr DWORD kLookAgainMilliseconds = 3000;
constexpr DWORD kDesktopShellMilliseconds = 5000;
constexpr DWORD kDesktopShellCheckMilliseconds = 50;
constexpr DWORD kSentMessageMilliseconds = 20;

// A watcher ends after the app at a sign-out: Windows goes from the highest
// level down, and an app's own is 0x280.
constexpr DWORD kWatcherShutdownLevel = 0x100;

std::wstring WideFromAscii(const char* text) {
  return std::wstring(text, text + std::strlen(text));
}

DWORD LastError() {
  const DWORD error = ::GetLastError();
  return error ? error : ERROR_GEN_FAILURE;
}

DWORD SetRegistryValue(HKEY root, const wchar_t* key, const wchar_t* name,
                       DWORD type, const void* data, size_t size) {
  return ::RegSetKeyValueW(root, key, name, type, data, static_cast<DWORD>(size));
}

DWORD SetRegistryText(HKEY root, const wchar_t* key, const wchar_t* name,
                      const std::wstring& text) {
  return SetRegistryValue(root, key, name, REG_SZ, text.c_str(),
                          (text.size() + 1) * sizeof(wchar_t));
}

DWORD DeleteRegistryValue(HKEY root, const wchar_t* key, const wchar_t* name) {
  const DWORD error = ::RegDeleteKeyValueW(root, key, name);
  return error == ERROR_FILE_NOT_FOUND ? ERROR_SUCCESS : error;
}

DWORD ReadRegistryValue(HKEY root, const wchar_t* key, const wchar_t* name,
                        DWORD type_flag, std::vector<BYTE>* data) {
  DWORD size = 0;
  DWORD error = ::RegGetValueW(root, key, name, type_flag, nullptr, nullptr, &size);
  while (!error) {
    data->resize(size);
    error = ::RegGetValueW(root, key, name, type_flag, nullptr, data->data(), &size);
    if (!error) {
      data->resize(size);
      return ERROR_SUCCESS;
    }
    if (error == ERROR_MORE_DATA) error = ERROR_SUCCESS;
  }
  return error;
}

// Starts this executable through the Explorer that owns the desktop, which is
// then its parent: Task Manager ends an app together with its own children of the
// same executable.
HRESULT StartThroughDesktopShell(const std::wstring& executable,
                                 const std::wstring& arguments) {
  using Microsoft::WRL::ComPtr;
  ComPtr<IShellWindows> windows;
  HRESULT error = ::CoCreateInstance(CLSID_ShellWindows, nullptr, CLSCTX_LOCAL_SERVER,
                                     IID_PPV_ARGS(&windows));
  if (FAILED(error)) return error;
  VARIANT desktop_location = {};
  desktop_location.vt = VT_I4;
  desktop_location.lVal = CSIDL_DESKTOP;
  VARIANT no_root = {};
  long window = 0;
  ComPtr<IDispatch> desktop;
  // S_FALSE, with nothing found, when the session has no desktop shell.
  error = windows->FindWindowSW(&desktop_location, &no_root, SWC_DESKTOP, &window,
                                SWFO_NEEDDISPATCH, &desktop);
  if (FAILED(error)) return error;
  if (!desktop) return HRESULT_FROM_WIN32(ERROR_NOT_FOUND);

  ComPtr<IServiceProvider> services;
  ComPtr<IShellBrowser> browser;
  ComPtr<IShellView> view;
  ComPtr<IDispatch> background;
  ComPtr<IShellFolderViewDual> folder;
  ComPtr<IDispatch> application;
  ComPtr<IShellDispatch2> shell;
  // An answer can be a success with nothing in it.
  if (FAILED(error = desktop.As(&services)) ||
      FAILED(error = services->QueryService(SID_STopLevelBrowser,
                                            IID_PPV_ARGS(&browser))) ||
      FAILED(error = browser ? browser->QueryActiveShellView(&view) : E_POINTER) ||
      FAILED(error = view ? view->GetItemObject(SVGIO_BACKGROUND,
                                                IID_PPV_ARGS(&background))
                          : E_POINTER) ||
      FAILED(error = background ? background.As(&folder) : E_POINTER) ||
      FAILED(error = folder->get_Application(&application)) ||
      FAILED(error = application ? application.As(&shell) : E_POINTER)) {
    return error;
  }

  const auto text = [](const std::wstring& value) {
    VARIANT variant = {};
    variant.vt = VT_BSTR;
    variant.bstrVal = ::SysAllocString(value.c_str());
    return variant;
  };
  const BSTR file = ::SysAllocString(executable.c_str());
  VARIANT parameters = text(arguments);
  VARIANT folder_path =
      text(std::filesystem::path(executable).parent_path().wstring());
  VARIANT operation = text(L"open");
  VARIANT show = {};
  show.vt = VT_I4;
  show.lVal = SW_HIDE;
  error = file && parameters.bstrVal && folder_path.bstrVal && operation.bstrVal
              ? shell->ShellExecute(file, parameters, folder_path, operation, show)
              : E_OUTOFMEMORY;
  ::SysFreeString(file);
  for (VARIANT* variant : {&parameters, &folder_path, &operation}) {
    ::VariantClear(variant);
  }
  return error;
}

// |unset| when the policy is not there; nullopt when it cannot be read.
std::optional<DWORD> PolicyNumber(HKEY root, const wchar_t* key, const wchar_t* name,
                                  DWORD unset) {
  DWORD value = 0;
  DWORD size = sizeof(value);
  const DWORD error =
      ::RegGetValueW(root, key, name, RRF_RT_REG_DWORD, nullptr, &value, &size);
  if (error == ERROR_FILE_NOT_FOUND || error == ERROR_PATH_NOT_FOUND) return unset;
  if (error) return std::nullopt;
  return value;
}

// The listeners of |family|; nullopt when Windows cannot say.
template <typename Table>
std::optional<std::vector<BYTE>> ListenersOf(ULONG family) {
  DWORD size = sizeof(Table);
  std::vector<BYTE> data;
  DWORD error = ERROR_INSUFFICIENT_BUFFER;
  for (int attempt = 0; attempt < 5 && error == ERROR_INSUFFICIENT_BUFFER; ++attempt) {
    data.resize(size);
    error = ::GetExtendedTcpTable(data.data(), &size, FALSE, family,
                                  TCP_TABLE_OWNER_PID_LISTENER, 0);
  }
  if (error) return std::nullopt;
  return data;
}

template <typename Table>
bool AnyAnswersAt(const std::vector<BYTE>& data, int port) {
  const auto* table = reinterpret_cast<const Table*>(data.data());
  return std::any_of(table->table, table->table + table->dwNumEntries,
                     [port](const auto& row) { return AnswersAtLoopback(row, port); });
}

// The settings of the account this process runs as.
class WinInetProxySettings : public ProxySettings {
 public:
  DWORD Read(const std::wstring& connection, ProxySetting* setting) override {
    INTERNET_PER_CONN_OPTIONW options[4] = {};
    // INTERNET_PER_CONN_FLAGS leaves automatic detection out once it has found
    // nothing on this network, though the person has it on.
    options[0].dwOption = INTERNET_PER_CONN_FLAGS_UI;
    options[1].dwOption = INTERNET_PER_CONN_PROXY_SERVER;
    options[2].dwOption = INTERNET_PER_CONN_PROXY_BYPASS;
    options[3].dwOption = INTERNET_PER_CONN_AUTOCONFIG_URL;
    auto list = ListOf(connection, options);
    DWORD size = sizeof(list);
    if (!::InternetQueryOptionW(nullptr, INTERNET_OPTION_PER_CONNECTION_OPTION,
                                &list, &size)) {
      return LastError();
    }
    setting->flags = options[0].Value.dwValue;
    setting->server = TakeText(options[1]);
    setting->exceptions = TakeText(options[2]);
    setting->script = TakeText(options[3]);
    return ERROR_SUCCESS;
  }

  DWORD Write(const std::wstring& connection, const ProxySetting& setting) override {
    INTERNET_PER_CONN_OPTIONW options[4] = {};
    options[0].dwOption = INTERNET_PER_CONN_FLAGS;
    options[0].Value.dwValue = setting.flags;
    options[1].dwOption = INTERNET_PER_CONN_PROXY_SERVER;
    options[1].Value.pszValue = const_cast<wchar_t*>(setting.server.c_str());
    options[2].dwOption = INTERNET_PER_CONN_PROXY_BYPASS;
    options[2].Value.pszValue = const_cast<wchar_t*>(setting.exceptions.c_str());
    options[3].dwOption = INTERNET_PER_CONN_AUTOCONFIG_URL;
    options[3].Value.pszValue = const_cast<wchar_t*>(setting.script.c_str());
    auto list = ListOf(connection, options);
    return ::InternetSetOptionW(nullptr, INTERNET_OPTION_PER_CONNECTION_OPTION,
                                &list, sizeof(list))
               ? ERROR_SUCCESS
               : LastError();
  }

  void Announce() override {
    for (const DWORD option :
         {INTERNET_OPTION_PROXY_SETTINGS_CHANGED, INTERNET_OPTION_SETTINGS_CHANGED,
          INTERNET_OPTION_REFRESH}) {
      ::InternetSetOptionW(nullptr, option, nullptr, 0);
    }
  }

 private:
  template <DWORD count>
  static INTERNET_PER_CONN_OPTION_LISTW ListOf(
      const std::wstring& connection, INTERNET_PER_CONN_OPTIONW (&options)[count]) {
    INTERNET_PER_CONN_OPTION_LISTW list = {};
    list.dwSize = sizeof(list);
    list.pszConnection =
        connection.empty() ? nullptr : const_cast<wchar_t*>(connection.c_str());
    list.dwOptionCount = count;
    list.pOptions = options;
    return list;
  }

  static std::wstring TakeText(const INTERNET_PER_CONN_OPTIONW& option) {
    if (!option.Value.pszValue) return {};
    std::wstring text = option.Value.pszValue;
    ::GlobalFree(option.Value.pszValue);
    return text;
  }
};

class RegistrySavedProxyStore : public SavedProxyStore {
 public:
  DWORD Read(std::optional<SavedProxy>* saved) override {
    saved->reset();
    std::vector<BYTE> data;
    const DWORD error = ReadRegistryValue(HKEY_CURRENT_USER, kSavedProxyKey,
                                          kSavedProxyValue, RRF_RT_REG_MULTI_SZ, &data);
    if (error == ERROR_FILE_NOT_FOUND || error == ERROR_PATH_NOT_FOUND) {
      return ERROR_SUCCESS;
    }
    // A value that is not a list of lines is a damaged record.
    if (error && error != ERROR_UNSUPPORTED_TYPE && error != ERROR_INVALID_DATA) {
      return error;
    }
    if (error) data.clear();
    std::vector<std::wstring> lines;
    std::wstring line;
    const auto* text = reinterpret_cast<const wchar_t*>(data.data());
    for (size_t i = 0; i < data.size() / sizeof(wchar_t); ++i) {
      if (text[i]) {
        line += text[i];
      } else if (!line.empty()) {
        lines.push_back(std::move(line));
        line.clear();
      }
    }
    *saved = SavedProxyFromLines(lines);
    return ERROR_SUCCESS;
  }

  DWORD Write(const SavedProxy& saved) override {
    std::wstring text;
    for (const auto& line : LinesFromSavedProxy(saved)) {
      text += line;
      text += L'\0';
    }
    // The record's own key first: keys made on the way to a volatile one could be
    // volatile with it.
    DWORD error = CreateRegistryKey(kSavedProxyKey, REG_OPTION_NON_VOLATILE);
    if (!error) error = CreateRegistryKey(kThisSignInKey, REG_OPTION_VOLATILE);
    if (!error) {
      error = SetRegistryValue(HKEY_CURRENT_USER, kSavedProxyKey, kSavedProxyValue,
                               REG_MULTI_SZ, text.c_str(),
                               (text.size() + 1) * sizeof(wchar_t));
    }
    if (error) {
      Forget();
      return error;
    }
    return WriteSignInEntry(ExecutablePath(), SignInRestore::kFirst);
  }

  void Forget() override {
    // An error is ignored: with the setting put back, a restore of a leftover
    // record changes nothing.
    DeleteRegistryValue(HKEY_CURRENT_USER, kSavedProxyKey, kSavedProxyValue);
    // Windows deletes no key that has another under it.
    ::RegDeleteKeyW(HKEY_CURRENT_USER, kThisSignInKey);
    ::RegDeleteKeyW(HKEY_CURRENT_USER, kSavedProxyKey);
    DeleteRegistryValue(HKEY_CURRENT_USER, kRunOnceKey, kRunOnceValue);
  }

  bool IsOfThisSignIn() override {
    HKEY key = nullptr;
    const DWORD error =
        ::RegOpenKeyExW(HKEY_CURRENT_USER, kThisSignInKey, 0, KEY_READ, &key);
    if (!error) ::RegCloseKey(key);
    return error != ERROR_FILE_NOT_FOUND && error != ERROR_PATH_NOT_FOUND;
  }

  bool HasSignInEntry() override {
    return ::RegGetValueW(HKEY_CURRENT_USER, kRunOnceKey, kRunOnceValue, RRF_RT_ANY,
                          nullptr, nullptr, nullptr) == ERROR_SUCCESS;
  }

  DWORD WriteSignInEntry(const std::wstring& executable,
                         SignInRestore restore) override {
    const auto command = SignInCommand(
        executable, WideFromAscii(restore == SignInRestore::kFirst
                                      ? kRestoreAtSignInSwitch
                                      : kRestoreSwitch));
    if (command.empty()) return ERROR_FILENAME_EXCED_RANGE;
    const DWORD error =
        SetRegistryText(HKEY_CURRENT_USER, kRunOnceKey, kRunOnceValue, command);
    // Windows writes the registry to the disk seconds later, and a power cut in
    // between would lose the entry and the record.
    return error ? error : Flush();
  }

 private:
  static DWORD CreateRegistryKey(const wchar_t* path, DWORD options) {
    HKEY key = nullptr;
    const DWORD error = ::RegCreateKeyExW(HKEY_CURRENT_USER, path, 0, nullptr, options,
                                          KEY_READ, nullptr, &key, nullptr);
    if (!error) ::RegCloseKey(key);
    return error;
  }

  // The whole of the account's registry, RunOnce included.
  DWORD Flush() {
    HKEY key = nullptr;
    DWORD error = ::RegOpenKeyExW(HKEY_CURRENT_USER, kSavedProxyKey, 0, KEY_READ, &key);
    if (error) return error;
    error = ::RegFlushKey(key);
    ::RegCloseKey(key);
    return error;
  }
};

// The process's start, or 0 when Windows does not say.
std::uint64_t StartOf(HANDLE process) {
  FILETIME created, exited, kernel, user;
  if (!::GetProcessTimes(process, &created, &exited, &kernel, &user)) return 0;
  return (static_cast<std::uint64_t>(created.dwHighDateTime) << 32) |
         created.dwLowDateTime;
}

std::wstring ArgumentOf(const ProcessIdentity& process) {
  return std::to_wstring(process.id) + L":" + std::to_wstring(process.started);
}

// |handle| is open only when the process runs. Nothing but Windows' own word that the
// process ended, or that its id is another's, counts as an end.
ProcessState OpenProcessOf(const ProcessIdentity& process, HANDLE* handle) {
  *handle = ::OpenProcess(SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, FALSE,
                          process.id);
  if (!*handle) {
    // No process has the id.
    return ::GetLastError() == ERROR_INVALID_PARAMETER ? ProcessState::kEnded
                                                       : ProcessState::kUnknown;
  }
  auto state = ProcessState::kUnknown;
  const auto started = StartOf(*handle);
  if (started && process.started) {
    if (started != process.started) {
      state = ProcessState::kEnded;
    } else {
      // One that ended can still be opened while anyone holds a handle to it.
      const DWORD wait = ::WaitForSingleObject(*handle, 0);
      if (wait == WAIT_TIMEOUT) return ProcessState::kRunning;
      if (wait == WAIT_OBJECT_0) state = ProcessState::kEnded;
    }
  }
  ::CloseHandle(*handle);
  *handle = nullptr;
  return state;
}

std::vector<BYTE> AccountOf(HANDLE process) {
  HANDLE token = nullptr;
  if (!::OpenProcessToken(process, TOKEN_QUERY, &token)) return {};
  DWORD size = 0;
  ::GetTokenInformation(token, TokenUser, nullptr, 0, &size);
  std::vector<BYTE> user(size);
  if (!::GetTokenInformation(token, TokenUser, user.data(), size, &size)) user.clear();
  ::CloseHandle(token);
  return user;
}

PSID SidOf(std::vector<BYTE>& account) {
  return reinterpret_cast<TOKEN_USER*>(account.data())->User.Sid;
}

class WindowsProxyHost : public ProxyHost {
 public:
  std::optional<std::vector<std::wstring>> DialUpConnections() override {
    std::vector<RASENTRYNAMEW> entries(1);
    DWORD count = 0;
    DWORD error = ERROR_BUFFER_TOO_SMALL;
    for (int attempt = 0; attempt < 3 && error == ERROR_BUFFER_TOO_SMALL; ++attempt) {
      for (auto& entry : entries) entry.dwSize = sizeof(entry);
      DWORD size = static_cast<DWORD>(entries.size() * sizeof(entries[0]));
      error = ::RasEnumEntriesW(nullptr, nullptr, entries.data(), &size, &count);
      if (error == ERROR_BUFFER_TOO_SMALL) {
        entries.resize(size / sizeof(entries[0]) + 1);
      }
    }
    if (error) return std::nullopt;
    std::vector<std::wstring> names;
    for (DWORD i = 0; i < count; ++i) names.push_back(entries[i].szEntryName);
    // One name can stand in the account's phonebook and in everybody's. An empty
    // one would name the default connection.
    std::sort(names.begin(), names.end());
    names.erase(std::unique(names.begin(), names.end()), names.end());
    names.erase(std::remove(names.begin(), names.end(), std::wstring()), names.end());
    return names;
  }

  bool RunsInAnotherAccount() override {
    DWORD shell_id = 0;
    const HWND shell = ::GetShellWindow();
    if (shell) ::GetWindowThreadProcessId(shell, &shell_id);
    // With no desktop shell there is nobody else whose setting would be missed.
    if (!shell_id) return false;
    const HANDLE shell_process =
        ::OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, shell_id);
    if (!shell_process) return true;
    auto desktop = AccountOf(shell_process);
    ::CloseHandle(shell_process);
    auto own = AccountOf(::GetCurrentProcess());
    return desktop.empty() || own.empty() || !::EqualSid(SidOf(desktop), SidOf(own));
  }

  bool PolicyForbids() override {
    if (SettingsArePerMachine()) return true;
    // «Prevent changing proxy settings», and the same for the script and
    // automatic detection, which a point turns off, and «Disable changing
    // connection settings».
    constexpr wchar_t kControlPanelPolicy[] =
        L"Software\\Policies\\Microsoft\\Internet Explorer\\Control Panel";
    for (const HKEY root : {HKEY_LOCAL_MACHINE, HKEY_CURRENT_USER}) {
      for (const wchar_t* name : {L"Proxy", L"Autoconfig", L"Connection Settings"}) {
        if (PolicyNumber(root, kControlPanelPolicy, name, 0).value_or(1) != 0) {
          return true;
        }
      }
    }
    return false;
  }

  bool SettingsArePerMachine() override {
    return PolicyNumber(HKEY_LOCAL_MACHINE,
                        L"Software\\Policies\\Microsoft\\Windows\\CurrentVersion\\"
                        L"Internet Settings",
                        L"ProxySettingsPerUser", 1)
               .value_or(0) == 0;
  }

  bool PortIsServed(int port) override {
    const auto v4 = ListenersOf<MIB_TCPTABLE_OWNER_PID>(AF_INET);
    const auto v6 = ListenersOf<MIB_TCP6TABLE_OWNER_PID>(AF_INET6);
    return !v4 || !v6 || AnyAnswersAt<MIB_TCPTABLE_OWNER_PID>(*v4, port) ||
           AnyAnswersAt<MIB_TCP6TABLE_OWNER_PID>(*v6, port);
  }

  ProcessIdentity Self() override {
    return {::GetCurrentProcessId(), StartOf(::GetCurrentProcess())};
  }

  ProcessState StateOf(const ProcessIdentity& process) override {
    HANDLE handle = nullptr;
    const auto state = OpenProcessOf(process, &handle);
    if (handle) ::CloseHandle(handle);
    return state;
  }

  std::wstring ExecutableOf(const ProcessIdentity& process) override {
    HANDLE handle = nullptr;
    if (OpenProcessOf(process, &handle) != ProcessState::kRunning) return {};
    constexpr DWORD kLongestPath = 32768;
    std::wstring path(kLongestPath, L'\0');
    DWORD length = kLongestPath;
    if (!::QueryFullProcessImageNameW(handle, 0, path.data(), &length)) length = 0;
    ::CloseHandle(handle);
    path.resize(length);
    return path;
  }

  DWORD StartWatcher() override {
    if (watcher_started_) return ERROR_SUCCESS;
    // An Explorer that hangs is asked once: its late answer still counts.
    if (!explorer_answer_.valid()) {
      auto executable = ExecutablePath();
      if (executable.size() >= MAX_PATH) executable = ShortExecutablePath(executable);
      if (executable.empty()) return ERROR_FILENAME_EXCED_RANGE;
      std::promise<HRESULT> answer;
      explorer_answer_ = answer.get_future();
      std::thread([executable,
                   arguments = WideFromAscii(kWatchSwitch) + ArgumentOf(Self()),
                   answer = std::move(answer)]() mutable {
        HRESULT result = ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
        if (SUCCEEDED(result)) {
          result = StartThroughDesktopShell(executable, arguments);
          ::CoUninitialize();
        }
        answer.set_value(result);
      }).detach();
    }
    const ULONGLONG deadline = ::GetTickCount64() + kDesktopShellMilliseconds;
    while (explorer_answer_.wait_for(std::chrono::milliseconds(
               kDesktopShellCheckMilliseconds)) != std::future_status::ready) {
      if (SessionEnds()) return ERROR_SHUTDOWN_IN_PROGRESS;
      if (::GetTickCount64() >= deadline) return ERROR_TIMEOUT;
    }
    const HRESULT result = explorer_answer_.get();
    if (FAILED(result)) {
      return HRESULT_FACILITY(result) == FACILITY_WIN32
                 ? static_cast<DWORD>(HRESULT_CODE(result))
                 : static_cast<DWORD>(result);
    }
    watcher_started_ = true;
    return ERROR_SUCCESS;
  }

  void StartSignInEntryKeeper() override {
    const auto executable = ExecutablePath();
    const auto command = L"\"" + executable + L"\" " +
                         WideFromAscii(kKeepSignInEntrySwitch) + ArgumentOf(Self());
    STARTUPINFOW startup = {};
    startup.cb = sizeof(startup);
    // Without it the pointer shows an app starting.
    startup.dwFlags = STARTF_FORCEOFFFEEDBACK;
    PROCESS_INFORMATION process = {};
    const auto start = [&](DWORD flags) {
      // Windows may write into the command line.
      auto arguments = command;
      return ::CreateProcessW(ExtendedLengthPath(executable).c_str(), arguments.data(),
                              nullptr, nullptr, FALSE, flags, nullptr, nullptr,
                              &startup, &process);
    };
    // A job Explorer ran the entry in may end with it, and may also refuse to let
    // go.
    if (!start(CREATE_BREAKAWAY_FROM_JOB) && !start(0)) return;
    ::CloseHandle(process.hThread);
    ::CloseHandle(process.hProcess);
  }

  bool WaitForEnd(const ProcessIdentity& process) override {
    HANDLE handle = nullptr;
    const auto state = OpenProcessOf(process, &handle);
    if (state != ProcessState::kRunning) return state == ProcessState::kEnded;
    const DWORD wait = ::WaitForSingleObject(handle, INFINITE);
    ::CloseHandle(handle);
    return wait == WAIT_OBJECT_0;
  }

  void PauseBeforeRetry() override { ::Sleep(kRetryMilliseconds); }

  std::shared_ptr<void> TakeTurn() override {
    const HANDLE mutex = OpenTurnMutex();
    if (!mutex) return nullptr;
    // The turn first: both can be ready.
    const HANDLE events[] = {mutex, session_ends_};
    DWORD wait = ::WaitForMultipleObjects(2, events, FALSE, kTurnMilliseconds);
    if (wait == WAIT_OBJECT_0 + 1) {
      wait = ::WaitForSingleObject(mutex, kTurnMillisecondsAtSessionEnd);
    }
    if (wait != WAIT_OBJECT_0 && wait != WAIT_ABANDONED_0) {
      ::CloseHandle(mutex);
      return nullptr;
    }
    return std::shared_ptr<void>(mutex, [](HANDLE held) {
      ::ReleaseMutex(held);
      ::CloseHandle(held);
    });
  }

  // From any thread. Cuts short every wait of a point or a restore under way.
  void EndSession() { ::SetEvent(session_ends_); }
  bool SessionEnds() override {
    return ::WaitForSingleObject(session_ends_, 0) == WAIT_OBJECT_0;
  }

 private:
  // For this account alone, elevated or not: an elevated process would otherwise
  // give its mutex to administrators only.
  static HANDLE OpenTurnMutex() {
    auto account = AccountOf(::GetCurrentProcess());
    wchar_t* sid = nullptr;
    if (account.empty() || !::ConvertSidToStringSidW(SidOf(account), &sid)) return nullptr;
    const std::wstring name = std::wstring(kTurnMutexPrefix) + sid;
    // SYNCHRONIZE and MUTEX_MODIFY_STATE, at the integrity of an ordinary process.
    const auto access = std::wstring(L"D:P(A;;0x100001;;;") + sid + L")S:(ML;;NW;;;ME)";
    ::LocalFree(sid);
    SECURITY_ATTRIBUTES attributes = {sizeof(attributes)};
    if (!::ConvertStringSecurityDescriptorToSecurityDescriptorW(
            access.c_str(), SDDL_REVISION_1, &attributes.lpSecurityDescriptor, nullptr)) {
      return nullptr;
    }
    const HANDLE mutex = ::CreateMutexExW(&attributes, name.c_str(), 0,
                                          SYNCHRONIZE | MUTEX_MODIFY_STATE);
    ::LocalFree(attributes.lpSecurityDescriptor);
    return mutex;
  }

  const HANDLE session_ends_ = ::CreateEventW(nullptr, TRUE, FALSE, nullptr);
  std::future<HRESULT> explorer_answer_;
  bool watcher_started_ = false;
};

// Everything SystemProxy needs for the account this process runs as.
struct OwnSystemProxy {
  WinInetProxySettings settings;
  RegistrySavedProxyStore saved;
  WindowsProxyHost host;
  SystemProxy proxy{settings, saved, host};
};

// Never destroyed: a thread that answers late still uses it as the process ends.
OwnSystemProxy& ThisAccount() {
  static auto& own = *new OwnSystemProxy;
  return own;
}

ProxyThread& ThisProxyThread() {
  static auto& thread = *[] {
    auto* const made = new ProxyThread(ThisAccount().proxy, HKEY_CURRENT_USER,
                                       kInternetSettingsKey, kLookAgainMilliseconds);
    std::thread([made] {
      for (;;) made->RunOnce();
    }).detach();
    return made;
  }();
  return thread;
}

// The process |text| names, `<id>:<start>`.
std::optional<ProcessIdentity> ProcessFrom(const std::string& text) {
  ProcessIdentity process;
  char* end = nullptr;
  process.id = std::strtoul(text.c_str(), &end, 10);
  if (*end != ':') return std::nullopt;
  process.started = std::strtoull(end + 1, &end, 10);
  if (*end) return std::nullopt;
  return process;
}

int ExitCodeOf(const ProxyResult& result) {
  return static_cast<int>(result.error);
}

void WatchSystemProxy(const ProcessIdentity& app) {
  ::SetProcessShutdownParameters(kWatcherShutdownLevel, SHUTDOWN_NORETRY);
  // Explorer shows the pointer of an app starting until the new process asks for
  // a message.
  MSG message;
  ::PostQuitMessage(EXIT_SUCCESS);
  ::GetMessageW(&message, nullptr, 0, 0);
  ThisAccount().proxy.Watch(app);
}

}  // namespace

void PointSystemProxy(int port, SystemProxyAnswer answer) {
  ThisProxyThread().Post([port, answer = std::move(answer)] {
    // First, so that no change after the point is missed.
    ThisProxyThread().WatchSetting();
    answer(ThisAccount().proxy.Point(port));
  });
}

void RestoreSystemProxy(SystemProxyAnswer answer) {
  ThisProxyThread().Post(
      [answer = std::move(answer)] { answer(ThisAccount().proxy.Restore()); });
}

void ListenForSystemProxyTaken(std::function<void()> taken) {
  ThisProxyThread().Post(
      [taken = std::move(taken)] { ThisProxyThread().Listen(taken); });
}

void HoldUntil(const std::future<void>& restored, ULONGLONG deadline) {
  // Windows tells every window of a changed setting and waits for their answers,
  // this thread's window among them.
  while (restored.wait_for(std::chrono::milliseconds(kSentMessageMilliseconds)) !=
             std::future_status::ready &&
         ::GetTickCount64() < deadline) {
    MSG message;
    ::PeekMessageW(&message, nullptr, 0, 0, PM_NOREMOVE | PM_QS_SENDMESSAGE);
  }
}

std::future<void> StartSystemProxyRestore() {
  const auto done = std::make_shared<std::promise<void>>();
  RestoreSystemProxy([done](const ProxyResult&) { done->set_value(); });
  return done->get_future();
}

std::future<void> EndSystemProxySession() {
  ThisAccount().host.EndSession();
  return StartSystemProxyRestore();
}

std::optional<int> RunSystemProxySwitch(const std::vector<std::string>& arguments) {
  if (arguments.size() != 1) return std::nullopt;
  const auto& argument = arguments.front();
  if (argument == kRestoreSwitch) {
    return ExitCodeOf(ThisAccount().proxy.Restore());
  }
  if (argument == kRestoreAtSignInSwitch) {
    return ExitCodeOf(ThisAccount().proxy.RestoreAtSignIn());
  }
  if (argument.find(kWatchSwitch) == 0) {
    if (const auto app = ProcessFrom(argument.substr(std::strlen(kWatchSwitch)))) {
      WatchSystemProxy(*app);
    }
    return EXIT_SUCCESS;
  }
  if (argument.find(kKeepSignInEntrySwitch) == 0) {
    if (const auto sign_in =
            ProcessFrom(argument.substr(std::strlen(kKeepSignInEntrySwitch)))) {
      ThisAccount().proxy.KeepSignInEntry(*sign_in);
    }
    return EXIT_SUCCESS;
  }
  return std::nullopt;
}
