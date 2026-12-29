#ifndef RUNNER_WINDOWS_TRAY_H_
#define RUNNER_WINDOWS_TRAY_H_

#include <windows.h>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>

class WindowsTray {
 public:
  WindowsTray(HWND window, flutter::BinaryMessenger* messenger);
  ~WindowsTray();

  bool HandleMessage(UINT message, WPARAM wparam, LPARAM lparam);
  void PrepareForEndSession(ULONGLONG deadline);

 private:
  void HandleCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  bool UpdateIcon();
  void OpenMenu(POINT position);

  HWND window_;
  UINT taskbar_created_;
  flutter::MethodChannel<flutter::EncodableValue> channel_;
  std::shared_ptr<bool> lifetime_ = std::make_shared<bool>();
  HICON icon_ = nullptr;
  bool registered_ = false;
  bool handles_window_close_ = false;
  bool action_enabled_ = false;
  bool action_disconnects_ = false;
  // Set by the latest notice: a press on it connects instead of opening.
  bool notice_connects_ = false;
  bool tunnel_notice_ = false;
  int icon_state_ = 0;
  std::wstring tooltip_;
  std::wstring kill_switch_holds_;
  std::wstring server_line_;
  std::wstring cause_;
  std::wstring step_label_;
  flutter::EncodableValue step_;
  std::wstring status_;
  std::wstring action_label_;
  std::wstring show_label_;
  std::wstring quit_label_;
};

#endif  // RUNNER_WINDOWS_TRAY_H_
