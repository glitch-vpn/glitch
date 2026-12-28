// Before windows.h, which would bring the older winsock.h.
#include <winsock2.h>

#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <functional>
#include <optional>
#include <string>
#include <thread>

#include <objbase.h>
#include <shellapi.h>
#include <winsvc.h>

#include "flutter/generated_plugin_registrant.h"
#include "kill_switch_block.h"
#include "secret_clipboard.h"
#include "system_proxy_windows.h"
#include "utils.h"

namespace {

// `running` includes a start still pending, which can already answer the app.
std::string VpnServicePresence() {
  if (!PortableDataDirectory().empty()) return "absent";
  const SC_HANDLE scm = ::OpenSCManagerW(nullptr, nullptr, SC_MANAGER_CONNECT);
  if (scm == nullptr) {
    return "stopped";
  }
  const SC_HANDLE service =
      ::OpenServiceW(scm, L"GlitchVpnCore", SERVICE_QUERY_STATUS);
  if (service == nullptr) {
    const DWORD error = ::GetLastError();
    ::CloseServiceHandle(scm);
    return error == ERROR_SERVICE_DOES_NOT_EXIST ? "absent" : "stopped";
  }

  SERVICE_STATUS_PROCESS status = {};
  DWORD bytes_needed = 0;
  const BOOL ok = ::QueryServiceStatusEx(
      service, SC_STATUS_PROCESS_INFO, reinterpret_cast<LPBYTE>(&status),
      sizeof(status), &bytes_needed);
  ::CloseServiceHandle(service);
  ::CloseServiceHandle(scm);
  if (!ok) {
    return "stopped";
  }
  switch (status.dwCurrentState) {
    case SERVICE_RUNNING:
    case SERVICE_START_PENDING:
    case SERVICE_CONTINUE_PENDING:
      return "running";
    default:
      return "stopped";
  }
}

// Left, top, right and bottom of the work area on the window's monitor, in
// physical pixels; for a minimised window, the monitor it restores to.
flutter::EncodableValue WorkAreaOfWindow(HWND window) {
  MONITORINFO monitor = {sizeof(monitor)};
  if (!::GetMonitorInfoW(
          ::MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &monitor)) {
    return flutter::EncodableValue();
  }
  const RECT& area = monitor.rcWork;
  return flutter::EncodableValue(flutter::EncodableList{
      flutter::EncodableValue(static_cast<int>(area.left)),
      flutter::EncodableValue(static_cast<int>(area.top)),
      flutter::EncodableValue(static_cast<int>(area.right)),
      flutter::EncodableValue(static_cast<int>(area.bottom))});
}

// Longer than the app waits for the answer (lib/data/vpn/vpn_service.dart), so
// only a service that hangs on its way up is given up here.
constexpr ULONGLONG kServiceStartLimitMs = 30000;

// Holds its caller until the service runs, starting it when it is stopped. A
// start still pending is waited for, unlike in VpnServicePresence: the service
// opens its pipes just before it reports running, and a connect before that
// finds nobody. A running service needs no right to start it.
bool EnsureVpnServiceRunning() {
  const SC_HANDLE scm = ::OpenSCManagerW(nullptr, nullptr, SC_MANAGER_CONNECT);
  if (scm == nullptr) return false;
  const SC_HANDLE service =
      ::OpenServiceW(scm, L"GlitchVpnCore", SERVICE_QUERY_STATUS);
  const ULONGLONG deadline = ::GetTickCount64() + kServiceStartLimitMs;
  bool running = false;
  bool asked = false;
  SERVICE_STATUS status = {};
  while (service != nullptr && ::QueryServiceStatus(service, &status) &&
         ::GetTickCount64() < deadline) {
    running = status.dwCurrentState == SERVICE_RUNNING;
    if (running) break;
    if (status.dwCurrentState == SERVICE_STOPPED) {
      if (asked) break;
      asked = true;
      const SC_HANDLE starter =
          ::OpenServiceW(scm, L"GlitchVpnCore", SERVICE_START);
      const bool accepted =
          starter != nullptr &&
          (::StartServiceW(starter, 0, nullptr) ||
           ::GetLastError() == ERROR_SERVICE_ALREADY_RUNNING);
      if (starter != nullptr) ::CloseServiceHandle(starter);
      if (!accepted) break;
    }
    ::Sleep(100);
  }
  if (service != nullptr) ::CloseServiceHandle(service);
  ::CloseServiceHandle(scm);
  return running;
}

// Sets a disabled service to start automatically, as the installer does. Windows
// asks for administrator rights; nothing is asked for a service that is not
// disabled, or is marked for deletion, which nothing can configure. The command
// is fixed, and sc.exe is named in Windows' own folder.
bool EnableDisabledVpnService(HWND window) {
  // Zero where the value is absent, which is SERVICE_BOOT_START for `Start`.
  const auto recorded = [](const wchar_t* name) {
    DWORD value = 0;
    DWORD size = sizeof(value);
    const LSTATUS read = ::RegGetValueW(
        HKEY_LOCAL_MACHINE,
        L"SYSTEM\\CurrentControlSet\\Services\\GlitchVpnCore", name,
        RRF_RT_REG_DWORD, nullptr, &value, &size);
    return read == ERROR_SUCCESS ? value : 0;
  };
  if (!PortableDataDirectory().empty() ||
      recorded(L"Start") != SERVICE_DISABLED || recorded(L"DeleteFlag") != 0) {
    return false;
  }
  wchar_t folder[MAX_PATH];
  const UINT length = ::GetSystemDirectoryW(folder, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) return false;

  const std::wstring tool = std::wstring(folder) + L"\\sc.exe";
  SHELLEXECUTEINFOW command = {sizeof(command)};
  command.fMask =
      SEE_MASK_NOCLOSEPROCESS | SEE_MASK_NOASYNC | SEE_MASK_FLAG_NO_UI;
  command.hwnd = window;
  command.lpVerb = L"runas";
  command.lpFile = tool.c_str();
  command.lpParameters = L"config GlitchVpnCore start= auto";
  command.lpDirectory = folder;
  command.nShow = SW_HIDE;
  const HRESULT com = ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  DWORD exit_code = ERROR_CANCELLED;
  if (::ShellExecuteExW(&command) && command.hProcess != nullptr) {
    ::WaitForSingleObject(command.hProcess, INFINITE);
    ::GetExitCodeProcess(command.hProcess, &exit_code);
    ::CloseHandle(command.hProcess);
  }
  if (SUCCEEDED(com)) ::CoUninitialize();
  return exit_code == 0;
}

// The names are lib/data/vpn/system_proxy.dart's.
flutter::EncodableValue EncodedProxyResult(const ProxyResult& result) {
  const auto name = [&result] {
    switch (result.outcome) {
      case ProxyOutcome::kDone:
        return "done";
      case ProxyOutcome::kNotOurs:
        return "notOurs";
      case ProxyOutcome::kPolicyForbids:
        return "policyForbids";
      case ProxyOutcome::kAnotherAccount:
        return "anotherAccount";
      case ProxyOutcome::kFailed:
        break;
    }
    return "failed";
  }();
  return flutter::EncodableValue(flutter::EncodableMap{
      {flutter::EncodableValue("outcome"), flutter::EncodableValue(name)},
      {flutter::EncodableValue("code"),
       flutter::EncodableValue(static_cast<int64_t>(result.error))},
  });
}

// For the end of the Windows session, the system proxy and Dart together.
// Windows may end a process that takes longer than five seconds.
constexpr ULONGLONG kEndSessionMilliseconds = 4000;

// Whether Settings > Accessibility > Visual effects > Animation effects is off.
// Flutter's own `disableAnimations` does not follow it on Windows.
bool ClientAreaAnimationsDisabled() {
  BOOL enabled = TRUE;
  if (!::SystemParametersInfo(SPI_GETCLIENTAREAANIMATION, 0, &enabled, 0)) {
    return false;
  }
  return !enabled;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  tray_ = std::make_unique<WindowsTray>(
      GetHandle(), flutter_controller_->engine()->messenger());

  link_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "io.github.glitchvpn/links",
          &flutter::StandardMethodCodec::GetInstance());
  link_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "takeInitialLink") {
          result->NotImplemented();
          return;
        }
        const std::string link = waiting_link_.Take();
        if (link.empty()) {
          result->Success();
        } else {
          result->Success(flutter::EncodableValue(link));
        }
        std::string overtaken = waiting_link_.TakeOvertaken();
        if (!overtaken.empty()) {
          link_channel_->InvokeMethod(
              "link", std::make_unique<flutter::EncodableValue>(
                          std::move(overtaken)));
        }
      });
  animations_disabled_ = ClientAreaAnimationsDisabled();
  device_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "io.github.glitchvpn/device",
          &flutter::StandardMethodCodec::GetInstance());
  device_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "windowWorkArea") {
          result->Success(WorkAreaOfWindow(GetHandle()));
          return;
        }
        if (call.method_name() != "systemAnimationsDisabled") {
          result->NotImplemented();
          return;
        }
        animations_disabled_ = ClientAreaAnimationsDisabled();
        result->Success(flutter::EncodableValue(animations_disabled_));
      });
  service_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "io.github.glitchvpn/vpn_service",
          &flutter::StandardMethodCodec::GetInstance());
  service_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "presence") {
          result->Success(flutter::EncodableValue(VpnServicePresence()));
          return;
        }
        std::function<flutter::EncodableValue()> ask;
        if (call.method_name() == "ensureRunning") {
          ask = [] { return flutter::EncodableValue(EnsureVpnServiceRunning()); };
        } else if (call.method_name() == "enableDisabled") {
          ask = [window = GetHandle()] {
            return flutter::EncodableValue(EnableDisabledVpnService(window));
          };
        } else if (call.method_name() == "blockHolds") {
          ask = [] {
            const std::optional<bool> holds = KillSwitchBlockHolds();
            return holds ? flutter::EncodableValue(*holds)
                         : flutter::EncodableValue();
          };
        } else {
          result->NotImplemented();
          return;
        }
        const uint64_t id = next_service_call_id_++;
        pending_service_calls_.emplace(id, std::move(result));
        std::thread([answers = service_answers_, window = GetHandle(), id, ask] {
          flutter::EncodableValue answer = ask();
          {
            std::lock_guard<std::mutex> lock(answers->mutex);
            answers->done.emplace(id, std::move(answer));
          }
          ::PostMessageW(window, kGlitchVpnServiceAnsweredMessage, 0, 0);
        }).detach();
      });
  system_proxy_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "io.github.glitchvpn/system_proxy",
          &flutter::StandardMethodCodec::GetInstance());
  const auto post_outcome = [outcomes = proxy_outcomes_, window = GetHandle()](
                         std::optional<uint64_t> id, const ProxyResult& outcome) {
    {
      std::lock_guard<std::mutex> lock(outcomes->mutex);
      outcomes->done.emplace_back(id, outcome);
    }
    ::PostMessageW(window, kGlitchVpnSystemProxyAnsweredMessage, 0, 0);
  };
  ListenForSystemProxyTaken([post_outcome] { post_outcome(std::nullopt, {}); });
  system_proxy_channel_->SetMethodCallHandler(
      [this, post_outcome](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const bool points = call.method_name() == "point";
        if (!points && call.method_name() != "restore") {
          result->NotImplemented();
          return;
        }
        const auto* port =
            call.arguments() ? std::get_if<int32_t>(call.arguments()) : nullptr;
        if (points && (!port || *port < 1 || *port > kLargestPort)) {
          result->Error("INVALID_PORT");
          return;
        }
        const uint64_t id = next_proxy_call_id_++;
        pending_proxy_calls_.emplace(id, std::move(result));
        const auto answer = [post_outcome, id](const ProxyResult& outcome) {
          post_outcome(id, outcome);
        };
        if (points) {
          PointSystemProxy(*port, answer);
        } else {
          RestoreSystemProxy(answer);
        }
      });
  secret_clipboard_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "io.github.glitchvpn/secret_clipboard",
          &flutter::StandardMethodCodec::GetInstance());
  secret_clipboard_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto* text = call.arguments()
                               ? std::get_if<std::string>(call.arguments())
                               : nullptr;
        if (call.method_name() != "copy" || !text) {
          result->NotImplemented();
        } else if (CopySecretToClipboard(GetHandle(), *text)) {
          result->Success();
        } else {
          result->Error("COPY_FAILED");
        }
      });
  // An unelevated second instance can only restore this window and send a
  // link. Neither message takes a tray action.
  ::ChangeWindowMessageFilterEx(GetHandle(), WM_COPYDATA, MSGFLT_ALLOW,
                                nullptr);
  ::ChangeWindowMessageFilterEx(GetHandle(), kGlitchVpnRestoreMessage,
                                MSGFLT_ALLOW, nullptr);
  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  flutter_controller_->engine()->SetNextFrameCallback([this] {
    if (waiting_restore_.FirstFrameDrawn()) {
      ::PostMessageW(GetHandle(), kGlitchVpnRestoreMessage, 0, 0);
    }
  });

  // Window visibility is managed by window_manager from Dart
  // (configureDesktopWindow → waitUntilReadyToShow → show).
  // Do NOT call Show() here — it would display the window before
  // window_manager applies the correct size and title-bar style,
  // leaving the Flutter view with stale dimensions until the next
  // WM_SIZE (e.g. click or minimize/restore).

  return true;
}

void FlutterWindow::OnDestroy() {
  // An unanswered result answers through the engine when it is destroyed, so
  // it goes before the engine does.
  pending_service_calls_.clear();
  pending_proxy_calls_.clear();
  tray_.reset();
  secret_clipboard_channel_ = nullptr;
  system_proxy_channel_ = nullptr;
  service_channel_ = nullptr;
  device_channel_ = nullptr;
  link_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  switch (message) {
    case WM_QUERYENDSESSION:
      return TRUE;
    case WM_ENDSESSION:
      if (wparam && !ending_session_) {
        ending_session_ = true;
        const ULONGLONG deadline = ::GetTickCount64() + kEndSessionMilliseconds;
        // Both at once: neither waits for the other's share of the deadline.
        const auto restored = EndSystemProxySession();
        ::EndMenu();
        if (tray_) tray_->PrepareForEndSession(deadline);
        HoldUntil(restored, deadline);
        ending_session_ = false;
      }
      return 0;
    case WM_CLOSE:
      if (ending_session_) return 0;
      break;
  }
  // Flutter can treat WM_CLOSE as an exit before plugins receive it.
  if (!ending_session_ && tray_ && tray_->HandleMessage(message, wparam, lparam)) {
    return 0;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_COPYDATA: {
      // Dart judges what the link says.
      auto link =
          ForwardedLink(reinterpret_cast<const COPYDATASTRUCT*>(lparam));
      if (!link) break;
      link = waiting_link_.Receive(std::move(*link));
      if (!link) return TRUE;
      // The window is closing.
      if (!link_channel_) return FALSE;
      link_channel_->InvokeMethod(
          "link", std::make_unique<flutter::EncodableValue>(std::move(*link)));
      return TRUE;
    }
    case kGlitchVpnRestoreMessage:
      if (!waiting_restore_.Receive()) return 0;
      break;
    case kGlitchVpnServiceAnsweredMessage: {
      std::map<uint64_t, flutter::EncodableValue> done;
      {
        std::lock_guard<std::mutex> lock(service_answers_->mutex);
        done.swap(service_answers_->done);
      }
      for (const auto& [id, answer] : done) {
        const auto pending = pending_service_calls_.find(id);
        if (pending == pending_service_calls_.end()) continue;
        pending->second->Success(answer);
        pending_service_calls_.erase(pending);
      }
      return 0;
    }
    case kGlitchVpnSystemProxyAnsweredMessage: {
      decltype(proxy_outcomes_->done) done;
      {
        std::lock_guard<std::mutex> lock(proxy_outcomes_->mutex);
        done.swap(proxy_outcomes_->done);
      }
      for (const auto& [id, outcome] : done) {
        if (!id) {
          if (system_proxy_channel_) system_proxy_channel_->InvokeMethod("taken", nullptr);
          continue;
        }
        const auto pending = pending_proxy_calls_.find(*id);
        if (pending == pending_proxy_calls_.end()) continue;
        pending->second->Success(EncodedProxyResult(outcome));
        pending_proxy_calls_.erase(pending);
      }
      return 0;
    }
    case WM_SETTINGCHANGE:
      if (device_channel_) {
        const bool disabled = ClientAreaAnimationsDisabled();
        if (disabled != animations_disabled_) {
          animations_disabled_ = disabled;
          device_channel_->InvokeMethod(
              "systemAnimationsDisabledChanged",
              std::make_unique<flutter::EncodableValue>(disabled));
        }
      }
      break;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
