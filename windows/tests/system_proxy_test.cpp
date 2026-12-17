// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include "system_proxy.h"

#include <wininet.h>

#include <cstdio>
#include <functional>
#include <map>
#include <set>

// Outside the unnamed namespace, where std::map's own comparison finds it.
static bool operator==(const ProxySetting& left, const ProxySetting& right) {
  return left.flags == right.flags && left.server == right.server &&
         left.exceptions == right.exceptions && left.script == right.script;
}

namespace {

int failures = 0;

#define EXPECT(condition)                                                     \
  do {                                                                        \
    if (!(condition)) {                                                       \
      ++failures;                                                             \
      std::printf("%s:%d: %s: %s\n", __FILE__, __LINE__, __func__, #condition); \
    }                                                                         \
  } while (false)

using Connections = std::map<std::wstring, ProxySetting>;

constexpr int kPort = 10808;
constexpr int kNextPort = 10809;
constexpr int kEveryStep = 1000;
const ProcessIdentity kApp = {100, 1};
const ProcessIdentity kOtherCopy = {200, 2};
const ProcessIdentity kWatcher = {300, 3};
const ProcessIdentity kNextStart = {400, 4};

const ProxySetting kDirect = {PROXY_TYPE_DIRECT};
const ProxySetting kOffice = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                              L"proxy.office.example:3128", L"*.office.example", L""};
const ProxySetting kScriptAndDetection = {
    PROXY_TYPE_DIRECT | PROXY_TYPE_AUTO_PROXY_URL | PROXY_TYPE_AUTO_DETECT,
    L"switched-off.example:8080", L"", L"http://wpad.office.example/proxy.pac"};

// One Windows account, the record in its registry and the processes running,
// shared by every process a test plays.
struct FakeWindows {
  Connections connections = {{L"", kOffice}, {L"Office VPN", kScriptAndDetection}};
  std::vector<std::wstring> dial_up = {L"Office VPN"};
  std::optional<SavedProxy> saved;
  std::set<DWORD> running;
  bool another_account = false;
  bool policy_forbids = false;
  bool watcher_fails = false;
  int watcher_starts = 0;
  int announcements = 0;
  std::wstring refuses_writes_to = L"none";
  bool ignores_writes = false;
  bool dial_up_unlisted = false;
};

// What one process can do to it. After |steps| changes the process is dead, and
// nothing it goes on to do reaches Windows.
class FakeProcess : public ProxySettings, public SavedProxyStore, public ProxyHost {
 public:
  FakeProcess(FakeWindows& windows, ProcessIdentity self, int steps = kEveryStep)
      : windows_(windows), self_(self), steps_(steps) {
    windows_.running.insert(self.id);
  }
  ~FakeProcess() override { windows_.running.erase(self_.id); }

  ProxyResult Point(int port) { return SystemProxy(*this, *this, *this).Point(port); }
  ProxyResult Restore() { return SystemProxy(*this, *this, *this).Restore(); }
  void Watch() { SystemProxy(*this, *this, *this).Watch(kApp); }
  bool Died() const { return steps_ < 0; }

  DWORD Read(const std::wstring& connection, ProxySetting* setting) override {
    const auto found = windows_.connections.find(connection);
    if (found == windows_.connections.end()) return ERROR_FILE_NOT_FOUND;
    *setting = found->second;
    return ERROR_SUCCESS;
  }
  DWORD Write(const std::wstring& connection, const ProxySetting& setting) override {
    if (connection == windows_.refuses_writes_to) return ERROR_ACCESS_DENIED;
    if (Acts() && !windows_.ignores_writes) windows_.connections[connection] = setting;
    return ERROR_SUCCESS;
  }
  void Announce() override { ++windows_.announcements; }

  std::optional<SavedProxy> Read() override {
    if (!windows_.saved) return std::nullopt;
    // Through the text it is kept as.
    return SavedProxyFromLines(LinesFromSavedProxy(*windows_.saved));
  }
  DWORD Write(const SavedProxy& saved) override {
    if (Acts()) windows_.saved = saved;
    return ERROR_SUCCESS;
  }
  void Forget() override {
    if (Acts()) windows_.saved.reset();
  }

  std::optional<std::vector<std::wstring>> DialUpConnections() override {
    if (windows_.dial_up_unlisted) return std::nullopt;
    return windows_.dial_up;
  }
  bool RunsInAnotherAccount() override { return windows_.another_account; }
  bool PolicyForbids() override { return windows_.policy_forbids; }
  ProcessIdentity Self() override { return self_; }
  bool IsRunning(const ProcessIdentity& process) override {
    return windows_.running.count(process.id) != 0;
  }
  DWORD StartWatcher() override {
    if (windows_.watcher_fails) return ERROR_NOT_ENOUGH_MEMORY;
    ++windows_.watcher_starts;
    return ERROR_SUCCESS;
  }
  void WaitForEnd(const ProcessIdentity& process) override {
    waited_for.push_back(process.id);
    if (on_end) on_end();
    windows_.running.erase(process.id);
  }
  void PauseBeforeRetry() override { ++pauses; }
  std::shared_ptr<void> TakeTurn() override { return nullptr; }

  std::vector<DWORD> waited_for;
  std::function<void()> on_end;
  int pauses = 0;

 private:
  bool Acts() { return --steps_ >= 0; }

  FakeWindows& windows_;
  ProcessIdentity self_;
  int steps_;
};

bool IsOurs(const ProxySetting& setting, int port) {
  return setting.flags == (PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY) &&
         setting.server == L"127.0.0.1:" + std::to_wstring(port) &&
         setting.exceptions.find(L"<local>;") == 0 && setting.script.empty();
}

void PointSavesEveryConnectionAndRestorePutsItBack() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);

  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
  EXPECT(IsOurs(windows.connections[L""], kPort));
  EXPECT(IsOurs(windows.connections[L"Office VPN"], kPort));
  EXPECT(windows.watcher_starts == 1);
  EXPECT(windows.announcements == 1);

  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
  EXPECT(!windows.saved);
  EXPECT(windows.announcements == 2);
}

void RestoreWithNothingSavedChangesNothing() {
  FakeWindows windows;
  const auto before = windows.connections;
  EXPECT(FakeProcess(windows, kApp).Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
  EXPECT(windows.announcements == 0);
}

void SecondPointKeepsWhatTheFirstSaved() {
  for (const int port : {kPort, kNextPort}) {
    FakeWindows windows;
    const auto before = windows.connections;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    EXPECT(app.Point(port).outcome == ProxyOutcome::kDone);
    EXPECT(IsOurs(windows.connections[L""], port));
    EXPECT(windows.saved->ports == std::vector<int>{port});
    app.Restore();
    EXPECT(windows.connections == before);
  }
}

void AnotherCopyDoesNotTakeTheFirstsAddressForThePersons() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess first(windows, kApp);
  FakeProcess second(windows, kOtherCopy);
  first.Point(kPort);
  second.Point(kNextPort);

  EXPECT(first.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(IsOurs(windows.connections[L""], kNextPort));
  EXPECT(second.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
}

void RestoreLeavesWhatAnotherClientSetSince() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  const ProxySetting theirs = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                               L"127.0.0.1:2080", L"<local>", L""};
  windows.connections[L""] = theirs;

  EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.connections[L""] == theirs);
  EXPECT(windows.connections[L"Office VPN"] == kScriptAndDetection);
  EXPECT(!windows.saved);
}

void PointAfterAnotherClientSavesThatClientsSetting() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  const ProxySetting theirs = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                               L"127.0.0.1:2080", L"<local>", L""};
  windows.connections[L""] = theirs;
  app.Point(kPort);
  app.Restore();
  EXPECT(windows.connections[L""] == theirs);
  EXPECT(windows.connections[L"Office VPN"] == kScriptAndDetection);
}

void RestoreLeavesAProxyThePersonSwitchedOff() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.connections[L""].flags = PROXY_TYPE_DIRECT;
  const auto off = windows.connections[L""];
  EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.connections[L""] == off);
}

void RestoreKeepsAScriptOrDetectionTurnedOnSince() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  auto& now = windows.connections[L""];
  now.flags |= PROXY_TYPE_AUTO_PROXY_URL | PROXY_TYPE_AUTO_DETECT;
  now.script = L"http://new.example/proxy.pac";

  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  const ProxySetting expected = {kOffice.flags | PROXY_TYPE_AUTO_PROXY_URL |
                                     PROXY_TYPE_AUTO_DETECT,
                                 kOffice.server, kOffice.exceptions,
                                 L"http://new.example/proxy.pac"};
  EXPECT(windows.connections[L""] == expected);
}

void AddressWindowsRewroteIsStillOurs() {
  for (const wchar_t* server :
       {L"http://127.0.0.1:10808", L"http://127.0.0.1:10808/",
        L"http=127.0.0.1:10808;https=127.0.0.1:10808",
        L"ftp=files.example:21 https=http://127.0.0.1:10808"}) {
    FakeWindows windows;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    windows.connections[L""].server = server;
    EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
    EXPECT(windows.connections[L""] == kOffice);
  }
  for (const wchar_t* server :
       {L"127.0.0.1:1080", L"127.0.0.1:108080", L"10.127.0.0.1:10808"}) {
    FakeWindows windows;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    windows.connections[L""].server = server;
    EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
  }
}

void DeadAddressAtOurPortIsNotSavedAsThePersons() {
  FakeWindows windows;
  windows.connections[L""] = {
      PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY | PROXY_TYPE_AUTO_DETECT,
      L"127.0.0.1:10808", L"<local>", L""};
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  app.Restore();
  const ProxySetting expected = {PROXY_TYPE_DIRECT | PROXY_TYPE_AUTO_DETECT};
  EXPECT(windows.connections[L""] == expected);
}

void RefusalChangesNothing() {
  const auto refused = [](FakeWindows windows, ProxyOutcome outcome) {
    const auto before = windows.connections;
    FakeProcess app(windows, kApp);
    EXPECT(app.Point(kPort).outcome == outcome);
    EXPECT(windows.connections == before);
    EXPECT(!windows.saved);
  };
  FakeWindows another_account;
  another_account.another_account = true;
  refused(another_account, ProxyOutcome::kAnotherAccount);
  FakeWindows policy;
  policy.policy_forbids = true;
  refused(policy, ProxyOutcome::kPolicyForbids);
  FakeWindows no_watcher;
  no_watcher.watcher_fails = true;
  refused(no_watcher, ProxyOutcome::kFailed);
  FakeWindows no_dial_up_write;
  no_dial_up_write.refuses_writes_to = L"Office VPN";
  refused(no_dial_up_write, ProxyOutcome::kFailed);
  FakeWindows overruled;
  overruled.ignores_writes = true;
  refused(overruled, ProxyOutcome::kFailed);
}

void RefusedSecondPointPutsThePersonsSettingBack() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.policy_forbids = true;
  EXPECT(app.Point(kNextPort).outcome == ProxyOutcome::kPolicyForbids);
  EXPECT(windows.connections == before);
}

void FailedRestoreKeepsTheRecordForTheNextTry() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.refuses_writes_to = L"";
  const auto result = app.Restore();
  EXPECT(result.outcome == ProxyOutcome::kFailed);
  EXPECT(result.error == ERROR_ACCESS_DENIED);
  EXPECT(windows.saved.has_value());
  windows.refuses_writes_to = L"none";
  app.Restore();
  EXPECT(windows.connections == before);
}

void DeletedDialUpConnectionDoesNotHoldTheRecord() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.connections.erase(L"Office VPN");
  windows.dial_up.clear();
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(!windows.saved);
}

void ExceptionsEditedSinceStayAfterARestore() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.connections[L""].exceptions = L"*.office.example;intranet";
  app.Restore();
  auto expected = kOffice;
  expected.exceptions = L"*.office.example;intranet";
  EXPECT(windows.connections[L""] == expected);
}

void UnlistedDialUpConnectionsDoNotCountAsDeleted() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.refuses_writes_to = L"Office VPN";
  windows.dial_up_unlisted = true;
  EXPECT(app.Restore().outcome == ProxyOutcome::kFailed);
  EXPECT(windows.saved.has_value());
  windows.refuses_writes_to = L"none";
  windows.dial_up_unlisted = false;
  app.Restore();
  EXPECT(windows.connections == before);
}

void WindowsIsToldAgainWhenAnEarlierRestoreWasCutShort() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.announcements = 0;
  // Everything is back already, but the record was still there when the app died.
  windows.connections = {{L"", kOffice}, {L"Office VPN", kScriptAndDetection}};
  EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.announcements == 1);
}

// The promise that matters most: wherever the app dies, the next process finds
// enough to give the person's setting back.
void DeathAtAnyStepIsPutRight() {
  for (const bool points_twice : {false, true}) {
    for (const bool restores : {false, true}) {
      bool died = true;
      for (int steps = 0; died; ++steps) {
        FakeWindows windows;
        const auto before = windows.connections;
        {
          FakeProcess app(windows, kApp, steps);
          app.Point(kPort);
          if (points_twice) app.Point(kNextPort);
          if (restores) app.Restore();
          died = app.Died();
        }
        FakeProcess next(windows, kNextStart);
        EXPECT(next.Restore().outcome != ProxyOutcome::kFailed);
        EXPECT(windows.connections == before);
        EXPECT(!windows.saved);
      }
    }
  }
}

void StartLeavesARunningCopyAlone() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  FakeProcess next(windows, kNextStart);
  EXPECT(next.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(IsOurs(windows.connections[L""], kPort));
  EXPECT(windows.saved.has_value());
}

void WatcherRestoresWhenTheAppEnds() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  FakeProcess watcher(windows, kWatcher);
  watcher.Watch();
  EXPECT(watcher.waited_for == std::vector<DWORD>{kApp.id});
  EXPECT(windows.connections == before);
}

void WatcherGoesOnToTheCopyThatPointedSince() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  FakeProcess other(windows, kOtherCopy);
  FakeProcess watcher(windows, kWatcher);
  watcher.on_end = [&] {
    if (watcher.waited_for.size() == 1) other.Point(kNextPort);
  };
  watcher.Watch();
  EXPECT(watcher.waited_for == (std::vector<DWORD>{kApp.id, kOtherCopy.id}));
  EXPECT(windows.connections == before);
}

void WatcherDoesNothingAfterTheAppRestored() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  FakeProcess watcher(windows, kWatcher);
  watcher.on_end = [&] {
    app.Restore();
    windows.connections[L""] = kDirect;
  };
  watcher.Watch();
  EXPECT(windows.connections[L""] == kDirect);
}

void WatcherOfAnAppThatPointsAgainStillRestores() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  app.Restore();
  FakeProcess watcher(windows, kWatcher);
  watcher.on_end = [&] { app.Point(kPort); };
  watcher.Watch();
  EXPECT(windows.connections == before);
  EXPECT(!windows.saved);
}

void WatcherGivesUpAfterAFewFailures() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  windows.refuses_writes_to = L"";
  FakeProcess watcher(windows, kWatcher);
  watcher.Watch();
  EXPECT(watcher.pauses == 4);
  EXPECT(windows.saved.has_value());
}

void UnreadableRecordIsNoRecord() {
  EXPECT(!SavedProxyFromLines({}));
  EXPECT(!SavedProxyFromLines({L"port=10808"}));
  EXPECT(!SavedProxyFromLines({L"port=10808", L"flags=1", L"connection="}));
  EXPECT(!SavedProxyFromLines({L"nonsense"}));
}

}  // namespace

int main() {
  PointSavesEveryConnectionAndRestorePutsItBack();
  RestoreWithNothingSavedChangesNothing();
  SecondPointKeepsWhatTheFirstSaved();
  AnotherCopyDoesNotTakeTheFirstsAddressForThePersons();
  RestoreLeavesWhatAnotherClientSetSince();
  PointAfterAnotherClientSavesThatClientsSetting();
  RestoreLeavesAProxyThePersonSwitchedOff();
  RestoreKeepsAScriptOrDetectionTurnedOnSince();
  AddressWindowsRewroteIsStillOurs();
  DeadAddressAtOurPortIsNotSavedAsThePersons();
  RefusalChangesNothing();
  RefusedSecondPointPutsThePersonsSettingBack();
  FailedRestoreKeepsTheRecordForTheNextTry();
  DeletedDialUpConnectionDoesNotHoldTheRecord();
  ExceptionsEditedSinceStayAfterARestore();
  UnlistedDialUpConnectionsDoNotCountAsDeleted();
  WindowsIsToldAgainWhenAnEarlierRestoreWasCutShort();
  DeathAtAnyStepIsPutRight();
  StartLeavesARunningCopyAlone();
  WatcherRestoresWhenTheAppEnds();
  WatcherGoesOnToTheCopyThatPointedSince();
  WatcherDoesNothingAfterTheAppRestored();
  WatcherOfAnAppThatPointsAgainStillRestores();
  WatcherGivesUpAfterAFewFailures();
  UnreadableRecordIsNoRecord();
  std::printf(failures ? "%d failed\n" : "All passed\n", failures);
  return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
