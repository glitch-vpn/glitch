// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "system_proxy_windows.h"

#include <ras.h>
#include <raserror.h>
#include <wininet.h>

#include <cstdlib>
#include <cstring>

#include "utils.h"

namespace {

// Followed by the process to wait for, `<id>:<start>`. The name is also in
// installer/inno/glitch_vpn.iss.
constexpr char kWatchSwitch[] = "--watch-system-proxy=";
// Also in installer/inno/glitch_vpn.iss.
constexpr char kRestoreSwitch[] = "--restore-system-proxy";

// One key for every copy and build, unlike the app's other settings: each of them
// has to find the record another left. Also in installer/inno/glitch_vpn.iss.
constexpr wchar_t kSavedProxyKey[] = L"Software\\Glitch\\SystemProxy";
constexpr wchar_t kSavedProxyValue[] = L"Saved";

constexpr wchar_t kRunOnceKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce";
// With the leading mark Windows deletes the value after its command has run, so
// a power cut during the restore leaves it for the next sign-in.
constexpr wchar_t kRunOnceValue[] = L"!GlitchSystemProxy";

constexpr wchar_t kTurnMutex[] = L"Local\\GlitchSystemProxy";
constexpr wchar_t kWatcherMutex[] = L"Local\\GlitchSystemProxyWatcher";
constexpr DWORD kTurnMilliseconds = 5000;
// A watcher on its way out still holds the mutex for a moment.
constexpr DWORD kWatcherHandoverMilliseconds = 10000;
constexpr DWORD kRetryMilliseconds = 1000;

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

DWORD ReadRegistryNumber(HKEY root, const wchar_t* key, const wchar_t* name,
                         DWORD fallback) {
  DWORD value = 0;
  DWORD size = sizeof(value);
  return ::RegGetValueW(root, key, name, RRF_RT_REG_DWORD, nullptr, &value,
                        &size) == ERROR_SUCCESS
             ? value
             : fallback;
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
  std::optional<SavedProxy> Read() override {
    std::vector<BYTE> data;
    if (ReadRegistryValue(HKEY_CURRENT_USER, kSavedProxyKey, kSavedProxyValue,
                          RRF_RT_REG_MULTI_SZ, &data) != ERROR_SUCCESS) {
      return std::nullopt;
    }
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
    return SavedProxyFromLines(lines);
  }

  DWORD Write(const SavedProxy& saved) override {
    const auto command = SignInCommand(WideFromAscii(kRestoreSwitch));
    if (command.empty()) return ERROR_FILENAME_EXCED_RANGE;
    std::wstring text;
    for (const auto& line : LinesFromSavedProxy(saved)) {
      text += line;
      text += L'\0';
    }
    DWORD error = SetRegistryValue(HKEY_CURRENT_USER, kSavedProxyKey, kSavedProxyValue,
                                   REG_MULTI_SZ, text.c_str(),
                                   (text.size() + 1) * sizeof(wchar_t));
    if (!error) error = SetRegistryText(HKEY_CURRENT_USER, kRunOnceKey, kRunOnceValue, command);
    // Windows writes the registry to the disk seconds later, and a power cut in
    // between would lose both.
    return error ? error : Flush();
  }

  void Forget() override {
    // A record left behind says nothing once the setting is no longer ours.
    ::RegDeleteKeyW(HKEY_CURRENT_USER, kSavedProxyKey);
    DeleteRegistryValue(HKEY_CURRENT_USER, kRunOnceKey, kRunOnceValue);
  }

 private:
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

HANDLE OpenRunningProcess(const ProcessIdentity& process) {
  const HANDLE handle = ::OpenProcess(
      SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process.id);
  if (!handle) return nullptr;
  // A process that ended can still be opened while anyone holds a handle to it.
  // One that cannot be opened counts as ended too: its id may be another
  // program's after a restart, and waiting for that would restore nothing.
  if (StartOf(handle) == process.started &&
      ::WaitForSingleObject(handle, 0) == WAIT_TIMEOUT) {
    return handle;
  }
  ::CloseHandle(handle);
  return nullptr;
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
    // «Make proxy settings per-machine»: the account's own are not read.
    if (ReadRegistryNumber(HKEY_LOCAL_MACHINE,
                           L"Software\\Policies\\Microsoft\\Windows\\CurrentVersion\\"
                           L"Internet Settings",
                           L"ProxySettingsPerUser", 1) == 0) {
      return true;
    }
    // «Prevent changing proxy settings», and the same for the script and
    // automatic detection, which a point turns off.
    constexpr wchar_t kControlPanelPolicy[] =
        L"Software\\Policies\\Microsoft\\Internet Explorer\\Control Panel";
    for (const HKEY root : {HKEY_LOCAL_MACHINE, HKEY_CURRENT_USER}) {
      for (const wchar_t* name : {L"Proxy", L"Autoconfig"}) {
        if (ReadRegistryNumber(root, kControlPanelPolicy, name, 0) != 0) return true;
      }
    }
    return false;
  }

  ProcessIdentity Self() override {
    return {::GetCurrentProcessId(), StartOf(::GetCurrentProcess())};
  }

  bool IsRunning(const ProcessIdentity& process) override {
    const HANDLE handle = OpenRunningProcess(process);
    if (!handle) return false;
    ::CloseHandle(handle);
    return true;
  }

  DWORD StartWatcher() override {
    static HANDLE watcher = nullptr;
    if (watcher) {
      if (::WaitForSingleObject(watcher, 0) == WAIT_TIMEOUT) return ERROR_SUCCESS;
      ::CloseHandle(watcher);
      watcher = nullptr;
    }
    const auto executable = ExecutablePath();
    const auto self = Self();
    auto command = L"\"" + executable + L"\" " + WideFromAscii(kWatchSwitch) +
                   std::to_wstring(self.id) + L":" + std::to_wstring(self.started);
    STARTUPINFOW startup = {};
    startup.cb = sizeof(startup);
    // Without it the pointer shows an app starting.
    startup.dwFlags = STARTF_FORCEOFFFEEDBACK;
    PROCESS_INFORMATION process = {};
    const auto start = [&](DWORD flags) {
      return ::CreateProcessW(ExtendedLengthPath(executable).c_str(), command.data(),
                              nullptr, nullptr, FALSE, flags, nullptr, nullptr,
                              &startup, &process);
    };
    // A job the app runs in may end with it, and may also refuse to let go.
    if (!start(CREATE_BREAKAWAY_FROM_JOB) && !start(0)) return LastError();
    ::CloseHandle(process.hThread);
    watcher = process.hProcess;
    return ERROR_SUCCESS;
  }

  void WaitForEnd(const ProcessIdentity& process) override {
    const HANDLE handle = OpenRunningProcess(process);
    if (!handle) return;
    ::WaitForSingleObject(handle, INFINITE);
    ::CloseHandle(handle);
  }

  void PauseBeforeRetry() override { ::Sleep(kRetryMilliseconds); }

  std::shared_ptr<void> TakeTurn() override {
    const HANDLE mutex =
        ::CreateMutexExW(nullptr, kTurnMutex, 0, SYNCHRONIZE | MUTEX_MODIFY_STATE);
    // An elevated copy's mutex may refuse this one. Going on without a turn is
    // the smaller harm: waiting for good would leave the person cut off.
    if (!mutex) return nullptr;
    const DWORD wait = ::WaitForSingleObject(mutex, kTurnMilliseconds);
    const bool taken = wait == WAIT_OBJECT_0 || wait == WAIT_ABANDONED;
    return std::shared_ptr<void>(mutex, [taken](HANDLE held) {
      if (taken) ::ReleaseMutex(held);
      ::CloseHandle(held);
    });
  }
};

// Everything SystemProxy needs for the account this process runs as.
struct OwnSystemProxy {
  WinInetProxySettings settings;
  RegistrySavedProxyStore saved;
  WindowsProxyHost host;
  SystemProxy proxy{settings, saved, host};
};

// |process| is what follows kWatchSwitch.
void WatchSystemProxy(const std::string& process) {
  ProcessIdentity app;
  char* separator = nullptr;
  app.id = std::strtoul(process.c_str(), &separator, 10);
  if (*separator != ':') return;
  app.started = std::strtoull(separator + 1, nullptr, 10);

  ::SetProcessShutdownParameters(kWatcherShutdownLevel, SHUTDOWN_NORETRY);
  const HANDLE mutex =
      ::CreateMutexExW(nullptr, kWatcherMutex, 0, SYNCHRONIZE | MUTEX_MODIFY_STATE);
  if (!mutex) return;
  const DWORD wait = ::WaitForSingleObject(mutex, kWatcherHandoverMilliseconds);
  if (wait == WAIT_OBJECT_0 || wait == WAIT_ABANDONED) {
    OwnSystemProxy().proxy.Watch(app);
    ::ReleaseMutex(mutex);
  }
  ::CloseHandle(mutex);
}

}  // namespace

ProxyResult PointSystemProxy(int port) { return OwnSystemProxy().proxy.Point(port); }

ProxyResult RestoreSystemProxy() { return OwnSystemProxy().proxy.Restore(); }

std::optional<int> RunSystemProxySwitch(const std::vector<std::string>& arguments) {
  for (const auto& argument : arguments) {
    if (argument.find(kWatchSwitch) == 0) {
      WatchSystemProxy(argument.substr(std::strlen(kWatchSwitch)));
      return EXIT_SUCCESS;
    }
    if (argument == kRestoreSwitch) {
      return static_cast<int>(RestoreSystemProxy().error);
    }
  }
  return std::nullopt;
}
