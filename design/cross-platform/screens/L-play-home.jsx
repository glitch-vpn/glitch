// Area: servers | LM1–LM11, LM14, LM15, LM20–LM27, LM29–LM31, LM36–LM39, LM54–LM60, LS1–LS4, LS8–LS14, LS17–LS19, LB1–LB3 · Home with Play (flow L, approved 2026-12-01
// B-0605): the phone in each state of Play, the provider chosen in its head through a sheet, the search, the list scrolled
// and a row's long press, a narrow screen, the Settings row, Reduce motion; the desktop's Standard window with the
// providers' tree, its search and its Settings row; the tablet in portrait. Built from K42 and the TV Home's servers part (K33).

XP.screens.LM1 = () => <PlayHomePhone state="disconnected" />;
XP.screens.LM2 = () => <PlayHomePhone state="connecting" />;
XP.screens.LM3 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" />;
XP.screens.LM4 = () => <PlayHomePhone state="error" />;
XP.screens.LM5 = () => <PlayHomePhone state="collecting" />;
XP.screens.LM6 = () => <PlayHomePhone empty />;
XP.screens.LM7 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" scrolled />;
XP.screens.LM8 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" rows={{ 'Amsterdam 2': { state: 'pressed', menu: <ServerMenu favourite /> } }} />;
XP.screens.LM9 = () => <PlayHomePhone width={300} state="disconnected" narrow />;

// LM10 Settings with Home with Play on: INTERFACE's row after Reduce motion, and the bar with Play on this tab too.
XP.screens.LM10 = () => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled style="list" />} nav={<PlayBar active="settings" floating play="connected" />} />;

// LM11 Reduce motion, connecting: the still wordmark in the top bar; Play is drawn as without the mode, since nothing in it
// moves in either.
XP.screens.LM11 = () => (
  <ReduceMotionOn>
    <PlayHomePhone state="connecting" />
  </ReduceMotionOn>
);

// The phone at 360, the narrow end of the person's 300–412: the provider in the head (LM14) and its sheet up (LM15).
XP.screens.LM14 = () => <PlayHomePhone width={360} />;
XP.screens.LM15 = () => <PlayHomePhone width={360} sheet />;

// Search at 360: inside the open provider holding «Amst» (LM20) and «Tokyo», nothing found (LM21); the providers' sheet
// with K10's search across every server holding «United» (LM22).
XP.screens.LM20 = () => <PlayHomePhone width={360} search="results" />;
XP.screens.LM21 = () => <PlayHomePhone width={360} search="none" />;
XP.screens.LM22 = () => <PlayHomePhone width={360} sheet sheetSearch />;

// The two passing states of Play/Stop — disconnecting (LM23) and reconnecting after the link dropped (LM24) — and Stop
// floating over a narrow screen (LM25).
XP.screens.LM23 = () => <PlayHomePhone state="disconnecting" />;
XP.screens.LM24 = () => <PlayHomePhone state="reconnecting" />;
XP.screens.LM25 = () => <PlayHomePhone width={300} state="connected" connected="Amsterdam 1" narrow />;

// A small phone at text size 2.0, in Proxy (LM31, #909): the time under the mode and its address.
XP.screens.LM31 = () => (
  <SmallPhone>
    <PlayHomePhone width={320} state="connected" connected="Amsterdam 1" narrow mode="proxy" wraps />
  </SmallPhone>
);

// What stays over the servers while they scroll, by the height left between the system's bars (K42): on 360 × 780 the state and
// the provider's block (LM54), on 360 × 640 the block alone (LM55, LM56), on its side nothing (LM57, LM58); a larger text gives
// the sticking up sooner (LM59), and the keyboard does not count (LM60).
Object.assign(XP.screens, {
  LM54: () => <AndroidPhone><PlayHomePhone width={360} state="connected" connected="Amsterdam 1" scrolled /></AndroidPhone>,
  LM55: () => <AndroidPhone><PlayHomePhone width={360} state="connected" connected="Amsterdam 1" /></AndroidPhone>,
  LM56: () => <AndroidPhone><PlayHomePhone width={360} state="connected" connected="Amsterdam 1" scrolled sticks="provider" /></AndroidPhone>,
  LM57: () => <AndroidPhone><PlayHomePhone width={780} state="connected" connected="Amsterdam 1" /></AndroidPhone>,
  LM58: () => <AndroidPhone><PlayHomePhone width={780} state="connected" connected="Amsterdam 1" scrolled sticks="none" /></AndroidPhone>,
  LM59: () => <AndroidPhone textSize={1.5}><PlayHomePhone width={360} state="connected" connected="Amsterdam 1" scrolled sticks="provider" factsWidth={320} rowGrowth={18} /></AndroidPhone>,
  LM60: () => <AndroidPhone keyboard><PlayHomePhone width={360} search="results" keyboard /></AndroidPhone>,
});

XP.screens.LS1 = () => <PlayHomeDesktop state="disconnected" />;
XP.screens.LS2 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" hover="Amsterdam 3" />;

// LS3 Settings › General in Standard, Home with Play on: the row after Reduce motion.
XP.screens.LS3 = () => (
  <SettingsWindow tab="general">
    <SettingsPage>
      <GeneralTab playHome />
    </SettingsPage>
  </SettingsWindow>
);

// LS4 the providers' tree under the pointer on SecureNet VPN; LS8 and LS9 its search across every server, the caret in
// it — «United» and «Tokyo», nothing found; LS10 connecting, LS11 the keyboard's focus on Play after an error.
XP.screens.LS4 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" tileHover="SecureNet VPN" />;
XP.screens.LS8 = () => <PlayHomeDesktop search="results" hover="London 4" />;
XP.screens.LS9 = () => <PlayHomeDesktop search="none" />;
XP.screens.LS10 = () => <PlayHomeDesktop state="connecting" />;
XP.screens.LS11 = () => <PlayHomeDesktop state="error" playFocus />;

// Play taking the pointer and a finger while it connects (B-0610): the contour widens as in every state, and the
// stop glyph already says a tap stops the attempt. LS12 the desktop's pointer, LM26 the phone's finger.
XP.screens.LS12 = () => <PlayHomeDesktop state="connecting" playHover />;
XP.screens.LM26 = () => <PlayHomePhone state="connecting" playPressed />;

// Home with Play in a proxy mode (K9, K15, #34): not running, and running with the address a link in the state's place.
XP.screens.LM27 = () => <PlayHomePhone state="disconnected" mode="proxy" />;
XP.screens.LM30 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" mode="proxy" />;
XP.screens.LS13 = () => <PlayHomeDesktop state="disconnected" mode="proxy" />;
XP.screens.LS14 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" mode="proxy" />;

// The server changed under a connection that stays up (K9 Switching, #840, approved 2026-12-17): LM29 Amsterdam 3 tapped and
// asked, the old server still Connected in the list.
XP.screens.LM29 = () => <PlayHomePhone state="switching" selected="Amsterdam 3" connected="Amsterdam 1" />;

// The tablet in portrait across its width: the countries as the tablet's column beside the servers (LB1).
XP.screens.LB1 = () => <PlayHomePortrait state="connected" />;

// The kill switch holds traffic (K15, #1021): its line after the state, not connected and after an error, on each shell; beside the
// provider's geo files that did not come (K4), and on a page with no servers.
const PLAY_WINDOW_USE = { name: 'Example VPN', fill: '62.5%', barColor: 'var(--accent-green)', trafficColor: 'var(--muted-fg)', traffic: '12.5 GB / 20 GB', note: 'resets on: 12.08.2026 22:30', noteColor: 'var(--muted-fg)' };
Object.assign(XP.screens, {
  LM36: () => <PlayHomePhone killSwitch />,
  LM37: () => <PlayHomePhone state="error" killSwitch />,
  LM38: () => <PlayHomePhone width={360} state="error" killSwitch geoFiles="failed" geoFit="figures" />,
  LM39: () => <SmallPhone><PlayHomePhone width={320} narrow killSwitch geoFiles="failed" geoFit="note" /></SmallPhone>,
  LS17: () => <PlayHomeDesktop killSwitch />,
  LS18: () => <PlayHomeDesktop state="error" killSwitch facts={<SubscriptionFacts geoFiles="failed" />} allowance={PLAY_WINDOW_USE} />,
  LS19: () => <PlayHomeDesktop empty killSwitch />,
  LB2: () => <PlayHomePortrait state="disconnected" connected={null} killSwitch />,
  LB3: () => <PlayHomePortrait state="error" connected={null} killSwitch facts={<SubscriptionFacts geoFiles="failed" />} />,
});
