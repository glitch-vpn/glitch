// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_ACCOUNT_MUTEX_H_
#define RUNNER_ACCOUNT_MUTEX_H_

#include <windows.h>

#include <mutex>

// The mutex |name| of |account|, one for all its processes, in every session,
// elevated or not. Null with the error in GetLastError. It is in a namespace that
// Windows opens only to |account|, at medium integrity or above. The namespace
// stays open until the process ends, since a process that comes later finds it
// only while somebody keeps it: keep the mutex, as AccountMutex does.
HANDLE OpenAccountMutex(PSID account, const wchar_t* name);

// Keeps the mutex from the first time it opens. From any thread.
class AccountMutex {
 public:
  // Null while it does not open; the next call tries again.
  HANDLE Open(PSID account, const wchar_t* name);

 private:
  std::mutex opening_;
  HANDLE mutex_ = nullptr;
};

#endif  // RUNNER_ACCOUNT_MUTEX_H_
