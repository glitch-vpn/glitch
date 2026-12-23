// Area: tv | TV23–TV28, TV93, TV31, TV32, TV36–TV39, TV44–TV48, TV60–TV62, TV66–TV68, TV106, TV107, TV119, TV120, TV174, TV175 · Android TV, Settings,
// the diagnostics and Info (K35); what leaves the TV goes through the device link (K34, TV29, TV33). Settings and Info are
// pages with the navigation; a section is a plain list, and a choice opens in place in its column; what opens from them
// as more than a choice is a screen whose band names the page Back returns to (K32). Flow N's TV row, TV40, TV41 and TV165, is in
// N-tv-settings.jsx.

// TV23 Interface, a plain list: Language and App theme with their values and ›, Reduce motion's switch; the D-pad on
// Language.
XP.screens.TV23 = () => (
  <TvSettingsPage active="interface">
    <TvInterfaceBody focus="language" />
  </TvSettingsPage>
);

// TV93 Interface with Reduce motion's switch (K40, B-0579), on, the D-pad on it: OK switches it, and Home takes the
// look at once.
XP.screens.TV93 = () => (
  <ReduceMotionOn>
    <TvSettingsPage active="interface">
      <TvInterfaceBody focus="reduceMotion" reduceMotion />
    </TvSettingsPage>
  </ReduceMotionOn>
);

// TV119 Interface in K43's layout (B-0618): no Home style (the TV's Home is the shelf alone); Connect button with its
// value, Power Comet by default on the TV, the D-pad on it. TV120 OK on it: the looks in place, each with its thumbnail;
// Power Comet in force, the D-pad passed down to Glitch Dog.
XP.screens.TV119 = () => (
  <TvSettingsPage active="interface">
    <TvInterfaceBody focus="connectLook" connectLook={TV_DEFAULT_LOOK} />
  </TvSettingsPage>
);

XP.screens.TV120 = () => <TvSettingsChoice section="interface" title="Connect button" options={TV_CONNECT_CHOICES} selected={TV_DEFAULT_LOOK} focus="dog" />;

// TV24 OK on Language: the six languages open in place in the main column, under «Interface» and the title; the lead
// keeps the sections; the current language is marked and holds the D-pad.
XP.screens.TV24 = () => <TvSettingsChoice section="interface" title="Language" options={TV_LANGUAGE_CHOICES} selected="English" />;

// TV106 OK on App theme: the four themes in place, each with its swatch; Dark in force, the D-pad passed down to Light
// Rose — passing changes nothing, OK applies.
XP.screens.TV106 = () => <TvSettingsChoice section="interface" title="App theme" options={TV_THEME_CHOICES} selected="dark" focus="light-rose" />;

// TV39 OK on DNS server, from Routing: K19's choices in place, Custom last with the address kept from an earlier visit;
// Automatic in force, the D-pad on Cloudflare.
XP.screens.TV39 = () => <TvSettingsChoice section="routing" title="DNS server" options={tvDnsChoices(TV_DNS_CUSTOM)} selected="auto" focus="cloudflare" />;

// TV46 OK on Custom with nothing typed yet: the typing overlay over TV39, the field empty with its placeholder and
// K19's formats line; the list under the scrim keeps no ring.
XP.screens.TV46 = () => (
  <TvSettingsChoice section="routing" title="DNS server" options={tvDnsChoices(null)} selected="auto" focus={null} overlay={<TvTypingOverlay label={TV_DNS_LABEL} value="" placeholder="1.1.1.1" message={DNS_FORMATS} />} />
);

// TV47 Done met an address that does not read: the overlay stays, the danger ring and the field's message; Custom
// is not chosen until an address reads.
XP.screens.TV47 = () => (
  <TvSettingsChoice section="routing" title="DNS server" options={tvDnsChoices(null)} selected="auto" focus={null} overlay={<TvTypingOverlay label={TV_DNS_LABEL} state="error" value={DNS_SERVER_ERROR.value} message={DNS_SERVER_ERROR.message} />} />
);

// TV66 OK on TLS fingerprint, from Connection: «From the server» and K15's names under Engine Auto, in place, as the
// language's (TV24); the current one is marked and holds the D-pad, the list runs under the column's foot.
XP.screens.TV66 = () => <TvSettingsChoice section="connection" title="TLS fingerprint" options={TV_FINGERPRINT_CHOICES} selected={FROM_SERVER} />;

// TV107 OK on Routing mode: its two modes in place, All through VPN in force, the D-pad passed down to Selected only.
// A pick with the tunnel up returns to the row with K16's toast, as TV44.
XP.screens.TV107 = () => <TvSettingsChoice section="routing" title="Routing mode" options={TV_ROUTING_MODE_CHOICES} selected="proxy" focus="direct" />;

// TV25 Routing (Standard), a plain list, the D-pad on Ads and trackers.
XP.screens.TV25 = () => (
  <TvSettingsPage active="routing">
    <TvRoutingBody focus="ads" />
  </TvSettingsPage>
);

// TV60 split tunneling, a screen under Settings from Routing's row (K35): «Hide system apps» and the rule type in the
// lead, the apps by name in the main column. Routing mode is All through VPN, so the screen opens on Bypass VPN; the
// D-pad on Spotify. Twitch stands in Through VPN and says so.
const TvSplitTunneling = ({ lead, list }) => (
  <TvScreen back="Settings" title="Split tunneling">
    <div style={{ width: TV_LEAD, flexShrink: 0 }}>{lead}</div>
    <div style={{ width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column' }}>{list}</div>
  </TvScreen>
);

const TV_OPENING_RULE_TYPE = tvRuleTypeFor('proxy');

XP.screens.TV60 = () => (
  <TvSplitTunneling
    lead={<TvSplitTunnelingLead ruleType={TV_OPENING_RULE_TYPE} />}
    list={<TvSplitTunnelingList ruleType={TV_OPENING_RULE_TYPE} focus="Spotify" />}
  />
);

// TV61 «Hide system apps» just unticked: every package, the system's own among the apps by name; the D-pad stays on
// the checkbox's row, and the list starts again from its top.
XP.screens.TV61 = () => (
  <TvSplitTunneling
    lead={<TvSplitTunnelingLead hideSystem={false} ruleType={TV_OPENING_RULE_TYPE} focus="hide" />}
    list={<TvSplitTunnelingList ruleType={TV_OPENING_RULE_TYPE} apps={TV_ALL_PACKAGES} />}
  />
);

// TV67 ↓ from Bypass VPN: the ring on Through VPN, the radio and the list still Bypass VPN's — passing a choice
// changes nothing.
XP.screens.TV67 = () => (
  <TvSplitTunneling
    lead={<TvSplitTunnelingLead ruleType="direct" focus="proxy" />}
    list={<TvSplitTunnelingList ruleType="direct" />}
  />
);

// TV68 OK on Through VPN: the radio moves, the list ticks what goes through the VPN and names the apps Bypass VPN
// holds; the D-pad stays on the row it pressed.
XP.screens.TV68 = () => (
  <TvSplitTunneling
    lead={<TvSplitTunnelingLead ruleType="proxy" focus="proxy" />}
    list={<TvSplitTunnelingList ruleType="proxy" />}
  />
);

// TV62 back on Routing after the list changed, the tunnel up: K16's toast holds the D-pad on «Reconnect», raised once
// on the way out rather than at every tick; the row reads the new count.
XP.screens.TV62 = () => (
  <TvPage
    active="settings"
    lead={<TvSectionList active="routing" />}
    overlay={
      <TvToastLayer>
        <ReconnectToast remote />
      </TvToastLayer>
    }
  >
    <TvRoutingBody apps="4 apps" />
  </TvPage>
);

// TV44 Routing, Ads and trackers just turned off with the tunnel up: K16's toast at the foot of the main column holds
// the D-pad on «Reconnect» until OK or Back; either returns it to the Ads and trackers row.
XP.screens.TV44 = () => (
  <TvPage
    active="settings"
    lead={<TvSectionList active="routing" />}
    overlay={
      <TvToastLayer>
        <ReconnectToast remote />
      </TvToastLayer>
    }
  >
    <TvRoutingBody ads={false} />
  </TvPage>
);

// A preset whose geo file is still coming (K16, #1001). TV181 Ads and trackers just turned on, the D-pad where it was; TV182
// the file is there, the tunnel up: TV44's toast; TV183 it did not come, the D-pad still on the row.
const TvRoutingPage = ({ overlay, ...body }) => (
  <TvPage active="settings" lead={<TvSectionList active="routing" />} overlay={overlay}>
    <TvRoutingBody {...body} />
  </TvPage>
);

XP.screens.TV181 = () => <TvRoutingPage focus="ads" adsFile={ADS_FILE.downloading} />;
XP.screens.TV182 = () => (
  <TvRoutingPage
    overlay={
      <TvToastLayer>
        <ReconnectToast remote />
      </TvToastLayer>
    }
  />
);
XP.screens.TV183 = () => <TvRoutingPage focus="ads" adsFile={ADS_FILE.failed} />;

// TV26 Announcements: a toggler per provider, a plain list; the D-pad on the second row.
XP.screens.TV26 = () => (
  <TvSettingsPage active="notifications">
    <TvNotificationsBody focus="SecureNet VPN" />
  </TvSettingsPage>
);

// TV27 About: the versions to read, with no copy buttons, then the Telegram group's address, then Collect
// diagnostics and the licences as rows; the D-pad on Collect diagnostics.
XP.screens.TV27 = () => (
  <TvSettingsPage active="about">
    <TvAboutBody focus="diagnostics" />
  </TvSettingsPage>
);

// The diagnostics' step 1 on the TV: the providers as K10 choice rows and the check addresses, Run under them where
// the D-pad ends. `focus` is the provider row the D-pad holds; the TV's address rows have no remove button.
function TvDiagnosticsStep({ focus = 'SecureNet VPN', expanded = false }) {
  return (
    <>
      <StepSegments step={1} steps={3} />
      <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        {DIAGNOSTICS_PROVIDERS.map((p) => {
          const focused = p.name === focus;
          return (
            <div key={p.name} style={focused ? { ...TV_FOCUS, borderRadius: 12, position: 'relative', zIndex: 2 } : undefined}>
              <ProviderRow {...p} choice selected={p.name === 'Example VPN'} state={focused ? 'hover' : 'default'} />
            </div>
          );
        })}
      </div>
      <CheckAddressesSection expanded={expanded} removable={false} />
      <BtnPrimary label="Run" icon="play_arrow" block style={{ width: 'calc(100% - 6px)', margin: '0 3px' }} />
    </>
  );
}

// TV37 the diagnostics, step 1; the D-pad on SecureNet VPN, Example VPN picked.
XP.screens.TV37 = () => (
  <TvScreen back="Settings" title="Diagnostics" main>
    <TvDiagnosticsStep />
  </TvScreen>
);

// TV45 OK on Google's check address: the typing overlay over TV37, the section expanded and scrolled so its
// addresses stand in view; the person replaces the address, and the row under the scrim keeps the stored one until
// Done. No ring under the scrim: the one focus is the field's.
const TV45_SCROLL = 236;

XP.screens.TV45 = () => (
  <TvScreen back="Settings" title="Diagnostics" main overlay={<TvTypingOverlay label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} />}>
    <div style={{ marginTop: -TV45_SCROLL, display: 'flex', flexDirection: 'column', gap: 16, minWidth: 0 }}>
      <TvDiagnosticsStep focus={null} expanded />
    </div>
  </TvScreen>
);

// TV48 the first Back over TV45: the system took the keyboard away, the panel keeps what was typed and its top, and
// Cancel and Save stand under the field where the keyboard was; the D-pad on Save.
XP.screens.TV48 = () => (
  <TvScreen back="Settings" title="Diagnostics" main overlay={<TvTypingOverlay keyboard={false} state="filled" label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} />}>
    <div style={{ marginTop: -TV45_SCROLL, display: 'flex', flexDirection: 'column', gap: 16, minWidth: 0 }}>
      <TvDiagnosticsStep focus={null} expanded />
    </div>
  </TvScreen>
);

// TV38 the run: the progress with the time left and the servers, the one being checked kept in view; Stop at the band's right holds the
// D-pad, and the way up stops the run too and leads to the result.
const TV_RUNNING = sampleRun({ count: 30, done: 12, failures: RUN_FAILURES });

XP.screens.TV38 = () => (
  <TvScreen back="Settings" title="Diagnostics" actions={<BtnSecondary label="Stop" state="focus" />}>
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      <StepSegments step={2} steps={3} />
      <DiagnosticsProgress done={12} total={30} left="1:20" />
      <DiagnosticsList rows={TV_RUNNING} follow />
    </div>
  </TvScreen>
);

const TV_RUN = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES });

// TV28 the diagnostics' result: Send at the band's right (it opens «Send to another device», TV29), the summary
// and the servers under it.
XP.screens.TV28 = () => (
  <TvScreen back="Settings" title="Diagnostics" actions={<BtnPrimary label="Send" icon="send" state="focus" />}>
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative' }}>
      <StepSegments step={3} steps={3} />
      <DiagnosticsSummary answering={28} checked={30} failures={failureCounts(TV_RUN)} />
      <DiagnosticsList rows={TV_RUN} />
      <MoreBelow />
    </div>
  </TvScreen>
);

// TV175 (#934) Settings › Connection, the D-pad on Share HWID with providers, the switch on by default.
XP.screens.TV175 = () => (
  <TvSettingsPage active="connection">
    <TvConnectionBody focus="hwid" autostart={<TvAutostartRows />} ownTraffic={<OwnTrafficDesktopRow />} />
  </TvSettingsPage>
);

// TV31 Info: the logs and the Routing Inspector in the lead under the navigation, where Settings keeps its sections,
// and the connection card in the main column; the D-pad on Logs.
XP.screens.TV31 = () => (
  <TvPage active="info" lead={<TvInfoLinks focus="logs" />}>
    <ConnectionSummaryCard />
  </TvPage>
);

// TV174 (#933) TV31 on a server whose certificate is not checked: K8's mark in the card's Protocol row.
XP.screens.TV174 = () => (
  <TvPage active="info" lead={<TvInfoLinks focus="logs" />}>
    <ConnectionSummaryCard connection={CONNECTION_UNVERIFIED} />
  </TvPage>
);

// TV32 the logs, the D-pad gone up from the level to the band: on «Info», the way up; → Send. The table spans the
// safe area, as the band does (TvScreen without `main`), and leaves the Component column out: Time 88, Level 56, the
// message the rest — 467 of the 691 the screen gives, 584 dp; in the main column alone (423) it would still keep 199,
// 249 dp. With Component (136 and its 24 gap) the message kept 307 here and 39 in the main column.
XP.screens.TV32 = () => (
  <TvScreen back="Info" backFocus title="Logs" actions={<BtnSecondary label="Send" icon="send" />}>
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        <span style={{ ...T.label, color: 'var(--muted-fg)' }}>Log level</span>
        <LogLevelSegmented selected="info" />
      </div>
      <div style={{ '--record-pad': '16px', display: 'flex', flexDirection: 'column' }}>
        <LogsTableHead component={false} />
        {SAMPLE_LOGS.map((r, i) => (
          <LogRow key={i} {...r} withComponent={false} />
        ))}
      </div>
      <MoreBelow />
    </div>
  </TvScreen>
);

// TV36 the Routing Inspector, as the logs: the outcome tabs in the level's place, the K24 rows of an Xray-Core
// session (no Rule column), Send at the band's right; a stopped recording, its count of routes and Start recording at the tabs'
// line end (TV76–TV80); the screen opens with the D-pad on the tab in force.
XP.screens.TV36 = () => (
  <TvScreen back="Info" title="Routing Inspector" actions={<TvInspectorSend recording="stopped" />}>
    <TvInspectorBody recording="stopped" count={SAMPLE_CONNECTIONS.length} rows={SAMPLE_CONNECTIONS} tabFocus={0} />
  </TvScreen>
);

