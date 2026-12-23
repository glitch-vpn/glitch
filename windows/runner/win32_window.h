#ifndef RUNNER_WIN32_WINDOW_H_
#define RUNNER_WIN32_WINDOW_H_

#include <windows.h>

#include <functional>
#include <memory>
#include <string>

// A build finds its own window without opening the process that owns it.
const std::wstring& GlitchWindowClassName();
HWND FindRunningGlitchWindow();

// Held by the one Glitch of a session, of any copy, from before its window.
constexpr wchar_t kGlitchInstanceMutex[] = L"Local\\GlitchDesktopInstance";

// The name a user reads. Also appName in lib/i18n, clientName in
// lib/core/client_name.dart, app_name in
// android/app/src/main/res/values/strings.xml, MyAppName in
// installer/inno/glitch_vpn.iss, FileDescription and ProductName in Runner.rc,
// kRunValue in windows_tray.cpp, the title in web/index.html, name in
// web/manifest.json, and CFBundleDisplayName and CFBundleName in
// ios/Runner/Info.plist.
constexpr wchar_t kGlitchWindowTitle[] = L"Glitch";

// Custom message used to request restoring the app from a hidden tray state.
constexpr UINT kGlitchVpnRestoreMessage = WM_APP + 0x3F0;

// Posted by the worker that starts the GlitchVpnCore service, to answer Dart on
// the window's thread.
constexpr UINT kGlitchVpnServiceStartedMessage = WM_APP + 0x3F1;
// Posted by the system proxy's thread, for the same.
constexpr UINT kGlitchVpnSystemProxyAnsweredMessage = WM_APP + 0x3F2;

// Tags the WM_COPYDATA a second instance sends: the link it was started with.
constexpr ULONG_PTR kGlitchVpnLinkCopyData = 0x474C4B;

// The longest link a second instance may hand over; a pasted subscription
// body is far longer, but a link is one line.
constexpr DWORD kGlitchVpnLinkMaxBytes = 64 * 1024;

// A class abstraction for a high DPI-aware Win32 Window. Intended to be
// inherited from by classes that wish to specialize with custom
// rendering and input handling
class Win32Window {
 public:
  struct Point {
    unsigned int x;
    unsigned int y;
    Point(unsigned int x, unsigned int y) : x(x), y(y) {}
  };

  struct Size {
    unsigned int width;
    unsigned int height;
    Size(unsigned int width, unsigned int height)
        : width(width), height(height) {}
  };

  Win32Window();
  virtual ~Win32Window();

  // Creates a win32 window with |title| that is positioned and sized using
  // |origin| and |size|. New windows are created on the default monitor. Window
  // sizes are specified to the OS in physical pixels, hence to ensure a
  // consistent size this function will scale the inputted width and height as
  // as appropriate for the default monitor. The window is invisible until
  // |Show| is called. Returns true if the window was created successfully.
  bool Create(const std::wstring& title, const Point& origin, const Size& size);

  // Show the current window. Returns true if the window was successfully shown.
  bool Show();

  // Release OS resources associated with window.
  void Destroy();

  // Inserts |content| into the window tree.
  void SetChildContent(HWND content);

  // Returns the backing Window handle to enable clients to set icon and other
  // window properties. Returns nullptr if the window has been destroyed.
  HWND GetHandle();

  // If true, closing this window will quit the application.
  void SetQuitOnClose(bool quit_on_close);

  // Return a RECT representing the bounds of the current client area.
  RECT GetClientArea();

 protected:
  // Processes and route salient window messages for mouse handling,
  // size change and DPI. Delegates handling of these to member overloads that
  // inheriting classes can handle.
  virtual LRESULT MessageHandler(HWND window,
                                 UINT const message,
                                 WPARAM const wparam,
                                 LPARAM const lparam) noexcept;

  // Called when CreateAndShow is called, allowing subclass window-related
  // setup. Subclasses should return false if setup fails.
  virtual bool OnCreate();

  // Called when Destroy is called.
  virtual void OnDestroy();

 private:
  friend class WindowClassRegistrar;

  // OS callback called by message pump. Handles the WM_NCCREATE message which
  // is passed when the non-client area is being created and enables automatic
  // non-client DPI scaling so that the non-client area automatically
  // responds to changes in DPI. All other messages are handled by
  // MessageHandler.
  static LRESULT CALLBACK WndProc(HWND const window,
                                  UINT const message,
                                  WPARAM const wparam,
                                  LPARAM const lparam) noexcept;

  // Retrieves a class instance pointer for |window|
  static Win32Window* GetThisFromHandle(HWND const window) noexcept;

  // Update the window frame's theme to match the system theme.
  static void UpdateTheme(HWND const window);

  bool quit_on_close_ = false;

  // window handle for top level window.
  HWND window_handle_ = nullptr;

  // window handle for hosted content.
  HWND child_content_ = nullptr;
};

#endif  // RUNNER_WIN32_WINDOW_H_
