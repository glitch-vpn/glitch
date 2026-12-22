// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#ifndef RUNNER_SYSTEM_PROXY_H_
#define RUNNER_SYSTEM_PROXY_H_

#include <windows.h>

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <vector>

constexpr int kLargestPort = 65535;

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

  bool operator==(const ProxySetting& other) const {
    return flags == other.flags && server == other.server &&
           exceptions == other.exceptions && script == other.script;
  }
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

enum class ProcessState {
  kRunning,
  kEnded,
  kUnknown,  // It may not be opened, or Windows did not answer.
};

// What stood before this app pointed Windows at itself.
struct SavedProxy {
  int port = 0;  // 0 when the record is too damaged to tell.
  ProcessIdentity owner;
  // The default connection first. Empty when the record is damaged.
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

// Which restore a one-time sign-in entry runs.
enum class SignInRestore {
  kFirst,  // Arranges one more sign-in if it fails.
  kLast,
};

// Where one account's SavedProxy is kept, with the one-time sign-in entry that
// puts it back after a power cut. Each write is on the disk when it answers.
class SavedProxyStore {
 public:
  virtual ~SavedProxyStore() = default;
  // nullopt with ERROR_SUCCESS when there is no record. An error says nothing of
  // whether there is one.
  virtual DWORD Read(std::optional<SavedProxy>* saved) = 0;
  // Writes the record, then a sign-in entry of this executable, kFirst.
  virtual DWORD Write(const SavedProxy& saved) = 0;
  virtual void Forget() = 0;
  // Whether the account has stayed signed in since the record was written. Also
  // when that cannot be read.
  virtual bool IsOfThisSignIn() = 0;
  virtual bool HasSignInEntry() = 0;
  virtual DWORD WriteSignInEntry(const std::wstring& executable,
                                 SignInRestore restore) = 0;
};

class ProxyHost {
 public:
  virtual ~ProxyHost() = default;
  // nullopt when Windows cannot say.
  virtual std::optional<std::vector<std::wstring>> DialUpConnections() = 0;
  virtual bool RunsInAnotherAccount() = 0;
  // Also when Windows cannot say, and so SettingsArePerMachine.
  virtual bool PolicyForbids() = 0;
  // By policy the account's own settings are not in use, nor read or written.
  virtual bool SettingsArePerMachine() = 0;
  // Whether a program answers at 127.0.0.1:|port|. Also when Windows cannot say.
  virtual bool PortIsServed(int port) = 0;
  virtual ProcessIdentity Self() = 0;
  virtual ProcessState StateOf(const ProcessIdentity& process) = 0;
  // Empty when the process does not run or may not be opened.
  virtual std::wstring ExecutableOf(const ProcessIdentity& process) = 0;
  // Starts the process that watches this one, once in this one's life. It can
  // take seconds.
  virtual DWORD StartWatcher() = 0;
  // Starts the process that calls KeepSignInEntry once this one ends.
  virtual void StartSignInEntryKeeper() = 0;
  // False when it cannot tell that the process ended.
  virtual bool WaitForEnd(const ProcessIdentity& process) = 0;
  virtual void PauseBeforeRetry() = 0;
  // The Windows session is ending: nothing may be pointed any more.
  virtual bool SessionEnds() = 0;
  // Keeps every other process of the account out of the record while the result
  // lives. Null when another kept its turn for too long.
  virtual std::shared_ptr<void> TakeTurn() = 0;
};

class SystemProxy {
 public:
  SystemProxy(ProxySettings& settings, SavedProxyStore& saved, ProxyHost& host)
      : settings_(settings), saved_(saved), host_(host) {}

  // Points every connection at 127.0.0.1:|port|, saving first what stands there.
  // A refusal (kAnotherAccount, kPolicyForbids) touches nothing, an earlier
  // point included. At the port it already points at it writes nothing, and
  // kNotOurs says that another changed the setting since.
  ProxyResult Point(int port);

  // Puts back what Point saved, unless the process that pointed still runs and
  // is not this one. kNotOurs: the default connection was changed by another
  // since, and is left as it stands. After kFailed the record stays, and after
  // kPolicyForbids, which SettingsArePerMachine gives.
  ProxyResult Restore();

  // Whether another changed the default connection's setting since the point that
  // stands. Said once for a change, a point's kNotOurs included. nullopt when the
  // setting cannot be read.
  std::optional<bool> TakenSincePoint();

  // Whether a point stands, and nobody was found to have changed its setting.
  bool HoldsSetting() const { return pointed_port_ && !taken_told_; }

  // Waits for |app| to end, then restores what it left; nothing while it still
  // runs, as an elevated one can. It waits even with
  // nothing saved: a later point of the same process relies on it.
  void Watch(const ProcessIdentity& app);

  // Restore, run by the sign-in entry, which Windows has deleted by then. While
  // a record is left, another process sees to a new entry.
  ProxyResult RestoreAtSignIn();

  // Writes the sign-in entry again once |sign_in|, the process it ran, has ended,
  // if a record is still there.
  void KeepSignInEntry(const ProcessIdentity& sign_in);

 private:
  // Whether the record's |owner| runs, as far as anybody can tell.
  bool MayRun(const ProcessIdentity& owner);
  using OwnerTest = std::function<bool(const ProcessIdentity& owner)>;
  ProxyResult RestoreWhere(const OwnerTest& may_restore);
  // Points |before.connection|, unless its setting is no longer |before|'s.
  DWORD PointConnection(const ConnectionProxy& before, int port);

  ProxySettings& settings_;
  SavedProxyStore& saved_;
  ProxyHost& host_;
  // From a point that succeeded to the next restore.
  std::optional<int> pointed_port_;
  bool taken_told_ = false;
};

// The record as text lines, none of them empty: one REG_MULTI_SZ value, so it is
// written whole or not at all.
std::vector<std::wstring> LinesFromSavedProxy(const SavedProxy& saved);
// Any line missing, changed or added is damage.
SavedProxy SavedProxyFromLines(const std::vector<std::wstring>& lines);

#endif  // RUNNER_SYSTEM_PROXY_H_
