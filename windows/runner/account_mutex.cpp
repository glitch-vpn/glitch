// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "account_mutex.h"

#include <sddl.h>

#include <atomic>
#include <string>

namespace {

// The namespace |name| that only a process of |account|, of medium integrity or
// above, can open or make. |prefix| is what this process calls it by.
HANDLE OpenAccountNamespace(PSID account, const wchar_t* name,
                            SECURITY_ATTRIBUTES* attributes, std::wstring* prefix) {
  // Windows keeps the prefix of an open that failed.
  static std::atomic<int> attempts = 0;
  BYTE medium[SECURITY_MAX_SID_SIZE];
  DWORD size = sizeof(medium);
  if (!::CreateWellKnownSid(WinMediumLabelSid, nullptr, medium, &size)) return nullptr;
  HANDLE boundary = ::CreateBoundaryDescriptorW(name, 0);
  if (!boundary) return nullptr;
  HANDLE opened = nullptr;
  if (::AddSIDToBoundaryDescriptor(&boundary, account) &&
      ::AddIntegrityLabelToBoundaryDescriptor(&boundary, medium)) {
    // Between the two calls the last process that kept it may end.
    for (int attempt = 0; attempt < 3 && !opened; ++attempt) {
      *prefix = name + std::to_wstring(++attempts);
      opened = ::CreatePrivateNamespaceW(attributes, boundary, prefix->c_str());
      if (opened || ::GetLastError() != ERROR_ALREADY_EXISTS) break;
      *prefix = name + std::to_wstring(++attempts);
      opened = ::OpenPrivateNamespaceW(boundary, prefix->c_str());
    }
  }
  const DWORD error = ::GetLastError();
  ::DeleteBoundaryDescriptor(boundary);
  ::SetLastError(error);
  return opened;
}

}  // namespace

HANDLE OpenAccountMutex(PSID account, const wchar_t* name) {
  wchar_t* sid = nullptr;
  if (!::ConvertSidToStringSidW(account, &sid)) return nullptr;
  // At the integrity of an ordinary process: an elevated one would otherwise
  // leave the account's others out.
  const auto access = std::wstring(L"D:P(A;;GA;;;") + sid + L")S:(ML;;NW;;;ME)";
  ::LocalFree(sid);
  SECURITY_ATTRIBUTES attributes = {sizeof(attributes)};
  if (!::ConvertStringSecurityDescriptorToSecurityDescriptorW(
          access.c_str(), SDDL_REVISION_1, &attributes.lpSecurityDescriptor, nullptr)) {
    return nullptr;
  }
  HANDLE mutex = nullptr;
  std::wstring prefix;
  const HANDLE opened = OpenAccountNamespace(account, name, &attributes, &prefix);
  if (opened) {
    mutex = ::CreateMutexExW(&attributes, (prefix + L"\\Mutex").c_str(), 0,
                             SYNCHRONIZE | MUTEX_MODIFY_STATE);
  }
  const DWORD error = ::GetLastError();
  if (opened && !mutex) ::ClosePrivateNamespace(opened, 0);
  ::LocalFree(attributes.lpSecurityDescriptor);
  ::SetLastError(error);
  return mutex;
}

HANDLE AccountMutex::Open(PSID account, const wchar_t* name) {
  const std::lock_guard<std::mutex> lock(opening_);
  if (!mutex_) mutex_ = OpenAccountMutex(account, name);
  return mutex_;
}
