// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_REGISTRY_CHANGES_H_
#define RUNNER_REGISTRY_CHANGES_H_

#include <windows.h>

// Tells of changes to a registry key and the keys under it. One thread owns it:
// Windows drops a watch when the thread that asked for it ends.
class RegistryChanges {
 public:
  RegistryChanges(HKEY root, const wchar_t* path) : root_(root), path_(path) {}
  ~RegistryChanges() {
    Close();
    ::CloseHandle(changed_);
  }
  RegistryChanges(const RegistryChanges&) = delete;
  RegistryChanges& operator=(const RegistryChanges&) = delete;

  // Signalled once by the changes since Watch. A wait resets it.
  HANDLE Changed() const { return changed_; }

  // Watches for one more change. Called again after each, before the values are
  // read, it misses none.
  DWORD Watch() {
    DWORD error = key_ ? Ask() : ERROR_INVALID_HANDLE;
    if (!error) return error;
    // The key was deleted, and perhaps made again.
    Close();
    error = ::RegOpenKeyExW(root_, path_, 0, KEY_NOTIFY, &key_);
    return error ? error : Ask();
  }

 private:
  DWORD Ask() {
    return ::RegNotifyChangeKeyValue(
        key_, TRUE, REG_NOTIFY_CHANGE_NAME | REG_NOTIFY_CHANGE_LAST_SET, changed_, TRUE);
  }
  void Close() {
    if (key_) ::RegCloseKey(key_);
    key_ = nullptr;
  }

  const HKEY root_;
  const wchar_t* const path_;
  const HANDLE changed_ = ::CreateEventW(nullptr, FALSE, FALSE, nullptr);
  HKEY key_ = nullptr;
};

#endif  // RUNNER_REGISTRY_CHANGES_H_
