// Area: servers | LM1–LM15, LS1–LS6, LB1 · Home with Play (flow L, proposal B-0605): the phone in each state of Play, the
// list scrolled and a row's long press, a narrow screen, the Settings row, Reduce motion; the desktop's Standard window and
// its Settings row; the tablet in portrait. Built from K42 and the TV Home's servers part (K33).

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
XP.screens.LM10 = () => <MobileSettings playHome nav={<PlayBar active="settings" floating play="connected" />} />;

// LM11 Reduce motion, connecting: the still wordmark in the top bar; Play is drawn as without the mode, since nothing in it
// moves in either.
XP.screens.LM11 = () => (
  <ReduceMotionOn>
    <PlayHomePhone state="connecting" />
  </ReduceMotionOn>
);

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

XP.screens.LB1 = () => <PlayHomePortrait state="connected" />;

// q44, the providers on a phone's page with their names whole, at 360 (inside the person's 300–412): A a shelf of whole
// tiles, B the names as tabs that wrap, C the head's name opening a sheet, closed (LM14) and open (LM15).
XP.screens.LM12 = () => <PlayHomePhone width={360} providers="whole" />;
XP.screens.LM13 = () => <PlayHomePhone width={360} providers="tabs" />;
XP.screens.LM14 = () => <PlayHomePhone width={360} providers="pick" />;
XP.screens.LM15 = () => <PlayHomePhone width={360} providers="pick" sheet />;

// q45, the desktop's Standard window with no sideways scroll, the pointer on SecureNet VPN: A the providers as a tree in
// the left column, B the head's name opening an F18 menu, C the names as tabs that wrap.
XP.screens.LS4 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" providers="tree" tileHover="SecureNet VPN" />;
XP.screens.LS5 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" providers="menu" menu tileHover="SecureNet VPN" />;
XP.screens.LS6 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" providers="tabs" tileHover="SecureNet VPN" />;
