// Area: settings | K20 · About: the versions with copying, the Support row that opens diagnostics, Receive from TV, the
// Telegram group's link (B-0687, a proposal), the open-source licences in their drawer and sheet. Its rules: K20-about.rules.md.

// One version, a row of the versions' list: an F19 value row (SettingsGroupValueRow) — the name in label-s
// muted-fg on the label line, with copy at its right end as an F1 ghost icon-btn (28 on the desktop, 32 on
// the phone); under it «1.0.1» in code-s strong-muted, wrapping at its tokens' edge (after / . : , —
// breakAtTokens) over as many 16 lines as it needs, never cut or shortened. A copied row's icon turns into
// check in accent-green. With no version the value reads «—» in muted-fg and there is no button:
// nothing to copy.
// TV (K35): `copyable` false leaves out the copy button — a remote has nothing to paste the version into.
function VersionRow({ name, version, copied = false, copyable = true }) {
  const showsCopy = version != null && copyable;
  return (
    <SettingsGroupValueRow label={name} actions={showsCopy ? <IconBtn icon="copy" copied={copied} /> : undefined}>
      <span style={{ ...T.codeS, color: version != null ? 'var(--strong-muted)' : 'var(--muted-fg)', ...TOKEN_WRAP }}>{version != null ? breakAtTokens(version) : '—'}</span>
    </SettingsGroupValueRow>
  );
}

// The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop, 12 on the phone) of
// the rows, divided by its lines, across the page's column on the desktop and the phone's. `copied` names the row just copied.
function VersionsList({ versions = VERSIONS, copied = null, copyable = true }) {
  return (
    <SettingsGroup>
      {versions.map((v) => (
        <VersionRow key={v.name} {...v} copied={v.name === copied} copyable={copyable} />
      ))}
    </SettingsGroup>
  );
}

// The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary
// «Collect diagnostics» at the end of one F19 row — 40 on the desktop (the button 32), 48 on the phone with
// the compact secondary.
function SupportRow({ form = 'desktop' }) {
  const phone = form === 'phone';
  return (
    <SettingsGroup>
      <SettingsGroupRow density={phone ? undefined : 'desktop'} icon="support_agent" label="Support" control={<BtnSecondary label="Collect diagnostics" size={phone ? 'compact' : undefined} />} />
    </SettingsGroup>
  );
}

// The entry to the open-source licences: one F19 link row, description and «Open-source licences» with › 12 —
// 40 on the desktop, 48 on the phone — in a block of its own, the About tab's last. It opens the licences'
// container: the F12 drawer on the desktop, the F6 sheet without × on the phone (LicencesDrawer, LicencesSheet).
function LicencesRow({ density, state }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow density={density} icon="description" label="Open-source licences" trail="link" state={state} />
    </SettingsGroup>
  );
}

// The entry to what a TV sends (K38, B-0473): one F19 link row, devices, «Receive from TV» and › 12 — 40 on the
// desktop, 48 on the phone — in a block of its own under Support. It opens «Receive from TV»: the F12 drawer on the
// desktop, the F6 sheet without × on the phone.
function ReceiveFromTvRow({ density, state }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow density={density} icon="devices" label="Receive from TV" trail="link" state={state} />
    </SettingsGroup>
  );
}

// The Telegram group's address (B-0687), https://t.me/glitch_vpn_client. The row hands it to the system, which opens
// Telegram or the browser; the app never connects to it. A TV has no browser to hand it to, so there it is written
// out without its scheme, as the licences' source is.
const COMMUNITY_SHOWN = 't.me/glitch_vpn_client';

// The app's own links, one F19 block, About's last (B-0687, a proposal): telegram, «Telegram group» and ↗ 12 — the
// system opens the address, the row leaves the app — over the licences' row with › 12; 40 on the desktop, 48 on the
// phone. Two link rows share one right edge, so they share a block; the licences stay last. `state` is the group row's.
function AboutLinks({ density, state }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow density={density} icon="telegram" label="Telegram group" trail="external" state={state} />
      <SettingsGroupRow density={density} icon="description" label="Open-source licences" trail="link" />
    </SettingsGroup>
  );
}

// The TV's row for the group (B-0687, a proposal): an F19 value row to read, with no focus — «Telegram group» over the
// address in code-s strong-muted, for the phone's Telegram or browser — among About's versions, before the rows the
// D-pad walks, so it never waits below the screen for a focus that cannot reach it.
function CommunityAddressRow() {
  return (
    <SettingsGroupValueRow label="Telegram group">
      <span style={{ ...T.codeS, color: 'var(--strong-muted)', ...TOKEN_WRAP }}>{COMMUNITY_SHOWN}</span>
    </SettingsGroupValueRow>
  );
}

// The desktop About tab: the versions, 24, the support row, 24, Receive from TV, 24, the licences' row, in the
// page's column. `update`: K47's app update row, a block of its own first, 24 above the versions (approved 2026-12-04, B-0149).
// `community`: the links' block, the Telegram group over the licences, in the licences' place (B-0687, a proposal);
// `communityState` the group row's state.
function AboutTab({ copied = null, update, community = false, communityState }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      {update}
      <VersionsList copied={copied} />
      <SupportRow />
      <ReceiveFromTvRow density="desktop" />
      {community ? <AboutLinks density="desktop" state={communityState} /> : <LicencesRow density="desktop" />}
    </div>
  );
}

// The phone's ABOUT section: the versions, then Support, Receive from TV and the licences' row, 24 apart, one F19
// block each. `update`: K47's app update row, first (approved 2026-12-04, B-0149). `community`: the links' block in
// the licences' place (B-0687, a proposal).
function AboutPhone({ update, community = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      {update}
      <VersionsList />
      <SupportRow form="phone" />
      <ReceiveFromTvRow />
      {community ? <AboutLinks /> : <LicencesRow />}
    </div>
  );
}

// ── K20: open-source licences ──

// The address «Source code» opens: the app's repository at this version's tag, where the core and the engines
// are reached by their pinned refs. A TV has no browser to hand it to, so there it is written out.
const LICENCES_SOURCE = 'github.com/glitch-vpn/glitch';

// What ships, grouped: the app, the core's engines, the fonts and the icon set, then the Flutter packages from
// Flutter's licence registry (LicenseRegistry) — a long list, the transitive packages and the engine's own
// libraries among them, sorted by name. `windows` marks what only the Windows build carries. A Flutter package's
// licence is named from its text; the registry gives only the text.
const LICENCE_GROUPS = [
  { title: 'App', items: [{ name: 'Glitch', licence: 'MPL-2.0' }] },
  {
    title: 'Core and engines',
    items: [
      { name: 'Xray-Core', licence: 'MPL-2.0' },
      { name: 'Mihomo', licence: 'GPL-3.0' },
      { name: 'sing-tun', licence: 'GPL-3.0' },
      { name: 'AmneziaWG', licence: 'MIT' },
      { name: 'tun2socks', licence: 'MIT' },
      { name: 'gVisor', licence: 'Apache-2.0' },
      { name: 'Wintun', licence: 'Prebuilt Binaries License', windows: true },
    ],
  },
  {
    title: 'Fonts and icons',
    items: [
      { name: 'Tektur', licence: 'OFL-1.1' },
      { name: 'Fira Sans', licence: 'OFL-1.1' },
      { name: 'JetBrains Mono', licence: 'OFL-1.1' },
      { name: 'Material Symbols', licence: 'Apache-2.0' },
    ],
  },
  {
    title: 'Flutter packages',
    items: [
      { name: 'async', licence: 'BSD-3-Clause' },
      { name: 'camera', licence: 'BSD-3-Clause' },
      { name: 'collection', licence: 'BSD-3-Clause' },
      { name: 'crypto', licence: 'BSD-3-Clause' },
      { name: 'cupertino_icons', licence: 'MIT' },
      { name: 'drift', licence: 'MIT' },
      { name: 'ffi', licence: 'BSD-3-Clause' },
      { name: 'file_selector', licence: 'BSD-3-Clause' },
      { name: 'flutter', licence: 'BSD-3-Clause' },
      { name: 'flutter_riverpod', licence: 'MIT' },
      { name: 'flutter_secure_storage', licence: 'BSD-3-Clause' },
      { name: 'flutter_svg', licence: 'MIT' },
      { name: 'intl', licence: 'BSD-3-Clause' },
      { name: 'package_info_plus', licence: 'BSD-3-Clause' },
      { name: 'path', licence: 'BSD-3-Clause' },
      { name: 'path_provider', licence: 'BSD-3-Clause' },
      { name: 'qr_flutter', licence: 'BSD-3-Clause' },
      { name: 'riverpod', licence: 'MIT' },
      { name: 'riverpod_annotation', licence: 'MIT' },
      { name: 'share_plus', licence: 'BSD-3-Clause' },
      { name: 'slang', licence: 'MIT' },
      { name: 'slang_flutter', licence: 'MIT' },
      { name: 'sqlite3', licence: 'MIT' },
      { name: 'url_launcher', licence: 'BSD-3-Clause' },
      { name: 'vector_graphics', licence: 'BSD-3-Clause' },
      { name: 'window_manager', licence: 'MIT' },
      { name: 'yaml', licence: 'MIT' },
    ],
  },
];

const licenceGroupsFor = (platform) =>
  LICENCE_GROUPS.map((g) => ({ ...g, items: g.items.filter((i) => platform === 'windows' || !i.windows) }));

// The opening of a licence's text, as the registry gives it: paragraphs, set in body strong-muted, 12 apart.
const GPL3_OPENING = [
  'GNU GENERAL PUBLIC LICENSE',
  'Version 3, 29 June 2007',
  'Copyright (C) 2007 Free Software Foundation, Inc. <https://fsf.org/>',
  'Everyone is permitted to copy and distribute verbatim copies of this license document, but changing it is not allowed.',
  'Preamble',
  'The GNU General Public License is a free, copyleft license for software and other kinds of works.',
  'The licenses for most software and other practical works are designed to take away your freedom to share and change the works. By contrast, the GNU General Public License is intended to guarantee your freedom to share and change all versions of a program--to make sure it remains free software for all its users. We, the Free Software Foundation, use the GNU General Public License for most of our software; it applies also to any other work released under it by its authors. You can apply it to your programs, too.',
  'When we speak of free software, we are referring to freedom, not price. Our General Public Licenses are designed to make sure that you have the freedom to distribute copies of free software (and charge for them if you wish), that you receive source code or can get it if you want it, that you can change the software or use pieces of it in new free programs, and that you know you can do these things.',
  'To protect your rights, we need to prevent others from denying you these rights or asking you to surrender the rights. Therefore, you have certain responsibilities if you distribute copies of the software, or if you modify it: responsibilities to respect the freedom of others.',
  'For example, if you distribute copies of such a program, whether gratis or for a fee, you must pass on to the recipients the same freedoms that you received. You must make sure that they, too, receive or can get the source code. And you must show them these terms so they know their rights.',
];

// The line at the top of the list: the shipped app links GPL-3.0 engines, so as distributed it is a GPL-3.0
// combined work, while its own sources stay MPL-2.0 (the App row under it). One body-s muted-fg line and the
// F1 external link «Source code»; where the line and the link do not share a line in a locale, the link wraps
// under the words. `tv`: no browser to open — the address stands under the line in code-s instead.
function LicencesNote({ tv = false }) {
  const words = <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>This app as a whole is licensed under GPL-3.0</span>;
  if (tv) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        {words}
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{LICENCES_SOURCE}</span>
      </div>
    );
  }
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', columnGap: 8, minWidth: 0 }}>
      {words}
      <BtnLink label="Source code" external />
    </div>
  );
}

// One component: its name over its licence, › 12 — an F19 link row; a tap opens the licence's text as the next
// step of the same container.
function LicenceRow({ name, licence, density, state }) {
  return <SettingsGroupRow density={density} label={name} value={licence} trail="link" state={state} />;
}

// The list: the note, then one section per group — an overline over one F19 block — 24 apart, from the top of the
// container's body. `platform` windows keeps Wintun; `row` wraps a row and `group` its block (TV's focus).
function LicencesList({ density, platform = 'android', tv = false, row = (item, node) => node, group = (children) => <SettingsGroup>{children}</SettingsGroup> }) {
  return (
    <Sections>
      <LicencesNote tv={tv} />
      {licenceGroupsFor(platform).map((g) => (
        <Section key={g.title} title={g.title}>
          {group(g.items.map((item) => <div key={item.name} data-licence={item.name}>{row(item, <LicenceRow {...item} density={density} />)}</div>))}
        </Section>
      ))}
    </Sections>
  );
}

// One licence's text: the paragraphs in body strong-muted, wrapping in full, 12 apart; never a field, never cut.
function LicenceText({ paragraphs = GPL3_OPENING }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {paragraphs.map((p, i) => (
        <p key={i} style={{ ...T.body, color: 'var(--strong-muted)', margin: 0, overflowWrap: 'break-word' }}>{p}</p>
      ))}
    </div>
  );
}

// Starts the nearest scroller at the row of `name`, so the cut falls between rows.
function ScrolledToLicence({ name, children }) {
  const marker = React.useRef(null);
  React.useLayoutEffect(() => {
    const apply = () => {
      const start = marker.current && marker.current.parentElement;
      let el = start;
      while (el && !(el.scrollHeight > el.clientHeight && getComputedStyle(el).overflowY === 'auto')) el = el.parentElement;
      const row = start && start.querySelector(`[data-licence="${name}"]`);
      if (el && row) el.scrollTop += row.getBoundingClientRect().top - el.getBoundingClientRect().top;
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  });
  return <div ref={marker} style={{ display: 'contents' }}>{children}</div>;
}

// The container. Desktop: the F12 drawer «Open-source licences», the list; a row opens its text in the same
// drawer with ← and the component's name as the title. `touch`: the tablet's drawer, at the phone's sizes (K36).
function LicencesDrawer({ open = null, touch = false, platform = 'windows' }) {
  return open ? (
    <RightDrawer title={open} back touch={touch}>
      <LicenceText />
    </RightDrawer>
  ) : (
    <RightDrawer title="Open-source licences" touch={touch}>
      <LicencesList density={touch ? undefined : 'desktop'} platform={platform} />
    </RightDrawer>
  );
}

// The phone: the F6 sheet without × (swipe, back, scrim), description in the header, up to 80 % (675); the
// body scrolls under the 36 fade. A row replaces the content with its text, ← in the icon's place.
// `scrolledTo` starts the list at that row.
function LicencesSheet({ open = null, scrolledTo = null }) {
  if (open) {
    return (
      <Sheet title={open} back close={false} maxHeight={PHONE_SHEET_MAX}>
        <LicenceText />
      </Sheet>
    );
  }
  const list = <LicencesList />;
  return (
    <Sheet title="Open-source licences" icon="description" close={false} maxHeight={PHONE_SHEET_MAX}>
      {scrolledTo ? <ScrolledToLicence name={scrolledTo}>{list}</ScrolledToLicence> : list}
    </Sheet>
  );
}

XP.specs.K20 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="About · desktop — the app, the core (Core — DRAFT) and the engines, and under them Support and Open-source licences">
        {desktopStageFor(STAGE_SIMPLE, <AboutTab />, 24)}
      </Specimen>
      <Specimen caption="Core copied — copy → check; Mihomo reported no version">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList copied="Core" versions={[...VERSIONS.slice(0, 3), { name: 'Mihomo' }]} />, 24)}
      </Specimen>
      <Specimen caption="an old core reports no tag of its own — no Core row, rather than «—»">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList versions={WITHOUT_CORE} />, 24)}
      </Specimen>
      <Specimen caption="ABOUT · phone — the versions, Support and Open-source licences, F19 groups">
        {stageFor(PHONE_COLUMN + 32, <AboutPhone />)}
      </Specimen>
      <Specimen caption="B-0687, a proposal · the links' block, desktop: Telegram group ↗ over Open-source licences ›, the pointer on the group">
        {desktopStageFor(STAGE_SIMPLE, <AboutLinks density="desktop" state="hover" />, 24)}
      </Specimen>
      <Specimen caption="B-0687, a proposal · the links' block, phone — rows of 48">
        {stageFor(PHONE_COLUMN + 32, <AboutLinks />)}
      </Specimen>
      <Specimen caption="Open-source licences · the F12 drawer body (504): the line about the work as a whole, the groups — the start of the list">
        {desktopStageFor(SET_DRAWER_BODY + 32, <div style={{ height: 520, overflow: 'hidden' }}><LicencesList density="desktop" platform="windows" /></div>, 16)}
      </Specimen>
      <Specimen caption="One licence's text — the next step of the same container (Mihomo, GPL-3.0)">
        {desktopStageFor(SET_DRAWER_BODY + 32, <div style={{ height: 520, overflow: 'hidden' }}><LicenceText /></div>, 16)}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K20-about.rules.md')} />
  </Spec>
);

Object.assign(window, {
  VersionRow,
  VersionsList,
  SupportRow,
  LicencesRow,
  ReceiveFromTvRow,
  COMMUNITY_SHOWN,
  AboutLinks,
  CommunityAddressRow,
  AboutTab,
  AboutPhone,
  LICENCES_SOURCE,
  LICENCE_GROUPS,
  LicencesNote,
  LicenceRow,
  LicencesList,
  LicenceText,
  LicencesDrawer,
  LicencesSheet,
});
