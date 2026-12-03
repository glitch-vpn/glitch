// Area: onboarding | OS1–OS3 · The first run on the desktop (flow O, B-0611): the three steps (K44) in the window
// under its header, without the rail. The desktop has no VPN consent and no notification prompt to explain.

XP.screens.OS1 = () => <DesktopFirstRun step="add" />;
XP.screens.OS2 = () => <DesktopFirstRun step="look" lookHover="list" />;
XP.screens.OS3 = () => <DesktopFirstRun step="mode" />;
