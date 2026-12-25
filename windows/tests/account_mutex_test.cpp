// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "account_mutex.h"

#include <sddl.h>

#include <cstdio>
#include <cstdlib>
#include <cwchar>
#include <iterator>
#include <string>
#include <vector>

namespace {

int failures = 0;

#define EXPECT(condition)                                                     \
  do {                                                                        \
    if (!(condition)) {                                                       \
      ++failures;                                                             \
      std::printf("%s:%d: %s: %s\n", __FILE__, __LINE__, __func__, #condition); \
    }                                                                         \
  } while (false)

constexpr wchar_t kName[] = L"GlitchRunnerTestsAccount";
constexpr wchar_t kGetIt[] = L"--get-it";
constexpr wchar_t kRefusedName[] = L"GlitchRunnerTestsRefused";
constexpr wchar_t kLowName[] = L"GlitchRunnerTestsLow";
// Followed by the event to set once the names are taken.
constexpr wchar_t kTakeLow[] = L"--take-low=";

std::vector<BYTE> OwnAccount() {
  HANDLE token = nullptr;
  ::OpenProcessToken(::GetCurrentProcess(), TOKEN_QUERY, &token);
  DWORD size = 0;
  ::GetTokenInformation(token, TokenUser, nullptr, 0, &size);
  std::vector<BYTE> user(size);
  EXPECT(::GetTokenInformation(token, TokenUser, user.data(), size, &size));
  ::CloseHandle(token);
  return user;
}

PSID SidOf(std::vector<BYTE>& account) {
  return reinterpret_cast<TOKEN_USER*>(account.data())->User.Sid;
}

// The part of the process that AnotherGetsIt starts.
int GetIt() {
  auto account = OwnAccount();
  const HANDLE mutex = OpenAccountMutex(SidOf(account), kName);
  if (!mutex || ::WaitForSingleObject(mutex, 0) != WAIT_OBJECT_0) {
    return EXIT_FAILURE;
  }
  ::ReleaseMutex(mutex);
  return EXIT_SUCCESS;
}

// Whether another process of the account gets the mutex now.
bool AnotherGetsIt() {
  wchar_t executable[MAX_PATH];
  ::GetModuleFileNameW(nullptr, executable, MAX_PATH);
  auto command = L"\"" + std::wstring(executable) + L"\" " + kGetIt;
  STARTUPINFOW startup = {sizeof(startup)};
  PROCESS_INFORMATION process = {};
  if (!::CreateProcessW(executable, command.data(), nullptr, nullptr, FALSE, 0,
                        nullptr, nullptr, &startup, &process)) {
    EXPECT(false);
    return false;
  }
  ::WaitForSingleObject(process.hProcess, INFINITE);
  DWORD code = EXIT_FAILURE;
  ::GetExitCodeProcess(process.hProcess, &code);
  ::CloseHandle(process.hThread);
  ::CloseHandle(process.hProcess);
  return code == EXIT_SUCCESS;
}

void OneAtATimeHoldsIt() {
  auto account = OwnAccount();
  const HANDLE mutex = OpenAccountMutex(SidOf(account), kName);
  EXPECT(mutex != nullptr);
  EXPECT(::WaitForSingleObject(mutex, 0) == WAIT_OBJECT_0);
  EXPECT(!AnotherGetsIt());
  ::ReleaseMutex(mutex);
  EXPECT(AnotherGetsIt());
}

void ItIsNotUnderAGlobalName() {
  auto account = OwnAccount();
  wchar_t* sid = nullptr;
  EXPECT(::ConvertSidToStringSidW(SidOf(account), &sid));
  const std::wstring name = std::wstring(L"Global\\") + kName + L"-" + sid;
  ::LocalFree(sid);
  SECURITY_ATTRIBUTES nobody = {sizeof(nobody)};
  EXPECT(::ConvertStringSecurityDescriptorToSecurityDescriptorW(
      L"D:P", SDDL_REVISION_1, &nobody.lpSecurityDescriptor, nullptr));
  const HANDLE taken = ::CreateMutexW(&nobody, TRUE, name.c_str());
  EXPECT(taken != nullptr);
  EXPECT(AnotherGetsIt());
  ::CloseHandle(taken);
  ::LocalFree(nobody.lpSecurityDescriptor);
}

// A namespace |name| of |account| that lets nobody in. Null where Windows does
// not let this process make it.
HANDLE MakeClosedNamespace(PSID account, const wchar_t* name, bool medium) {
  HANDLE boundary = ::CreateBoundaryDescriptorW(name, 0);
  EXPECT(::AddSIDToBoundaryDescriptor(&boundary, account));
  if (medium) {
    PSID label = nullptr;
    EXPECT(::ConvertStringSidToSidW(L"S-1-16-8192", &label));
    EXPECT(::AddIntegrityLabelToBoundaryDescriptor(&boundary, label));
    ::LocalFree(label);
  }
  SECURITY_ATTRIBUTES nobody = {sizeof(nobody)};
  EXPECT(::ConvertStringSecurityDescriptorToSecurityDescriptorW(
      L"D:P", SDDL_REVISION_1, &nobody.lpSecurityDescriptor, nullptr));
  const HANDLE made = ::CreatePrivateNamespaceW(
      &nobody, boundary, medium ? L"ClosedMedium" : L"Closed");
  ::LocalFree(nobody.lpSecurityDescriptor);
  ::DeleteBoundaryDescriptor(boundary);
  return made;
}

void ARefusedOpenIsTriedAgain() {
  auto account = OwnAccount();
  const HANDLE closed[] = {MakeClosedNamespace(SidOf(account), kRefusedName, false),
                           MakeClosedNamespace(SidOf(account), kRefusedName, true)};
  EXPECT(closed[0] && closed[1]);
  AccountMutex mutex;
  EXPECT(!mutex.Open(SidOf(account), kRefusedName));
  EXPECT(::GetLastError() == ERROR_ACCESS_DENIED);
  EXPECT(!mutex.Open(SidOf(account), kRefusedName));
  EXPECT(::GetLastError() == ERROR_ACCESS_DENIED);
  for (const HANDLE handle : closed) ::ClosePrivateNamespace(handle, 0);
  const HANDLE opened = mutex.Open(SidOf(account), kRefusedName);
  EXPECT(opened != nullptr);
  EXPECT(mutex.Open(SidOf(account), kRefusedName) == opened);
}

// The part of the process that ItIsOfMediumIntegrity starts, which ends it.
int TakeLow(const wchar_t* event) {
  auto account = OwnAccount();
  MakeClosedNamespace(SidOf(account), kLowName, false);
  MakeClosedNamespace(SidOf(account), kLowName, true);
  ::SetEvent(reinterpret_cast<HANDLE>(std::wcstoull(event, nullptr, 10)));
  ::Sleep(INFINITE);
  return EXIT_SUCCESS;
}

void ItIsOfMediumIntegrity() {
  HANDLE own = nullptr;
  HANDLE low = nullptr;
  EXPECT(::OpenProcessToken(::GetCurrentProcess(), MAXIMUM_ALLOWED, &own));
  EXPECT(::DuplicateTokenEx(own, MAXIMUM_ALLOWED, nullptr, SecurityImpersonation,
                            TokenPrimary, &low));
  PSID label = nullptr;
  EXPECT(::ConvertStringSidToSidW(L"S-1-16-4096", &label));
  TOKEN_MANDATORY_LABEL level = {{label, SE_GROUP_INTEGRITY}};
  EXPECT(::SetTokenInformation(low, TokenIntegrityLevel, &level,
                               sizeof(level) + ::GetLengthSid(label)));
  SECURITY_ATTRIBUTES inherited = {sizeof(inherited), nullptr, TRUE};
  const HANDLE taken = ::CreateEventW(&inherited, TRUE, FALSE, nullptr);
  wchar_t executable[MAX_PATH];
  ::GetModuleFileNameW(nullptr, executable, MAX_PATH);
  auto command = L"\"" + std::wstring(executable) + L"\" " + kTakeLow +
                 std::to_wstring(reinterpret_cast<ULONG_PTR>(taken));
  STARTUPINFOW startup = {sizeof(startup)};
  PROCESS_INFORMATION process = {};
  const bool started = ::CreateProcessAsUserW(
      low, executable, command.data(), nullptr, nullptr, TRUE, 0, nullptr, nullptr,
      &startup, &process);
  EXPECT(started);
  if (started) {
    EXPECT(::WaitForSingleObject(taken, 10000) == WAIT_OBJECT_0);
    auto account = OwnAccount();
    EXPECT(OpenAccountMutex(SidOf(account), kLowName) != nullptr);
    ::TerminateProcess(process.hProcess, EXIT_SUCCESS);
    ::CloseHandle(process.hThread);
    ::CloseHandle(process.hProcess);
  }
  ::CloseHandle(taken);
  ::LocalFree(label);
  ::CloseHandle(low);
  ::CloseHandle(own);
}

// This process stands for the other account: the SID is nobody's here.
void ItIsItsAccountsOnly() {
  PSID other = nullptr;
  EXPECT(::ConvertStringSidToSidW(L"S-1-5-21-1-2-3-1001", &other));
  const HANDLE mutex = OpenAccountMutex(other, kName);
  EXPECT(mutex == nullptr);
  EXPECT(::GetLastError() == ERROR_ACCESS_DENIED);
  if (mutex) ::CloseHandle(mutex);
  ::LocalFree(other);
}

}  // namespace

int wmain(int count, wchar_t** arguments) {
  if (count == 2 && std::wstring(arguments[1]) == kGetIt) return GetIt();
  constexpr size_t kPrefix = std::size(kTakeLow) - 1;
  if (count == 2 && std::wcsncmp(arguments[1], kTakeLow, kPrefix) == 0) {
    return TakeLow(arguments[1] + kPrefix);
  }
  OneAtATimeHoldsIt();
  ItIsNotUnderAGlobalName();
  ItIsItsAccountsOnly();
  ARefusedOpenIsTriedAgain();
  ItIsOfMediumIntegrity();
  std::printf(failures ? "%d failed\n" : "All passed\n", failures);
  return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
