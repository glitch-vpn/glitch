// Area: add | AM37–AM44, AS28–AS36, AP17, TV189, TV190 · Adding a subscription that brings no servers (K7, step 3.1): what
// happened and one step, the link staying in the field; and the two texts step 1 cannot take, a link for another
// app and two links at once.

const PhoneAdd = ({ step = '3.1', ...props }) => (
  <MobileHome
    sheet={
      <Sheet title={ADD_TITLE} icon="vpn_lock" close={false} maxHeight={PHONE_SHEET_MAX}>
        <AddConfigStepper step={step} width="100%" {...props} />
      </Sheet>
    }
  />
);

const WindowDrawer = ({ step = '3.1', ...props }) => (
  <RightDrawer title={ADD_TITLE}>
    <AddConfigStepper step={step} qr={false} width="100%" height="100%" {...props} />
  </RightDrawer>
);

// The TV's stepper has no field to correct and no browser: the address is masked, the provider's support address is text.
const TvAdd = (props) => (
  <TvScreen back="Home" title={ADD_TITLE} main>
    <AddConfigStepper step="3.1" height="auto" value={`https://${WAITING_HOST}/********`} qr={false} paste={false} width={TV_MAIN} focusAction {...props} />
  </TvScreen>
);

const TV_DEVICES = { ...NO_SERVERS.devices, action: 'update' };

Object.assign(XP.screens, {
  AM37: () => <PhoneAdd reason={NO_SERVERS.offline} />,
  AM38: () => <PhoneAdd reason={NO_SERVERS.unreachable} />,
  AM39: () => <PhoneAdd reason={NO_SERVERS.devices} message={PROVIDER_SAID} />,
  AM40: () => <PhoneAdd reason={NO_SERVERS.refused} />,
  AM41: () => <PhoneAdd reason={NO_SERVERS.unreadable} />,
  AM42: () => <PhoneAdd step="2.4" />,
  AM43: () => <PhoneAdd step="2.5" />,
  // A small phone at text size 2.0, in German: the sheet at its cap opens on what happened, the field scrolled away over it.
  AM44: () => (
    <SmallPhone>
      <MobileHome
        sheet={
          <Sheet title="Konfiguration hinzufügen" icon="vpn_lock" close={false} maxHeight={SMALL_PHONE_SHEET_MAX} short>
            <AddConfigStepper step="3.1" width="100%" height={0} maxHeight="none" stacked {...GERMAN_UNREACHABLE} />
            <ScrolledToEnd />
          </Sheet>
        }
      />
    </SmallPhone>
  ),

  AS28: () => <SimpleHome drawer={<WindowDrawer reason={NO_SERVERS.unreachable} />} />,
  AS29: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.ask} />} />,
  AS30: () => <SimpleHome drawer={<WindowDrawer reason={NO_SERVERS.devices} message={PROVIDER_SAID} />} />,
  AS31: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.askHttp} value={SAMPLE_LINK.replace('https:', 'http:')} />} />,
  AS32: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.redirect} value={SAMPLE_LINK.replace('https:', 'http:')} />} />,
  AS33: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.notLetThrough} />} />,
  AS34: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.interrupted} />} />,
  AS35: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.noPass} />} />,
  AS36: () => <SimpleHome drawer={<WindowDrawer reason={KILL_SWITCH_DOWNLOAD.noService} />} />,
  AP17: () => <AdvancedHome drawer={<WindowDrawer reason={NO_SERVERS.unreachable} />} />,

  TV189: () => <TvAdd reason={NO_SERVERS.unreachable} />,
  TV190: () => <TvAdd reason={TV_DEVICES} message={PROVIDER_SAID} support={PROVIDER_SUPPORT} />,
});
