#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>
#include <string>

#include "win32_window.h"
#include "windows_tray.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

  // The link the process was started with, answered to Dart once it asks.
  void SetInitialLink(std::string link) { initial_link_ = std::move(link); }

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
  std::string initial_link_;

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
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
