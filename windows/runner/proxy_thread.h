// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_PROXY_THREAD_H_
#define RUNNER_PROXY_THREAD_H_

#include <windows.h>

#include <deque>
#include <functional>
#include <mutex>
#include <utility>

#include "registry_changes.h"
#include "system_proxy.h"

// What the system proxy's one thread does: runs what it is given, in order, and
// between two calls looks whether another program changed the setting. One thread
// calls RunOnce over and over; Post is for any.
class ProxyThread {
 public:
  // The setting is kept under |path| of |root|. A look that could not be made whole
  // is made again |look_again_milliseconds| later.
  ProxyThread(SystemProxy& proxy, HKEY root, const wchar_t* path,
              DWORD look_again_milliseconds,
              HANDLE posted = ::CreateEventW(nullptr, FALSE, FALSE, nullptr))
      : proxy_(proxy),
        look_again_milliseconds_(look_again_milliseconds),
        posted_(posted),
        changes_(root, path) {}

  void Post(std::function<void()> call) {
    {
      std::lock_guard<std::mutex> lock(mutex_);
      calls_.push_back(std::move(call));
    }
    ::SetEvent(posted_);
  }

  // Both on this thread, as is the call of |taken|.
  void Listen(std::function<void()> taken) { taken_ = std::move(taken); }
  void WatchSetting() {
    if (!watched_) watched_ = changes_.Watch() == ERROR_SUCCESS;
  }

  // Waits for a call, a change or a look that is owed, and sees to it.
  void RunOnce() {
    const HANDLE events[] = {posted_, changes_.Changed()};
    const bool look_owed = proxy_.HoldsSetting() && (!watched_ || unread_);
    const DWORD wait = ::WaitForMultipleObjects(
        2, events, FALSE, look_owed ? look_again_milliseconds_ : INFINITE);
    // Windows refused an event, now or when it was made: the calls and the setting
    // are looked at by the clock instead.
    if (wait == WAIT_FAILED) ::Sleep(kFailedWaitMilliseconds);
    if (wait == WAIT_FAILED || wait == WAIT_OBJECT_0) {
      while (const auto call = NextCall()) call();
    }
    if (wait == WAIT_OBJECT_0) return;
    if (wait == WAIT_OBJECT_0 + 1) watched_ = false;
    // Before the setting is read, so that no change after it is missed.
    WatchSetting();
    const auto taken = proxy_.TakenSincePoint();
    unread_ = !taken;
    if (taken.value_or(false) && taken_) taken_();
  }

 private:
  static constexpr DWORD kFailedWaitMilliseconds = 250;

  std::function<void()> NextCall() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (calls_.empty()) return nullptr;
    auto call = std::move(calls_.front());
    calls_.pop_front();
    return call;
  }

  SystemProxy& proxy_;
  const DWORD look_again_milliseconds_;
  std::mutex mutex_;
  std::deque<std::function<void()>> calls_;
  const HANDLE posted_;
  RegistryChanges changes_;
  bool watched_ = false;
  bool unread_ = false;  // The setting could not be read since it changed.
  std::function<void()> taken_;
};

#endif  // RUNNER_PROXY_THREAD_H_
