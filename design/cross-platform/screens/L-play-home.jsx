// Area: servers | LM1–LM25, LS1–LS11, LB1 · Home with Play (flow L, proposal B-0605): the phone in each state of Play, the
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
// q46, way 2 beside way 1: Home as one list of groups, «as Happ and INCY do». Not connected with Glitch VPN open
// (LM16), connected (LM17), Glitch VPN closed and SecureNet VPN open (LM18), the narrow screen with Play floating (LM19);
// the desktop's Standard window, connected, the pointer on Amsterdam 3 (LS7).
XP.screens.LM16 = () => <PlayHomePhone groups={['Glitch VPN']} />;
XP.screens.LM17 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" groups={['Glitch VPN']} />;
XP.screens.LM18 = () => <PlayHomePhone state="connected" connected="Amsterdam 1" groups={['SecureNet VPN']} />;
XP.screens.LM19 = () => <PlayHomePhone width={300} narrow groups={['Glitch VPN']} />;
XP.screens.LS7 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" providers="groups" hover="Amsterdam 3" />;

XP.screens.LS6 = () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" providers="tabs" tileHover="SecureNet VPN" />;

// Search in way 1, at q44's 360 and q45's window: option C's search inside the open provider holding «Amst» (LM20) and
// «Tokyo», nothing found (LM21); the providers' sheet with K10's search across every server holding «United» (LM22);
// option A's search at the top of the providers' column, across every server, the caret in it — «United» (LS8) and
// «Tokyo», nothing found (LS9).
XP.screens.LM20 = () => <PlayHomePhone width={360} providers="pick" search="results" />;
XP.screens.LM21 = () => <PlayHomePhone width={360} providers="pick" search="none" />;
XP.screens.LM22 = () => <PlayHomePhone width={360} providers="pick" sheet sheetSearch />;
XP.screens.LS8 = () => <PlayHomeDesktop providers="tree" search="results" hover="London 4" />;
XP.screens.LS9 = () => <PlayHomeDesktop providers="tree" search="none" />;

// q52, the Play/Stop button worked out (K42-play-button.jsx): the two passing states the phone had not shown — disconnecting
// (LM23) and reconnecting after the link dropped (LM24) —, Stop floating over a narrow screen (LM25), and the desktop's head
// while connecting (LS10) and after an error with the keyboard's focus on Play (LS11).
XP.screens.LM23 = () => <PlayHomePhone state="disconnecting" />;
XP.screens.LM24 = () => <PlayHomePhone state="reconnecting" />;
XP.screens.LM25 = () => <PlayHomePhone width={300} state="connected" connected="Amsterdam 1" narrow />;
XP.screens.LS10 = () => <PlayHomeDesktop state="connecting" />;
XP.screens.LS11 = () => <PlayHomeDesktop state="error" playFocus />;
