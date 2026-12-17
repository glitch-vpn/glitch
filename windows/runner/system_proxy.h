// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_SYSTEM_PROXY_H_
#define RUNNER_SYSTEM_PROXY_H_

#include <windows.h>

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <vector>

// Who points Windows at this app's proxy and who puts the person's own setting
// back: docs/map/platform.md, *The system proxy*. The decisions are here, over
// interfaces a test fakes (windows/tests/system_proxy_test.cpp); Windows itself
// is behind them in system_proxy_windows.cpp.

// One connection's proxy setting, the fields INTERNET_PER_CONN_* names.
struct ProxySetting {
  DWORD flags = 0;  // PROXY_TYPE_*
  std::wstring server;
  std::wstring exceptions;
  std::wstring script;
};

struct ConnectionProxy {
  std::wstring connection;  // A dial-up connection's name; empty for the default.
  ProxySetting setting;
};

// A process id is used again once its process ends, so the start time goes with it.
struct ProcessIdentity {
  DWORD id = 0;
  std::uint64_t started = 0;

  bool operator==(const ProcessIdentity& other) const {
    return id == other.id && started == other.started;
  }
};

// What stood before this app pointed Windows at itself.
struct SavedProxy {
  std::vector<int> ports;  // Two only while a new port is being written.
  ProcessIdentity owner;
  std::vector<ConnectionProxy> connections;
};

enum class ProxyOutcome { kDone, kNotOurs, kPolicyForbids, kAnotherAccount, kFailed };

struct ProxyResult {
  ProxyOutcome outcome = ProxyOutcome::kDone;
  DWORD error = ERROR_SUCCESS;  // For kFailed.
};

// The proxy settings of one Windows account. Each call answers a Win32 error.
class ProxySettings {
 public:
  virtual ~ProxySettings() = default;
  virtual DWORD Read(const std::wstring& connection, ProxySetting* setting) = 0;
  virtual DWORD Write(const std::wstring& connection,
                      const ProxySetting& setting) = 0;
  // Tells running programs to read the settings again.
  virtual void Announce() = 0;
};

// Where one account's SavedProxy is kept, with the one-time sign-in entry that
// puts it back after a power cut.
class SavedProxyStore {
 public:
  virtual ~SavedProxyStore() = default;
  virtual std::optional<SavedProxy> Read() = 0;
  virtual DWORD Write(const SavedProxy& saved) = 0;
  virtual void Forget() = 0;
};

class ProxyHost {
 public:
  virtual ~ProxyHost() = default;
  // nullopt when Windows cannot say.
  virtual std::optional<std::vector<std::wstring>> DialUpConnections() = 0;
  virtual bool RunsInAnotherAccount() = 0;
  virtual bool PolicyForbids() = 0;
  virtual ProcessIdentity Self() = 0;
  virtual bool IsRunning(const ProcessIdentity& process) = 0;
  // Starts the process that watches this one, unless it already runs.
  virtual DWORD StartWatcher() = 0;
  virtual void WaitForEnd(const ProcessIdentity& process) = 0;
  virtual void PauseBeforeRetry() = 0;
  // Keeps every other process of the app out of Point and Restore while the
  // result lives.
  virtual std::shared_ptr<void> TakeTurn() = 0;
};

class SystemProxy {
 public:
  SystemProxy(ProxySettings& settings, SavedProxyStore& saved, ProxyHost& host)
      : settings_(settings), saved_(saved), host_(host) {}

  // Points every connection at 127.0.0.1:|port|, saving first what stands there.
  ProxyResult Point(int port);

  // Puts back what Point saved, unless the process that pointed still runs and
  // is not this one. kNotOurs: the default connection was changed by another
  // since, and is left as it stands.
  ProxyResult Restore();

  // Restores once |app| ends without having restored. It waits for |app| even
  // with nothing saved: a later point of the same process relies on it.
  void Watch(const ProcessIdentity& app);

 private:
  ProxySettings& settings_;
  SavedProxyStore& saved_;
  ProxyHost& host_;
};

// The record as text lines, none of them empty: one REG_MULTI_SZ value, so it is
// written whole or not at all.
std::vector<std::wstring> LinesFromSavedProxy(const SavedProxy& saved);
std::optional<SavedProxy> SavedProxyFromLines(const std::vector<std::wstring>& lines);

#endif  // RUNNER_SYSTEM_PROXY_H_
