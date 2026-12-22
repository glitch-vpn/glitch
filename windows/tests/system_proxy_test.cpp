// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// First: it brings winsock2.h, which has to come before windows.h.
#include "port_listeners.h"

#include "system_proxy.h"

#include "proxy_thread.h"
#include "registry_changes.h"

#include <wininet.h>

#include <crtdbg.h>

#include <algorithm>
#include <cstdio>
#include <functional>
#include <initializer_list>
#include <map>
#include <set>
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

using Connections = std::map<std::wstring, ProxySetting>;

constexpr int kPort = 10808;
constexpr int kNextPort = 10809;
constexpr int kUnlimited = 1000;
constexpr wchar_t kOurExceptions[] = L"localhost;127.0.0.1;<local>";
const ProcessIdentity kApp = {100, 1};
const ProcessIdentity kOtherCopy = {200, 2};
const ProcessIdentity kWatcher = {300, 3};
const ProcessIdentity kNextStart = {400, 4};
const ProcessIdentity kSignIn = {500, 5};
const ProcessIdentity kKeeper = {600, 6};

const ProxySetting kDirect = {PROXY_TYPE_DIRECT};
const ProxySetting kOffice = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                              L"proxy.office.example:3128", L"*.office.example", L""};
const ProxySetting kAnotherClient = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                                     L"127.0.0.1:2080", L"<local>", L""};
const ProxySetting kScriptAndDetection = {
    PROXY_TYPE_DIRECT | PROXY_TYPE_AUTO_PROXY_URL | PROXY_TYPE_AUTO_DETECT,
    L"switched-off.example:8080", L"", L"http://wpad.office.example/proxy.pac"};

// Another program's, whichever entry it changed and wherever ours stands.
const wchar_t* const kMixedServers[] = {
    L"http=127.0.0.1:10808;https=secure.example:3128",
    L"http=proxy.example:3128;https=127.0.0.1:10808",
    L"http=127.0.0.1:10808;https=127.0.0.1:10808;socks=127.0.0.1:2080",
    L"http=127.0.0.1:10808;https="};

struct SignInEntry {
  std::wstring executable;
  SignInRestore restore;
};

// One Windows account, the record in its registry and the processes running,
// shared by every process a test plays.
struct FakeWindows {
  Connections connections = {{L"", kOffice}, {L"Office VPN", kScriptAndDetection}};
  std::vector<std::wstring> dial_up = {L"Office VPN"};
  std::optional<SavedProxy> saved;
  // Stands in for the text of |saved|, as a damaged registry value would.
  std::optional<std::vector<std::wstring>> damaged;
  std::optional<SignInEntry> sign_in;
  std::set<DWORD> running;
  std::set<int> served;  // Ports a program listens at.
  bool another_account = false;
  bool policy_forbids = false;
  bool turn_is_taken = false;
  bool per_machine = false;
  bool session_ends = false;
  std::set<DWORD> elevated;  // Ids no other process may open.
  bool this_sign_in = false;
  int dial_up_lists = kUnlimited;  // How many before Windows cannot say.
  int refused_record_reads = 0;
  std::function<void()> on_watcher_start;
  std::function<void()> on_save;  // Another program acts once a record is written.
  bool refuses_saves = false;
  bool refuses_sign_in_entry = false;
  bool watcher_fails = false;
  int watcher_starts = 0;
  int keeper_starts = 0;
  int announcements = 0;
  std::wstring refuses_reads_of = L"none";
  std::wstring refuses_writes_to = L"none";
  int refused_writes = kUnlimited;  // How many before writes go through again.
  bool ignores_writes = false;
  bool dial_up_unlisted = false;
};

// What one process can do to it. After |steps| changes the process is dead, and
// nothing it goes on to do reaches Windows.
class FakeProcess : public ProxySettings, public SavedProxyStore, public ProxyHost {
 public:
  FakeProcess(FakeWindows& windows, ProcessIdentity self, int steps = kUnlimited)
      : windows_(windows), self_(self), steps_(steps), proxy_(*this, *this, *this) {
    windows_.running.insert(self.id);
  }
  ~FakeProcess() override { windows_.running.erase(self_.id); }

  ProxyResult Point(int port) { return proxy_.Point(port); }
  ProxyResult Restore() { return proxy_.Restore(); }
  std::optional<bool> TakenSincePoint() { return proxy_.TakenSincePoint(); }
  SystemProxy& Proxy() { return proxy_; }
  void Watch() { proxy_.Watch(kApp); }
  ProxyResult RestoreAtSignIn() { return proxy_.RestoreAtSignIn(); }
  void KeepSignInEntry() { proxy_.KeepSignInEntry(kSignIn); }
  bool Died() const { return steps_ < 0; }

  DWORD Read(const std::wstring& connection, ProxySetting* setting) override {
    if (connection == windows_.refuses_reads_of) return ERROR_ACCESS_DENIED;
    const auto found = windows_.connections.find(connection);
    if (found == windows_.connections.end()) return ERROR_FILE_NOT_FOUND;
    *setting = found->second;
    if (const auto acts = on_setting_read) acts();
    return ERROR_SUCCESS;
  }
  DWORD Write(const std::wstring& connection, const ProxySetting& setting) override {
    if (connection == windows_.refuses_writes_to && windows_.refused_writes > 0) {
      --windows_.refused_writes;
      return ERROR_ACCESS_DENIED;
    }
    if (TakesStep() && !windows_.ignores_writes) {
      windows_.connections[connection] = setting;
      if (const auto acts = on_setting_write) acts();
    }
    return ERROR_SUCCESS;
  }
  void Announce() override { ++windows_.announcements; }

  DWORD Read(std::optional<SavedProxy>* saved) override {
    saved->reset();
    if (windows_.refused_record_reads > 0) {
      --windows_.refused_record_reads;
      return ERROR_ACCESS_DENIED;
    }
    if (windows_.damaged) {
      *saved = SavedProxyFromLines(*windows_.damaged);
    } else if (windows_.saved) {
      // Through the text it is kept as.
      *saved = SavedProxyFromLines(LinesFromSavedProxy(*windows_.saved));
    }
    return ERROR_SUCCESS;
  }
  DWORD Write(const SavedProxy& saved) override {
    if (windows_.refuses_saves) return ERROR_ACCESS_DENIED;
    if (TakesStep()) windows_.this_sign_in = true;
    if (TakesStep()) windows_.saved = saved;
    const DWORD error = WriteSignInEntry(ExecutableOf(self_), SignInRestore::kFirst);
    if (windows_.on_save) windows_.on_save();
    return error;
  }
  void Forget() override {
    if (TakesStep()) {
      windows_.saved.reset();
      windows_.damaged.reset();
      windows_.this_sign_in = false;
    }
    if (TakesStep()) windows_.sign_in.reset();
  }
  bool IsOfThisSignIn() override { return windows_.this_sign_in; }
  bool HasSignInEntry() override { return windows_.sign_in.has_value(); }
  DWORD WriteSignInEntry(const std::wstring& executable,
                         SignInRestore restore) override {
    if (windows_.refuses_sign_in_entry) return ERROR_ACCESS_DENIED;
    if (TakesStep()) windows_.sign_in = {executable, restore};
    return ERROR_SUCCESS;
  }

  std::optional<std::vector<std::wstring>> DialUpConnections() override {
    if (windows_.dial_up_unlisted || windows_.dial_up_lists-- <= 0) return std::nullopt;
    return windows_.dial_up;
  }
  bool RunsInAnotherAccount() override { return windows_.another_account; }
  bool PolicyForbids() override {
    if (on_policy_read) on_policy_read();
    return windows_.policy_forbids || windows_.per_machine;
  }
  bool SessionEnds() override { return windows_.session_ends; }
  bool SettingsArePerMachine() override { return windows_.per_machine; }
  bool PortIsServed(int port) override { return windows_.served.count(port) > 0; }
  ProcessIdentity Self() override { return self_; }
  ProcessState StateOf(const ProcessIdentity& process) override {
    if (windows_.elevated.count(process.id)) return ProcessState::kUnknown;
    return windows_.running.count(process.id) ? ProcessState::kRunning
                                              : ProcessState::kEnded;
  }
  std::wstring ExecutableOf(const ProcessIdentity& process) override {
    return StateOf(process) == ProcessState::kRunning ? L"copy" + std::to_wstring(process.id) : L"";
  }
  void StartSignInEntryKeeper() override { ++windows_.keeper_starts; }
  DWORD StartWatcher() override {
    if (windows_.watcher_fails) return ERROR_NOT_ENOUGH_MEMORY;
    ++windows_.watcher_starts;
    if (windows_.on_watcher_start) windows_.on_watcher_start();
    return ERROR_SUCCESS;
  }
  bool WaitForEnd(const ProcessIdentity& process) override {
    waited_for.push_back(process.id);
    if (windows_.elevated.count(process.id)) return false;
    if (on_end) on_end();
    windows_.running.erase(process.id);
    return true;
  }
  void PauseBeforeRetry() override {
    ++pauses;
    if (on_pause) on_pause();
  }
  std::shared_ptr<void> TakeTurn() override {
    return windows_.turn_is_taken ? nullptr : std::make_shared<int>();
  }

  std::vector<DWORD> waited_for;
  std::function<void()> on_end;
  std::function<void()> on_pause;
  std::function<void()> on_setting_read;
  std::function<void()> on_setting_write;
  std::function<void()> on_policy_read;
  int pauses = 0;

 private:
  bool TakesStep() { return --steps_ >= 0; }

  FakeWindows& windows_;
  ProcessIdentity self_;
  int steps_;
  SystemProxy proxy_;
};

bool IsOurs(const ProxySetting& setting, int port) {
  return setting.flags == (PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY) &&
         setting.server == L"127.0.0.1:" + std::to_wstring(port) &&
         setting.exceptions == kOurExceptions &&
         setting.script.empty();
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
    EXPECT(windows.saved->port == port);
    EXPECT(windows.connections[L"Office VPN"].server == windows.connections[L""].server);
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
  windows.connections[L""] = kAnotherClient;

  EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.connections[L""] == kAnotherClient);
  EXPECT(windows.connections[L"Office VPN"] == kScriptAndDetection);
  EXPECT(!windows.saved);
}

void PointAtTheSamePortLeavesWhatAnotherClientSetSince() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
  windows.connections[L""] = kAnotherClient;
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.connections[L""] == kAnotherClient);
  EXPECT(windows.announcements == 1);
  app.Restore();
  EXPECT(windows.connections[L""] == kAnotherClient);
  EXPECT(windows.connections[L"Office VPN"] == kScriptAndDetection);
}

void ASettingAnotherTakesIsToldOnce() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  EXPECT(app.TakenSincePoint() == false);
  app.Point(kPort);
  EXPECT(app.TakenSincePoint() == false);

  windows.connections[L""] = kAnotherClient;
  windows.refuses_reads_of = L"";
  EXPECT(app.TakenSincePoint() == std::nullopt);
  windows.refuses_reads_of = L"none";
  EXPECT(app.TakenSincePoint() == true);
  EXPECT(app.TakenSincePoint() == false);
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kNotOurs);
  EXPECT(app.TakenSincePoint() == false);

  app.Restore();
  EXPECT(app.TakenSincePoint() == false);
  app.Point(kPort);
  EXPECT(app.TakenSincePoint() == false);
  windows.connections[L""].flags = PROXY_TYPE_DIRECT;
  EXPECT(app.TakenSincePoint() == true);

  app.Restore();
  app.Point(kPort);
  windows.connections[L""].server = kMixedServers[0];
  EXPECT(app.TakenSincePoint() == true);
}

void PointAfterARestoreSavesWhatAnotherClientSetSince() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.connections[L""] = kAnotherClient;
  app.Restore();
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
  EXPECT(IsOurs(windows.connections[L""], kPort));
  app.Restore();
  EXPECT(windows.connections[L""] == kAnotherClient);
}

void PointAfterAFailedRestorePointsAgain() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.refuses_writes_to = L"Office VPN";
  EXPECT(app.Restore().outcome == ProxyOutcome::kFailed);
  EXPECT(windows.connections[L""] == kOffice);
  windows.refuses_writes_to = L"none";
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
  EXPECT(IsOurs(windows.connections[L""], kPort));
  app.Restore();
  EXPECT(windows.connections == before);
}

// The port the app moves to was the person's own proxy's: this app serves it now,
// so nothing would after it.
void PointAtThePortThatStoodThereBeforeLeavesNoDeadAddress() {
  FakeWindows windows;
  windows.connections[L""] = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY, L"127.0.0.1:10809",
                              L"", L""};
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  EXPECT(app.Point(kNextPort).outcome == ProxyOutcome::kDone);
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections[L""] == kDirect);
  EXPECT(!windows.saved);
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
        L"http=http://127.0.0.1:10808; https=127.0.0.1:10808;"}) {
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

void ASettingWithAnotherProxyBesideOursIsNotOurs() {
  for (const wchar_t* server : kMixedServers) {
    FakeWindows windows;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    windows.connections[L""].server = server;
    const auto mixed = windows.connections[L""];
    EXPECT(app.Point(kPort).outcome == ProxyOutcome::kNotOurs);
    EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
    EXPECT(windows.connections[L""] == mixed);

    // Nor is it cleared as a dead address by a point and its restore.
    app.Point(kPort);
    app.Restore();
    EXPECT(windows.connections[L""] == mixed);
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
  const auto refused = [](const std::function<void(FakeWindows&)>& refuse,
                          ProxyOutcome outcome) {
    FakeWindows windows;
    refuse(windows);
    const auto before = windows.connections;
    FakeProcess app(windows, kApp);
    EXPECT(app.Point(kPort).outcome == outcome);
    EXPECT(windows.connections == before);
    EXPECT(!windows.saved);
    EXPECT(!windows.sign_in);
  };
  refused([](FakeWindows& windows) { windows.another_account = true; },
          ProxyOutcome::kAnotherAccount);
  refused([](FakeWindows& windows) { windows.policy_forbids = true; },
          ProxyOutcome::kPolicyForbids);
  refused([](FakeWindows& windows) { windows.turn_is_taken = true; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.refuses_saves = true; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.refuses_sign_in_entry = true; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.watcher_fails = true; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.refuses_reads_of = L""; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.refuses_writes_to = L""; },
          ProxyOutcome::kFailed);
  refused([](FakeWindows& windows) { windows.ignores_writes = true; },
          ProxyOutcome::kFailed);
}

void RefusedSecondPointTouchesNothing() {
  const auto refused = [](const std::function<void(FakeWindows&)>& refuse,
                          ProxyOutcome outcome) {
    FakeWindows windows;
    const auto before = windows.connections;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    refuse(windows);
    EXPECT(app.Point(kNextPort).outcome == outcome);
    EXPECT(IsOurs(windows.connections[L""], kPort));
    EXPECT(windows.saved.has_value());
    EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
    EXPECT(windows.connections == before);
  };
  refused([](FakeWindows& windows) { windows.policy_forbids = true; },
          ProxyOutcome::kPolicyForbids);
  refused([](FakeWindows& windows) { windows.another_account = true; },
          ProxyOutcome::kAnotherAccount);
}

void PointFailsWhileAnEarlierRecordCannotBePutBack() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess(windows, kApp).Point(kPort);
  windows.refuses_writes_to = L"";
  FakeProcess next(windows, kNextStart);
  EXPECT(next.Point(kNextPort).outcome == ProxyOutcome::kFailed);
  EXPECT(windows.saved->port == kPort);
  windows.refuses_writes_to = L"none";
  next.Restore();
  EXPECT(windows.connections == before);
}

void DialUpConnectionThatRefusesDoesNotFailThePoint() {
  for (const bool reads : {false, true}) {
    FakeWindows windows;
    const auto before = windows.connections;
    (reads ? windows.refuses_writes_to : windows.refuses_reads_of) = L"Office VPN";
    FakeProcess app(windows, kApp);
    EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
    EXPECT(IsOurs(windows.connections[L""], kPort));
    EXPECT(windows.connections[L"Office VPN"] == kScriptAndDetection);
    EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
    EXPECT(windows.connections == before);
  }
}

void RestoreTriesThreeTimes() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.refuses_writes_to = L"Office VPN";
  windows.refused_writes = 2;
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(app.pauses == 2);
  EXPECT(windows.connections == before);
  EXPECT(!windows.saved);
}

void RestoreGoesOnWithoutATurn() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.turn_is_taken = true;
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
  // Another process may be writing one.
  EXPECT(windows.saved.has_value());
  EXPECT(windows.sign_in.has_value());
  windows.turn_is_taken = false;
  FakeProcess(windows, kNextStart).Restore();
}

// Its watcher read the first copy's record, and wakes up in the second's session.
void LateRestoreWithoutATurnLeavesANewerPoint() {
  for (const int port : {kPort, kNextPort}) {
    FakeWindows windows;
    const auto before = windows.connections;
    FakeProcess(windows, kApp).Point(kPort);
    FakeProcess second(windows, kOtherCopy);
    FakeProcess watcher(windows, kWatcher);
    windows.refuses_writes_to = L"";
    watcher.on_pause = [&] {
      if (watcher.pauses > 1) return;
      windows.refuses_writes_to = L"none";
      windows.turn_is_taken = false;
      second.Point(port);
      windows.turn_is_taken = true;
    };
    windows.turn_is_taken = true;
    watcher.Watch();
    EXPECT(watcher.pauses == 1);
    EXPECT(IsOurs(windows.connections[L""], port));
    EXPECT(windows.saved->owner == kOtherCopy);
    EXPECT(windows.sign_in.has_value());
    windows.turn_is_taken = false;
    second.Restore();
    EXPECT(windows.connections == before);
  }
}

// The point comes between the late restore's look at the setting and its write.
void LateRestoreLooksAtTheRecordRightBeforeItWrites() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  FakeProcess second(windows, kOtherCopy);
  FakeProcess watcher(windows, kWatcher);
  watcher.on_setting_read = [&] {
    watcher.on_setting_read = nullptr;
    windows.turn_is_taken = false;
    second.Point(kPort);
    windows.turn_is_taken = true;
  };
  windows.turn_is_taken = true;
  watcher.Watch();
  EXPECT(IsOurs(windows.connections[L""], kPort));
  EXPECT(windows.saved->owner == kOtherCopy);
}

void UnreadableRecordIsAFailureAndIsKept() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.refused_record_reads = 3;
  const auto result = app.Restore();
  EXPECT(result.outcome == ProxyOutcome::kFailed);
  EXPECT(result.error == ERROR_ACCESS_DENIED);
  EXPECT(windows.saved.has_value());
  // A new point would save the dead address as the person's.
  windows.refused_record_reads = 3;
  EXPECT(app.Point(kNextPort).outcome == ProxyOutcome::kFailed);
  EXPECT(windows.saved->port == kPort);
  windows.refused_record_reads = 2;
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
}

void SettingChangedAfterItWasSavedIsNotOverwritten() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  windows.on_save = [&] { windows.connections[L""] = kAnotherClient; };
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kFailed);
  EXPECT(windows.connections[L""] == kAnotherClient);
  EXPECT(!windows.saved);

  windows.on_save = [&] { windows.connections[L"Office VPN"] = kAnotherClient; };
  EXPECT(app.Point(kPort).outcome == ProxyOutcome::kDone);
  EXPECT(IsOurs(windows.connections[L""], kPort));
  EXPECT(windows.connections[L"Office VPN"] == kAnotherClient);
  app.Restore();
  EXPECT(windows.connections[L"Office VPN"] == kAnotherClient);
}

void PerMachineSettingsKeepTheRecord() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  const auto pointed = windows.connections;
  windows.per_machine = true;
  windows.connections[L""] = kAnotherClient;
  EXPECT(app.Restore().outcome == ProxyOutcome::kPolicyForbids);
  EXPECT(windows.connections[L""] == kAnotherClient);
  EXPECT(windows.saved.has_value());
  windows.per_machine = false;
  windows.connections = pointed;
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
}

// The policy comes while the point waits for Explorer, once its record is saved, or
// between its writes.
void PolicyThatComesDuringAPointStopsIt() {
  const auto before = FakeWindows().connections;
  for (const bool per_machine : {false, true}) {
    for (const bool saved : {false, true}) {
      FakeWindows windows;
      const auto comes = [&] {
        (per_machine ? windows.per_machine : windows.policy_forbids) = true;
      };
      (saved ? windows.on_save : windows.on_watcher_start) = comes;
      FakeProcess app(windows, kApp);
      EXPECT(app.Point(kPort).outcome == ProxyOutcome::kPolicyForbids);
      EXPECT(windows.connections == before);
      EXPECT(windows.saved.has_value() == (saved && per_machine));
    }
  }
}

// Its own settings are out of sight as the restore reads them.
void PerMachineSettingsThatComeDuringARestoreKeepTheRecord() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  const auto pointed = windows.connections;
  app.on_setting_read = [&] { windows.per_machine = true; };
  EXPECT(app.Restore().outcome == ProxyOutcome::kPolicyForbids);
  EXPECT(windows.connections == pointed);
  EXPECT(windows.saved.has_value());
}

// The restore begins under the policy, which is gone by the time it has read.
void PerMachineSettingsThatGoDuringARestoreKeepTheRecord() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  const auto pointed = windows.connections;
  windows.per_machine = true;
  windows.connections[L""] = kAnotherClient;
  app.on_setting_read = [&] {
    windows.per_machine = false;
    windows.connections = pointed;
  };
  EXPECT(app.Restore().outcome == ProxyOutcome::kPolicyForbids);
  EXPECT(windows.saved.has_value());
  app.on_setting_read = nullptr;
  windows.per_machine = false;
  windows.connections = pointed;
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
}

// The default connection is pointed by then.
void RefusalOfALaterConnectionEndsThePoint() {
  const auto before = FakeWindows().connections;
  for (const bool policy : {false, true}) {
    FakeWindows windows;
    FakeProcess app(windows, kApp);
    app.on_setting_write = [&] {
      (policy ? windows.policy_forbids : windows.session_ends) = true;
    };
    EXPECT(app.Point(kPort).outcome ==
           (policy ? ProxyOutcome::kPolicyForbids : ProxyOutcome::kFailed));
    EXPECT(windows.connections == before);
    EXPECT(!windows.saved);
  }
}

void SessionThatEndsWhileThePolicyIsReadStopsThePoint() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess app(windows, kApp);
  windows.on_save = [&] {
    app.on_policy_read = [&] { windows.session_ends = true; };
  };
  app.on_setting_write = [&] { EXPECT(!windows.session_ends); };
  EXPECT(app.Point(kPort).error == ERROR_SHUTDOWN_IN_PROGRESS);
  EXPECT(windows.connections == before);
}

void PointUnderWayWritesNothingOnceTheSessionEnds() {
  const auto before = FakeWindows().connections;
  for (const bool saved : {false, true}) {
    FakeWindows windows;
    (saved ? windows.on_save : windows.on_watcher_start) = [&] {
      windows.session_ends = true;
    };
    FakeProcess app(windows, kApp);
    const auto result = app.Point(kPort);
    EXPECT(result.outcome == ProxyOutcome::kFailed);
    EXPECT(result.error == ERROR_SHUTDOWN_IN_PROGRESS);
    EXPECT(windows.connections == before);
    EXPECT(windows.announcements == (saved ? 1 : 0));
    EXPECT(!windows.saved);
    windows.watcher_starts = 0;
    app.Point(kPort);
    EXPECT(windows.watcher_starts == 0);
  }
}

void ElevatedAppIsNotTakenForEnded() {
  FakeWindows windows;
  const auto before = windows.connections;
  windows.elevated = {kApp.id};
  {
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    FakeProcess watcher(windows, kWatcher);
    watcher.Watch();
    EXPECT(IsOurs(windows.connections[L""], kPort));
    EXPECT(windows.saved.has_value());
    windows.sign_in.reset();
    FakeProcess keeper(windows, kKeeper);
    keeper.KeepSignInEntry();
    EXPECT(windows.sign_in->executable == L"copy600");
    EXPECT(windows.sign_in->restore == SignInRestore::kFirst);
  }
  // It crashed, and another process that may not be opened has its id. Within the
  // sign-in nobody can tell; after it the id cannot be the owner's.
  EXPECT(FakeProcess(windows, kNextStart).Restore().outcome == ProxyOutcome::kNotOurs);
  windows.this_sign_in = false;
  EXPECT(FakeProcess(windows, kNextStart).Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections == before);
}

void DamagedRecordIsNotDroppedOnASecondListing() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  windows.damaged = std::vector<std::wstring>{L"port=10808"};
  windows.dial_up_lists = 1;
  FakeProcess(windows, kNextStart).Restore();
  EXPECT(!windows.damaged);
  EXPECT(windows.connections[L"Office VPN"] == kDirect);
}

void PointAtTheSamePortAfterAnotherCopyTookOverPointsAgain() {
  FakeWindows windows;
  FakeProcess first(windows, kApp);
  FakeProcess second(windows, kOtherCopy);
  first.Point(kPort);
  second.Point(kNextPort);
  EXPECT(first.Restore().outcome == ProxyOutcome::kNotOurs);
  second.Restore();
  EXPECT(first.Point(kPort).outcome == ProxyOutcome::kDone);
  EXPECT(IsOurs(windows.connections[L""], kPort));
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
  EXPECT(app.pauses == 2);
  EXPECT(windows.saved.has_value());
  EXPECT(windows.sign_in.has_value());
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

void ExceptionsWindowsRewroteAreNotThePersonsEdit() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  auto& exceptions = windows.connections[L""].exceptions;
  exceptions = L"<local> " + exceptions.substr(0, exceptions.rfind(L';')) + L";";
  app.Restore();
  EXPECT(windows.connections[L""] == kOffice);
}

void ExceptionsWithAddressesAreStillOurs() {
  constexpr wchar_t kWithAddresses[] =
      L"localhost;127.*;10.*;172.16.*;172.17.*;172.18.*;172.19.*;"
      L"172.20.*;172.21.*;172.22.*;172.23.*;172.24.*;172.25.*;172.26.*;172.27.*;"
      L"172.28.*;172.29.*;172.30.*;172.31.*;192.168.*;169.254.*;<local>";
  for (const bool record_lost_its_port : {false, true}) {
    FakeWindows windows;
    FakeProcess(windows, kApp).Point(kPort);
    for (auto& [name, setting] : windows.connections) setting.exceptions = kWithAddresses;
    if (record_lost_its_port) windows.damaged = std::vector<std::wstring>{L"port="};
    EXPECT(FakeProcess(windows, kNextStart).Restore().outcome == ProxyOutcome::kDone);
    EXPECT(windows.connections[L""] == (record_lost_its_port ? kDirect : kOffice));
  }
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
  windows.connections = FakeWindows().connections;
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
        if (windows.connections != before) {
          EXPECT(windows.saved.has_value());
          EXPECT(windows.sign_in.has_value());
        }
        FakeProcess next(windows, kNextStart);
        EXPECT(next.Restore().outcome != ProxyOutcome::kFailed);
        EXPECT(windows.connections == before);
        EXPECT(!windows.saved);
        // An entry that outlives the record finds nothing to do.
        next.RestoreAtSignIn();
        EXPECT(windows.connections == before);
        EXPECT(windows.keeper_starts == 0);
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

void WatcherLeavesWhatAnotherCopyPointed() {
  for (const bool other_runs : {false, true}) {
    FakeWindows windows;
    FakeProcess app(windows, kApp);
    app.Point(kPort);
    FakeProcess other(windows, kOtherCopy);
    FakeProcess watcher(windows, kWatcher);
    watcher.on_end = [&] {
      other.Point(kNextPort);
      if (!other_runs) windows.running.erase(kOtherCopy.id);
    };
    watcher.Watch();
    EXPECT(watcher.waited_for == std::vector<DWORD>{kApp.id});
    EXPECT(IsOurs(windows.connections[L""], kNextPort));
    EXPECT(windows.saved.has_value());
  }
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
  EXPECT(watcher.waited_for == std::vector<DWORD>{kApp.id});
  EXPECT(windows.connections == before);
  EXPECT(!windows.saved);
}

void WatcherGivesUpAfterThreeFailures() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  windows.refuses_writes_to = L"";
  FakeProcess watcher(windows, kWatcher);
  watcher.Watch();
  EXPECT(watcher.pauses == 2);
  EXPECT(windows.saved.has_value());
}

// Windows takes the entry away as it runs it.
void RunSignInEntry(FakeWindows& windows, FakeProcess& process) {
  windows.sign_in.reset();
  process.RestoreAtSignIn();
}

void SignInRestoresAfterAPowerCut() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess(windows, kApp).Point(kPort);
  EXPECT(windows.sign_in->executable == L"copy100");
  EXPECT(windows.sign_in->restore == SignInRestore::kFirst);
  FakeProcess sign_in(windows, kSignIn);
  RunSignInEntry(windows, sign_in);
  EXPECT(windows.connections == before);
  EXPECT(windows.keeper_starts == 0);
}

void FailedSignInIsTriedOnceMoreAtTheNext() {
  FakeWindows windows;
  const auto before = windows.connections;
  FakeProcess(windows, kApp).Point(kPort);
  windows.refuses_writes_to = L"";
  {
    FakeProcess sign_in(windows, kSignIn);
    RunSignInEntry(windows, sign_in);
  }
  EXPECT(windows.keeper_starts == 1);
  FakeProcess keeper(windows, kKeeper);
  keeper.KeepSignInEntry();
  EXPECT(keeper.waited_for == std::vector<DWORD>{kSignIn.id});
  EXPECT(windows.sign_in->executable == L"copy600");
  EXPECT(windows.sign_in->restore == SignInRestore::kLast);

  // The next sign-in runs the plain restore, which starts nothing more.
  windows.sign_in.reset();
  FakeProcess next(windows, kNextStart);
  EXPECT(next.Restore().outcome == ProxyOutcome::kFailed);
  EXPECT(windows.keeper_starts == 1);
  EXPECT(!windows.sign_in);
  windows.refuses_writes_to = L"none";
  next.Restore();
  EXPECT(windows.connections == before);
}

void SignInDuringASessionGivesItsEntryBack() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  {
    FakeProcess sign_in(windows, kSignIn);
    RunSignInEntry(windows, sign_in);
  }
  EXPECT(IsOurs(windows.connections[L""], kPort));
  EXPECT(windows.keeper_starts == 1);
  FakeProcess keeper(windows, kKeeper);
  keeper.KeepSignInEntry();
  EXPECT(windows.sign_in->executable == L"copy100");
  EXPECT(windows.sign_in->restore == SignInRestore::kFirst);
  EXPECT(IsOurs(windows.connections[L""], kPort));
}

void KeeperWritesNothingOnceNothingIsOwed() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  FakeProcess keeper(windows, kKeeper);
  keeper.on_end = [&] { app.Restore(); };
  keeper.KeepSignInEntry();
  EXPECT(!windows.sign_in);
}

// The app connected while the entry's restore ran, and Windows deleted the entry it
// had just written.
void KeeperGivesANewerOwnerItsEntry() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  FakeProcess other(windows, kOtherCopy);
  FakeProcess keeper(windows, kKeeper);
  keeper.on_end = [&] {
    other.Point(kNextPort);
    windows.sign_in.reset();
  };
  keeper.KeepSignInEntry();
  EXPECT(windows.sign_in->executable == L"copy200");
  EXPECT(windows.sign_in->restore == SignInRestore::kFirst);
}

void KeeperWritesOnlyInItsTurnAndForARecordItCannotRead() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  windows.sign_in.reset();
  windows.turn_is_taken = true;
  FakeProcess keeper(windows, kKeeper);
  keeper.KeepSignInEntry();
  EXPECT(!windows.sign_in);
  windows.turn_is_taken = false;
  windows.refused_record_reads = 1;
  keeper.KeepSignInEntry();
  EXPECT(windows.sign_in->restore == SignInRestore::kLast);
}

void UnreadableRecordAtSignInIsTriedOnceMore() {
  FakeWindows windows;
  FakeProcess(windows, kApp).Point(kPort);
  windows.refused_record_reads = 4;
  FakeProcess sign_in(windows, kSignIn);
  EXPECT(sign_in.RestoreAtSignIn().outcome == ProxyOutcome::kFailed);
  EXPECT(windows.keeper_starts == 1);
}

void KeeperReplacesNoEntryAndWaitsForTheOneThatRan() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.sign_in->executable = L"standing";
  FakeProcess keeper(windows, kKeeper);
  keeper.KeepSignInEntry();
  EXPECT(windows.sign_in->executable == L"standing");
  keeper.on_pause = [&] {
    if (windows.sign_in->executable == L"standing") windows.sign_in.reset();
  };
  keeper.KeepSignInEntry();
  EXPECT(windows.sign_in->executable == L"copy100");
}

void DamagedRecordStillRemovesTheDeadAddress() {
  const std::vector<std::vector<std::wstring>> records = {
      {L"port=10808", L"process=100", L"started=1", L"connection=", L"flags=nonsense",
       L"server=proxy.office.example:3128", L"exceptions=", L"script="},
      // Its port lost, and nothing left at all.
      {L"port=", L"process=100", L"started=1"},
      {}};
  for (const auto& record : records) {
    FakeWindows windows;
    FakeProcess(windows, kApp).Point(kPort);
    windows.damaged = record;
    FakeProcess next(windows, kNextStart);
    // The default connection at once, the record not before the others are listed.
    windows.dial_up_unlisted = true;
    EXPECT(next.Restore().outcome == ProxyOutcome::kFailed);
    EXPECT(windows.connections[L""] == kDirect);
    EXPECT(windows.damaged.has_value());
    windows.dial_up_unlisted = false;
    EXPECT(next.Restore().outcome != ProxyOutcome::kFailed);
    EXPECT(windows.connections[L"Office VPN"] == kDirect);
    EXPECT(!windows.damaged);
  }
}

void DamagedRecordWithoutItsPortLeavesOtherProxiesAlone() {
  FakeWindows windows;
  windows.connections[L""] = kAnotherClient;
  const auto before = windows.connections;
  windows.damaged = std::vector<std::wstring>{L"nonsense"};
  EXPECT(FakeProcess(windows, kNextStart).Restore().outcome == ProxyOutcome::kNotOurs);
  EXPECT(windows.connections == before);
  EXPECT(!windows.damaged);
}

// Another client wrote the same exceptions, and serves its port.
void DamagedRecordWithoutItsPortLeavesAServedProxy() {
  const ProxySetting other = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY,
                              L"http=127.0.0.1:2080;https=127.0.0.1:2080",
                              kOurExceptions, L""};
  for (const bool served : {true, false}) {
    FakeWindows windows;
    windows.connections[L""] = other;
    windows.damaged = std::vector<std::wstring>{L"nonsense"};
    if (served) windows.served = {2080};
    FakeProcess(windows, kNextStart).Restore();
    EXPECT(windows.connections[L""] == (served ? other : kDirect));
    EXPECT(!windows.damaged);
  }
}

void DamagedRecordWithoutItsPortLeavesAnotherProxyBesideADeadOne() {
  for (const wchar_t* server : kMixedServers) {
    for (const bool pointed : {false, true}) {
      FakeWindows windows;
      FakeProcess app(windows, kApp);
      if (pointed) app.Point(kPort);
      windows.connections[L""] = {PROXY_TYPE_DIRECT | PROXY_TYPE_PROXY, server,
                                  kOurExceptions, L""};
      const auto mixed = windows.connections[L""];
      windows.damaged = std::vector<std::wstring>{L"port="};
      EXPECT(app.Restore().outcome == ProxyOutcome::kNotOurs);
      EXPECT(windows.connections[L""] == mixed);
      EXPECT(!windows.damaged);
    }
  }
}

// The app restores before its listener stops.
void DamagedRecordStillGivesUpThePortThisAppServes() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  app.Point(kPort);
  windows.served = {kPort};
  windows.damaged = std::vector<std::wstring>{L"port="};
  EXPECT(app.Restore().outcome == ProxyOutcome::kDone);
  EXPECT(windows.connections[L""] == kDirect);
}

void OnlyAListenerThatAnswersAtLoopbackServesThePort() {
  const auto v4 = [](std::initializer_list<BYTE> address, int port) {
    MIB_TCPROW_OWNER_PID row = {};
    std::copy(address.begin(), address.end(), reinterpret_cast<BYTE*>(&row.dwLocalAddr));
    row.dwLocalPort = _byteswap_ushort(static_cast<unsigned short>(port));
    return row;
  };
  EXPECT(AnswersAtLoopback(v4({127, 0, 0, 1}, kPort), kPort));
  EXPECT(AnswersAtLoopback(v4({0, 0, 0, 0}, kPort), kPort));
  EXPECT(!AnswersAtLoopback(v4({127, 0, 0, 1}, kNextPort), kPort));
  EXPECT(!AnswersAtLoopback(v4({192, 168, 1, 9}, kPort), kPort));
  EXPECT(!AnswersAtLoopback(v4({127, 0, 0, 2}, kPort), kPort));

  MIB_TCP6ROW_OWNER_PID v6 = {};
  v6.dwLocalPort = _byteswap_ushort(kPort);
  EXPECT(AnswersAtLoopback(v6, kPort));
  EXPECT(!AnswersAtLoopback(v6, kNextPort));
  v6.ucLocalAddr[15] = 1;  // ::1
  EXPECT(!AnswersAtLoopback(v6, kPort));
}

void EveryLineOfARecordIsNeeded() {
  const SavedProxy whole = {
      kPort, kApp, {{L"", kOffice}, {L"Office VPN", kScriptAndDetection}}};
  const auto lines = LinesFromSavedProxy(whole);
  EXPECT(SavedProxyFromLines(lines).connections.size() == 2);
  for (size_t i = 0; i < lines.size(); ++i) {
    auto damaged = lines;
    damaged.erase(damaged.begin() + i);
    EXPECT(SavedProxyFromLines(damaged).connections.empty());
    EXPECT(SavedProxyFromLines(damaged).port == (i == 0 ? 0 : kPort));
  }
  auto longer = lines;
  longer.push_back(L"nonsense");
  EXPECT(SavedProxyFromLines(longer).connections.empty());
  // The first connection has to be the default one.
  const SavedProxy no_default = {kPort, kApp, {{L"Office VPN", kDirect}}};
  EXPECT(SavedProxyFromLines(LinesFromSavedProxy(no_default)).connections.empty());
}

// The tests' own, in place of the one Windows keeps the setting in.
constexpr wchar_t kKey[] = L"Software\\GlitchRunnerTests";

void WriteTestKey(const wchar_t* path, DWORD value) {
  HKEY key = nullptr;
  EXPECT(!::RegCreateKeyExW(HKEY_CURRENT_USER, path, 0, nullptr, REG_OPTION_VOLATILE,
                            KEY_WRITE, nullptr, &key, nullptr));
  EXPECT(!::RegSetValueExW(key, L"Value", 0, REG_DWORD,
                           reinterpret_cast<const BYTE*>(&value), sizeof(value)));
  ::RegCloseKey(key);
}

void RegistryChangesTellsOfEachChange() {
  constexpr wchar_t kInner[] = L"Software\\GlitchRunnerTests\\Connections";
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
  RegistryChanges changes(HKEY_CURRENT_USER, kKey);
  const auto told = [&](DWORD wait) {
    return ::WaitForSingleObject(changes.Changed(), wait) == WAIT_OBJECT_0;
  };
  EXPECT(changes.Watch() == ERROR_FILE_NOT_FOUND);

  WriteTestKey(kKey, 1);
  WriteTestKey(kInner, 1);
  EXPECT(changes.Watch() == ERROR_SUCCESS);
  EXPECT(!told(0));
  for (const wchar_t* path : {kKey, kInner}) {
    WriteTestKey(path, 2);
    EXPECT(told(2000));
    EXPECT(changes.Watch() == ERROR_SUCCESS);
    EXPECT(!told(0));
  }

  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
  EXPECT(told(2000));
  WriteTestKey(kKey, 3);
  EXPECT(changes.Watch() == ERROR_SUCCESS);
  told(0);
  WriteTestKey(kKey, 4);
  EXPECT(told(2000));
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
}

constexpr DWORD kLookAgainMilliseconds = 500;

// A pointed app whose thread this one plays.
struct WatchedApp {
  explicit WatchedApp(FakeWindows& windows) : app(windows, kApp) {
    thread.Listen([this] { ++taken; });
    thread.Post([this] {
      thread.WatchSetting();
      app.Point(kPort);
    });
    thread.RunOnce();
  }

  FakeProcess app;
  ProxyThread thread{app.Proxy(), HKEY_CURRENT_USER, kKey, kLookAgainMilliseconds};
  int taken = 0;
};

void AWatchThatFailedIsAskedForAgain() {
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
  FakeWindows windows;
  WatchedApp watched(windows);
  WriteTestKey(kKey, 1);
  watched.thread.RunOnce();
  EXPECT(watched.taken == 0);

  // Set by now: it tells of the change at once.
  windows.connections[L""] = kAnotherClient;
  const ULONGLONG changed = ::GetTickCount64();
  WriteTestKey(kKey, 2);
  watched.thread.RunOnce();
  EXPECT(::GetTickCount64() - changed < kLookAgainMilliseconds);
  EXPECT(watched.taken == 1);
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
}

void AChangeWithNoWatchSetIsStillTold() {
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
  FakeWindows windows;
  WatchedApp watched(windows);
  windows.connections[L""] = kAnotherClient;
  watched.thread.RunOnce();
  EXPECT(watched.taken == 1);
}

void AChangeThatCouldNotBeReadIsReadAgain() {
  WriteTestKey(kKey, 1);
  FakeWindows windows;
  WatchedApp watched(windows);
  windows.connections[L""] = kAnotherClient;
  windows.refuses_reads_of = L"";
  WriteTestKey(kKey, 2);
  watched.thread.RunOnce();
  EXPECT(watched.taken == 0);
  windows.refuses_reads_of = L"none";
  watched.thread.RunOnce();
  EXPECT(watched.taken == 1);
  ::RegDeleteTreeW(HKEY_CURRENT_USER, kKey);
}

void AFailedEventNeitherSpinsNorHoldsTheCalls() {
  FakeWindows windows;
  FakeProcess app(windows, kApp);
  ProxyThread thread(app.Proxy(), HKEY_CURRENT_USER, kKey, kLookAgainMilliseconds, nullptr);
  int calls = 0;
  thread.Post([&] { ++calls; });
  const ULONGLONG started = ::GetTickCount64();
  for (int i = 0; i < 3; ++i) thread.RunOnce();
  EXPECT(calls == 1);
  EXPECT(::GetTickCount64() - started >= 500);
}

}  // namespace

int main() {
  // A failed assertion of the library ends the run instead of opening a window.
  _CrtSetReportMode(_CRT_ASSERT, _CRTDBG_MODE_FILE);
  _CrtSetReportFile(_CRT_ASSERT, _CRTDBG_FILE_STDERR);
  PointSavesEveryConnectionAndRestorePutsItBack();
  RestoreWithNothingSavedChangesNothing();
  SecondPointKeepsWhatTheFirstSaved();
  AnotherCopyDoesNotTakeTheFirstsAddressForThePersons();
  RestoreLeavesWhatAnotherClientSetSince();
  PointAtTheSamePortLeavesWhatAnotherClientSetSince();
  ASettingAnotherTakesIsToldOnce();
  PointAfterARestoreSavesWhatAnotherClientSetSince();
  PointAfterAFailedRestorePointsAgain();
  PointAtThePortThatStoodThereBeforeLeavesNoDeadAddress();
  RestoreLeavesAProxyThePersonSwitchedOff();
  RestoreKeepsAScriptOrDetectionTurnedOnSince();
  AddressWindowsRewroteIsStillOurs();
  ASettingWithAnotherProxyBesideOursIsNotOurs();
  DeadAddressAtOurPortIsNotSavedAsThePersons();
  RefusalChangesNothing();
  RefusedSecondPointTouchesNothing();
  PointFailsWhileAnEarlierRecordCannotBePutBack();
  DialUpConnectionThatRefusesDoesNotFailThePoint();
  RestoreTriesThreeTimes();
  RestoreGoesOnWithoutATurn();
  LateRestoreWithoutATurnLeavesANewerPoint();
  LateRestoreLooksAtTheRecordRightBeforeItWrites();
  UnreadableRecordIsAFailureAndIsKept();
  SettingChangedAfterItWasSavedIsNotOverwritten();
  PerMachineSettingsKeepTheRecord();
  PolicyThatComesDuringAPointStopsIt();
  PerMachineSettingsThatComeDuringARestoreKeepTheRecord();
  PerMachineSettingsThatGoDuringARestoreKeepTheRecord();
  RefusalOfALaterConnectionEndsThePoint();
  SessionThatEndsWhileThePolicyIsReadStopsThePoint();
  PointUnderWayWritesNothingOnceTheSessionEnds();
  ElevatedAppIsNotTakenForEnded();
  DamagedRecordIsNotDroppedOnASecondListing();
  PointAtTheSamePortAfterAnotherCopyTookOverPointsAgain();
  FailedRestoreKeepsTheRecordForTheNextTry();
  DeletedDialUpConnectionDoesNotHoldTheRecord();
  ExceptionsEditedSinceStayAfterARestore();
  ExceptionsWindowsRewroteAreNotThePersonsEdit();
  ExceptionsWithAddressesAreStillOurs();
  UnlistedDialUpConnectionsDoNotCountAsDeleted();
  WindowsIsToldAgainWhenAnEarlierRestoreWasCutShort();
  DeathAtAnyStepIsPutRight();
  StartLeavesARunningCopyAlone();
  WatcherRestoresWhenTheAppEnds();
  WatcherLeavesWhatAnotherCopyPointed();
  WatcherDoesNothingAfterTheAppRestored();
  WatcherOfAnAppThatPointsAgainStillRestores();
  WatcherGivesUpAfterThreeFailures();
  SignInRestoresAfterAPowerCut();
  FailedSignInIsTriedOnceMoreAtTheNext();
  SignInDuringASessionGivesItsEntryBack();
  KeeperWritesNothingOnceNothingIsOwed();
  KeeperGivesANewerOwnerItsEntry();
  KeeperWritesOnlyInItsTurnAndForARecordItCannotRead();
  UnreadableRecordAtSignInIsTriedOnceMore();
  KeeperReplacesNoEntryAndWaitsForTheOneThatRan();
  DamagedRecordStillRemovesTheDeadAddress();
  DamagedRecordWithoutItsPortLeavesOtherProxiesAlone();
  DamagedRecordWithoutItsPortLeavesAServedProxy();
  DamagedRecordWithoutItsPortLeavesAnotherProxyBesideADeadOne();
  DamagedRecordStillGivesUpThePortThisAppServes();
  OnlyAListenerThatAnswersAtLoopbackServesThePort();
  EveryLineOfARecordIsNeeded();
  RegistryChangesTellsOfEachChange();
  AWatchThatFailedIsAskedForAgain();
  AChangeWithNoWatchSetIsStillTold();
  AChangeThatCouldNotBeReadIsReadAgain();
  AFailedEventNeitherSpinsNorHoldsTheCalls();
  std::printf(failures ? "%d failed\n" : "All passed\n", failures);
  return failures ? EXIT_FAILURE : EXIT_SUCCESS;
}
