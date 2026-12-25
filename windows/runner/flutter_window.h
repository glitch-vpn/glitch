#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "link_forwarding.h"
#include "system_proxy.h"
#include "win32_window.h"
#include "windows_tray.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

  // The link the process was started with, answered to Dart once it asks.
  void SetInitialLink(std::string link) { waiting_link_.Hold(std::move(link)); }

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
  std::unique_ptr<WindowsTray> tray_;
  bool ending_session_ = false;

  // The channel Dart reads links from: `io.github.glitchvpn/links`, named also in
  // lib/app/os_link_source.dart and in MainActivity.kt.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      link_channel_;
  WaitingLink waiting_link_;
  WaitingRestore waiting_restore_;

  // The channel Dart reads the system's animation setting from:
  // `io.github.glitchvpn/device`, named also in
  // lib/core/utils/platform_channels.dart and in MainActivity.kt.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      device_channel_;
  // The last value pushed or answered, so only a change is pushed.
  bool animations_disabled_ = false;

  // Whether the GlitchVpnCore service is installed and running:
  // `io.github.glitchvpn/vpn_service`, named also in
  // lib/data/vpn/windows_service_presence.dart.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      service_channel_;

  // `copy` of a text marked as a secret: `io.github.glitchvpn/secret_clipboard`,
  // named also in lib/core/utils/platform_channels.dart.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      secret_clipboard_channel_;

  // `point` and `restore` of Windows' proxy setting, and `taken` to Dart:
  // `io.github.glitchvpn/system_proxy`, named also in
  // lib/data/vpn/system_proxy.dart.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      system_proxy_channel_;
  // What the system proxy's thread left for the window's, in order: the id of a call
  // and its outcome, or no id where another program took the setting.
  struct ProxyOutcomes {
    std::mutex mutex;
    std::vector<std::pair<std::optional<uint64_t>, ProxyResult>> done;
  };
  std::shared_ptr<ProxyOutcomes> proxy_outcomes_ = std::make_shared<ProxyOutcomes>();
  // The calls not answered yet. Only the window's thread touches it.
  std::map<uint64_t,
           std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>>
      pending_proxy_calls_;
  uint64_t next_proxy_call_id_ = 0;

  // What the workers of `ensureRunning`, `enableDisabled` and `blockHolds` left
  // for the window's thread, by the id of the call that asked.
  struct ServiceAnswers {
    std::mutex mutex;
    std::map<uint64_t, flutter::EncodableValue> done;
  };
  std::shared_ptr<ServiceAnswers> service_answers_ =
      std::make_shared<ServiceAnswers>();
  // The calls not answered yet. Only the window's thread touches it.
  std::map<uint64_t,
           std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>>
      pending_service_calls_;
  uint64_t next_service_call_id_ = 0;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
