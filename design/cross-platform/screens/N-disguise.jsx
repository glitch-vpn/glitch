// Area: settings | NM99–NM105 · Android's own labels and the VPN's words under a disguise (#61).

const DisguisePage = ({ theme, session }) => (
  <MobileSettings section="Interface"
    interfaceGroup={<PhoneInterfaceStyled theme={theme} style="list" mimicDescription="Home screen name and icon" />}
    dialog={session && <MimicDialog session={session} disclosure />}
  />
);

Object.assign(XP.screens, {
  NM99: ({ theme }) => <DisguisePage theme={theme} />,
  NM100: ({ theme }) => <DisguisePage theme={theme} session="off" />,
  NM101: ({ theme }) => <DisguisePage theme={theme} session="vpn" />,
  NM102: ({ theme }) => <DisguisePage theme={theme} session="proxy" />,
  NM103: () => <AndroidShade ongoingOnly />,
  NM104: () => <AndroidVpnSettings session="VPN" />,
  NM105: () => <AndroidVpnSettings session="VPN" details />,
});
