// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_LINK_FORWARDING_H_
#define RUNNER_LINK_FORWARDING_H_

#include <windows.h>

#include <functional>
#include <optional>
#include <string>
#include <vector>

// The core's UAC launcher adds it. Also `elevatedConnectArgument` in
// lib/app/windows_tray.dart.
constexpr char kElevatedArgument[] = "--glitch-admin-elevated";

// Asks a running copy to show its window, hidden in the tray or not.
constexpr UINT kGlitchVpnRestoreMessage = WM_APP + 0x3F0;

// How long a second instance tries to reach the first, which may hold for the
// system proxy before it makes a window and is busy while its engine starts.
constexpr DWORD kFirstInstanceMilliseconds = 5000;

// The link the OS passed when it opened the registered scheme: the first
// argument that is not a switch. What it is worth is Dart's to decide. An
// elevated restart repeats the arguments of the process it replaces, which has
// shown its link already, so it has none.
std::string LaunchLink(const std::vector<std::string>& arguments);

// The one Glitch of a session, of any copy, from before its window.
struct InstanceMutex {
  // Null when the holder runs elevated and this process does not.
  HANDLE handle = nullptr;
  bool owned = false;
  // Whether another process holds it; false too when Windows gave no mutex.
  bool held_elsewhere = false;
};

InstanceMutex OpenInstanceMutex(const wchar_t* name);

// Whether |mutex| was obtained within |milliseconds|.
bool WaitForInstance(InstanceMutex* mutex, const wchar_t* name,
                     DWORD milliseconds);

// Shows the window of the first instance and hands it |link|, which only a
// window of |own_class| takes. Tries until the window has answered. Ends with
// |mutex| owned when the first instance quit instead: this process is to start.
void ForwardToFirstInstance(InstanceMutex* mutex, const wchar_t* mutex_name,
                            const std::wstring& own_class,
                            const std::function<HWND()>& find_any_copy,
                            const std::string& link);

// The link in a WM_COPYDATA. Any local process can send one, so it is bounded
// before it is copied.
std::optional<std::string> ForwardedLink(const COPYDATASTRUCT* data);

// Holds a link until Dart asks for it: the engine drops what is sent before
// Dart runs.
class WaitingLink {
 public:
  void Hold(std::string link);
  // The link to send to Dart now, or nothing when it is held.
  std::optional<std::string> Receive(std::string link);
  // Dart asks once it listens. Empty when no link waits.
  std::string Take();
  // The first link that a later one took the place of, once, to send after
  // Take. Empty when there is none.
  std::string TakeOvertaken();

 private:
  std::string link_;
  std::string overtaken_;
  bool dart_asked_ = false;
};

// Holds a request to show the window until the app has drawn its first frame.
// The window is black before that. After a start into the tray Dart also counts
// the window as hidden, and mutes its animations, until it hears it shown, and it
// does not hear what comes before it runs.
class WaitingRestore {
 public:
  // Whether to show the window now. Held otherwise.
  bool Receive();
  // Whether a request was held, for the window to show now.
  bool FirstFrameDrawn();

 private:
  bool drawn_ = false;
  bool held_ = false;
};

#endif  // RUNNER_LINK_FORWARDING_H_
