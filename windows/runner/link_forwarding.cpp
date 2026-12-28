// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "link_forwarding.h"

#include <algorithm>
#include <utility>

namespace {

// Tags the WM_COPYDATA a second instance sends.
constexpr ULONG_PTR kLinkCopyData = 0x474C4B;
// A pasted subscription body is far longer, but a link is one line.
constexpr DWORD kLinkMaxBytes = 64 * 1024;
constexpr DWORD kPollMilliseconds = 50;

// Whether |window| took |link| within |milliseconds|. A busy window answers
// late, so one send waits for it all that time and no link is sent twice.
bool SendLink(HWND window, const std::string& link, DWORD milliseconds) {
  COPYDATASTRUCT data = {};
  data.dwData = kLinkCopyData;
  data.cbData = static_cast<DWORD>(link.size());
  data.lpData = const_cast<char*>(link.data());
  DWORD_PTR taken = FALSE;
  return ::SendMessageTimeoutW(window, WM_COPYDATA, 0,
                               reinterpret_cast<LPARAM>(&data),
                               SMTO_ERRORONEXIT, milliseconds, &taken) &&
         taken;
}

}  // namespace

std::string LaunchLink(const std::vector<std::string>& arguments) {
  if (std::find(arguments.begin(), arguments.end(), kElevatedArgument) !=
      arguments.end()) {
    return std::string();
  }
  for (const std::string& argument : arguments) {
    if (!argument.empty() && argument[0] != '-') return argument;
  }
  return std::string();
}

InstanceMutex OpenInstanceMutex(const wchar_t* name) {
  ::SetLastError(ERROR_SUCCESS);
  InstanceMutex mutex;
  mutex.handle = ::CreateMutexExW(nullptr, name, CREATE_MUTEX_INITIAL_OWNER,
                                  SYNCHRONIZE | MUTEX_MODIFY_STATE);
  const DWORD error = ::GetLastError();
  mutex.held_elsewhere =
      mutex.handle ? error == ERROR_ALREADY_EXISTS : error == ERROR_ACCESS_DENIED;
  mutex.owned = mutex.handle && !mutex.held_elsewhere;
  return mutex;
}

bool WaitForInstance(InstanceMutex* mutex, const wchar_t* name,
                     DWORD milliseconds) {
  if (mutex->handle) {
    const DWORD wait = ::WaitForSingleObject(mutex->handle, milliseconds);
    mutex->owned = wait == WAIT_OBJECT_0 || wait == WAIT_ABANDONED;
  } else {
    // It goes with the elevated process that holds it.
    ::Sleep(milliseconds);
    *mutex = OpenInstanceMutex(name);
  }
  return mutex->owned;
}

void ForwardToFirstInstance(InstanceMutex* mutex, const wchar_t* mutex_name,
                            const std::wstring& own_class,
                            const std::function<HWND()>& find_any_copy,
                            const std::string& link) {
  const ULONGLONG deadline = ::GetTickCount64() + kFirstInstanceMilliseconds;
  HWND shown = nullptr;
  do {
    HWND window = ::FindWindowW(own_class.c_str(), nullptr);
    const bool same_copy = window != nullptr;
    if (!window) window = find_any_copy();
    if (window && window != shown) {
      DWORD process_id = 0;
      ::GetWindowThreadProcessId(window, &process_id);
      if (process_id) ::AllowSetForegroundWindow(process_id);
      if (::PostMessageW(window, kGlitchVpnRestoreMessage, 0, 0)) shown = window;
    }
    if (window && (!same_copy || link.empty() || link.size() > kLinkMaxBytes)) {
      return;
    }
    const ULONGLONG now = ::GetTickCount64();
    if (window && now < deadline &&
        SendLink(window, link, static_cast<DWORD>(deadline - now))) {
      return;
    }
  } while (!WaitForInstance(mutex, mutex_name, kPollMilliseconds) &&
           ::GetTickCount64() < deadline);
}

std::optional<std::string> ForwardedLink(const COPYDATASTRUCT* data) {
  if (!data || data->dwData != kLinkCopyData || !data->lpData ||
      data->cbData == 0 || data->cbData > kLinkMaxBytes) {
    return std::nullopt;
  }
  return std::string(static_cast<const char*>(data->lpData), data->cbData);
}

void WaitingLink::Hold(std::string link) {
  if (link != link_ && overtaken_.empty()) overtaken_ = std::move(link_);
  link_ = std::move(link);
}

std::optional<std::string> WaitingLink::Receive(std::string link) {
  if (dart_asked_) return link;
  Hold(std::move(link));
  return std::nullopt;
}

std::string WaitingLink::Take() {
  dart_asked_ = true;
  return std::exchange(link_, std::string());
}

std::string WaitingLink::TakeOvertaken() {
  return std::exchange(overtaken_, std::string());
}

bool WaitingRestore::Receive() {
  if (!drawn_) held_ = true;
  return drawn_;
}

bool WaitingRestore::FirstFrameDrawn() {
  drawn_ = true;
  return std::exchange(held_, false);
}
