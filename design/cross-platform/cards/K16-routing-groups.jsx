// Area: settings | K16 · Routing, Advanced's groups: the ordered groups and the settings that belong to none, a group's header,
// menu and profile state, Applies to, Delete and New group.

// ── Routing · Advanced ──

// The server groups as the servers table names them: the user's own servers, and each provider.
const MY_OWN_SERVERS = 'My own servers';

// The groups as one ordered list, the core's tier order. `own` 'default' is My rules, the default group:
// it holds the DNS records and is neither renamed nor deleted. `own` true is a group the user made. Any
// other is a provider's group, which applies on its provider's servers and nowhere else. A group of the
// user's own applies on all servers, or with `servers` on the server groups the user ticked — MY_OWN_SERVERS
// and providers' names; a provider deleted leaves the set, and a set left empty applies nowhere. `dns` is
// what the group sets; a group that sets none has no `dns`.
const ROUTING_GROUPS = [
  { id: 'mine', name: 'My rules', own: 'default', on: true, dns: { servers: 'https://cloudflare-dns.com/dns-query\n1.1.1.1', direct: '1.1.1.1' } },
  { id: 'example-vpn-rules', provider: 'Example VPN', on: true, dns: { servers: '10.8.0.1', direct: '77.88.8.8' } },
  { id: 'not-a-vpn-rules', provider: 'NotAVPN', on: true, dns: { servers: '9.9.9.9', direct: '77.88.8.8' } },
  { id: 'work', name: 'Work', own: true, on: true, servers: [MY_OWN_SERVERS, 'Example VPN'] },
  { id: 'anonch-vpn-rules', provider: 'Anonch VPN', on: false },
  { id: 'surfshark-rules', provider: 'Surfshark', on: false },
];

// A group of the user's own whose only provider was deleted: its set is empty, so it applies nowhere.
const EMPTIED_GROUP = { id: 'streaming', name: 'Streaming', own: true, on: true, servers: [] };

const groupById = (id) => ROUTING_GROUPS.find((g) => g.id === id);
const groupName = (group) => group.name || group.id;
const appliesEverywhere = (group) => Boolean(group.own) && !group.servers;
const groupApplies = (group, server) => {
  if (appliesEverywhere(group)) return true;
  if (server.auto) return false;
  return group.provider ? group.provider === server.provider : group.servers.includes(server.provider);
};

// What a group of the user's own can be pointed at: the user's own servers first, then each provider.
const SERVER_GROUPS = [MY_OWN_SERVERS, ...ROUTING_GROUPS.filter((g) => g.provider).map((g) => g.provider)];

const ALL_SERVERS = 'All servers';
const NO_SERVERS = 'No servers';
const providerServers = (provider) => `${provider} servers`;
const serverGroupLabel = (name) => (name === MY_OWN_SERVERS ? name : providerServers(name));

// A group's second line: where it applies.
function groupScope(group) {
  if (group.provider) return providerServers(group.provider);
  if (!group.servers) return ALL_SERVERS;
  return group.servers.length ? group.servers.map(serverGroupLabel).join(', ') : NO_SERVERS;
}

// The groups column: 256 of list between the page's 24 paddings, a border line at its right; the content
// column takes the rest with the same 24.
const ORDERED_GROUPS_COLUMN = 256;
const ROUTING_RIGHT_ADVANCED = DESKTOP_ADVANCED_BODY + 32 - (ORDERED_GROUPS_COLUMN + 48) - 48;

const FAKE_IP = { label: 'Enable FakeIp', description: 'Shows domains in Routing Inspector' };

// The settings that belong to no group, at the top of the groups column over a divider. Desktop: rows of
// the column's 256, padding 0 12 so their controls end where the groups' toggles do — Catch All 40 with
// direct | proxy, FakeIp with its description under the label (it wraps, never cut) and the checkbox.
// Phone: one F19 block — Catch All 48, FakeIp 56.
function UngroupedSettings({ phone = false }) {
  if (phone) {
    return (
      <SettingsGroup>
        <SettingsGroupRow label={CATCH_ALL} control={<OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />} />
        <SettingsGroupRow label={FAKE_IP.label} description={FAKE_IP.description} control={<Checkbox on />} />
      </SettingsGroup>
    );
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 12px', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{CATCH_ALL}</span>
        <OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />
      </div>
      <div style={{ minHeight: LIST_ROW, boxSizing: 'border-box', padding: '8px 12px', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <span style={{ ...SET_LABEL, ...ONE_LINE }}>{FAKE_IP.label}</span>
          <span style={SET_DESCRIPTION}>{FAKE_IP.description}</span>
        </div>
        <Checkbox on />
      </div>
    </div>
  );
}

// A group row: 48 (a list row with its second line), padding 0 12 0 4, radius 12 — the drag handle
// (drag_indicator 16 muted in 24), the order number in code-s muted, the name in body over where the
// group applies, the toggle. Under the pointer surface; selected SELECTED_ROW, no ring.
function OrderedGroupRow({ order, name, sub, on, selected = false, hover = false }) {
  return (
    <div role="tab" aria-selected={selected} title={name} style={{ height: 48, boxSizing: 'border-box', padding: '0 12px 0 4px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, flexShrink: 0, background: selected ? SELECTED_ROW : hover ? 'var(--surface)' : 'transparent' }}>
      <span aria-label="Drag to reorder" style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, cursor: 'grab' }}>
        <Icon name="drag_indicator" size={16} color="var(--muted-fg)" />
      </span>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 12, textAlign: 'right', flexShrink: 0 }}>{order}</span>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
        <span style={{ ...T.body, color: 'var(--fg)', ...ONE_LINE }}>{name}</span>
        {sub && <span style={{ ...SET_DESCRIPTION, ...ONE_LINE }}>{sub}</span>}
      </div>
      <Toggle on={on} />
    </div>
  );
}

// Under the list, one line on how the order works (a draft string).
const ORDER_NOTE = 'The first group that applies wins';

const PREVIEW = { icon: 'visibility', label: 'See what applies to a server' };

// The way into the preview of one server's routing: not a setting, so it does not look like a row or a
// button of the list — the whole column's width, the control's height, radius 8, a 1 px dashed
// strong-muted border and no fill, the visibility icon 16 and the label in label-s, centred. It stands at
// the column's foot, 24 under the order note, out of the settings' way (a draft string).
function PreviewAction({ state = 'calm' }) {
  return (
    <div role="button" style={{ height: 'var(--control)', boxSizing: 'border-box', borderRadius: 8, border: '1px dashed var(--strong-muted)', background: state === 'hover' ? 'var(--surface)' : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8, color: 'var(--fg)', minWidth: 0, flexShrink: 0 }}>
      <Icon name={PREVIEW.icon} size={16} />
      <span style={{ ...T.labelS, ...ONE_LINE }}>{PREVIEW.label}</span>
    </div>
  );
}

// The groups column: the settings that belong to no group, a 1 px border divider 12 above and under it,
// then every group in one ordered list — the user's and the providers' together, each saying where it
// applies — then 8 under it «New group» (F1 secondary, 32 on the desktop, across the column on the phone),
// which opens the New group drawer or sheet, 8 under that the order note, and 24 under it the preview
// action. The phone draws the settings as a block of their own over the list (`top` false).
function OrderedGroupsList({ groups = ROUTING_GROUPS, selected = 'mine', hover = null, phone = false, top = !phone }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {top && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 12, minWidth: 0 }}>
          <UngroupedSettings />
          <div style={{ height: 1, background: 'var(--border)', flexShrink: 0 }} />
        </div>
      )}
      {groups.map((g, i) => (
        <OrderedGroupRow key={g.id} order={i + 1} name={groupName(g)} sub={groupScope(g)} on={g.on} selected={selected === g.id} hover={hover === g.id} />
      ))}
      <div style={{ paddingTop: 8, display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <BtnSecondary label="New group" icon="add" block={phone} style={phone ? undefined : { alignSelf: 'flex-start' }} />
        <span style={{ ...SET_DESCRIPTION, padding: phone ? 0 : '0 12px' }}>{ORDER_NOTE}</span>
      </div>
      <div style={{ paddingTop: 24, display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <PreviewAction />
      </div>
    </div>
  );
}

// The ⋮ of the selected group: a group of the user's own is renamed, exported and deleted; the default
// group and a provider's are only exported. Delete opens the F13 confirmation.
const GROUP_MENUS = {
  own: [
    { icon: 'pencil', label: 'Rename' },
    { icon: 'upload', label: 'Export' },
    { icon: 'delete_forever', label: 'Delete', danger: true },
  ],
  fixed: [{ icon: 'upload', label: 'Export' }],
};

const groupMenu = (group) => (group.own === true ? GROUP_MENUS.own : GROUP_MENUS.fixed);

// A provider's group is the subscription's: its rules stay editable, and the next update of the
// subscription puts them back (a draft string).
const PROVIDER_RESET = 'Changes are reset when the subscription updates';

// A routing profile that came on a subscription over http is not applied until the user says so: the
// status in body-s warning-fg, the app's warning tone for http, as text alone — the column gets no ring
// — and 8 under it the F1 secondary «Apply», which applies it; then both are gone. The entries the
// provider's profile left out are counted in one body-s muted line: alone when nothing waits, 8 under Apply
// when both (draft strings).
const PROFILE_PENDING = 'Routing profile not applied';
const leftOut = (n) => `${n} ${n === 1 ? 'entry' : 'entries'} left out`;

function ProviderProfileState({ pending = false, omitted = 0 }) {
  if (!pending && !omitted) return null;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, alignItems: 'flex-start', minWidth: 0 }}>
      {pending && <span style={SET_WARNING}>{PROFILE_PENDING}</span>}
      {pending && <BtnSecondary label="Apply" />}
      {omitted > 0 && <span style={SET_DESCRIPTION}>{leftOut(omitted)}</span>}
    </div>
  );
}

// A group of the user's own whose set of server groups is empty is in force nowhere (a draft string).
const APPLIES_NOWHERE = 'Applies to no servers';

// The selected group's header: its name in the title role and its ⋮ (F18) at the column's edge, the menu
// right-aligned under it; a provider's group carries the reset line under it in body-s muted, and 8 under
// that its profile's state (`profile`: { pending, omitted }). A group of the user's own left with no server
// group says, 4 under its name in body-s warning-fg, that it applies nowhere. `menu` opens the ⋮, with
// an item's state ({ Delete: 'hover' }).
function RoutingGroupHeader({ group, menu = null, profile = {} }) {
  const items = groupMenu(group).map((item) => ({ ...item, state: (menu && menu[item.label]) || 'calm' }));
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <div style={{ minHeight: 'var(--control)', display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <span style={{ ...SET_TITLE, flex: 1, ...ONE_LINE }}>{groupName(group)}</span>
        <Menu items={items} open={Boolean(menu)} anchor={{ end: true }} />
      </div>
      {group.servers && !group.servers.length && <span style={SET_WARNING}>{APPLIES_NOWHERE}</span>}
      {group.provider && <span style={SET_DESCRIPTION}>{PROVIDER_RESET}</span>}
      {group.provider && (
        <div style={{ paddingTop: 4, minWidth: 0 }}>
          <ProviderProfileState {...profile} />
        </div>
      )}
    </div>
  );
}

const APPLIES_TO = { icon: 'vpn_lock', title: 'Applies to' };
const SELECTED_SERVERS = 'Selected servers';

// A value the group cannot change, drawn as a locked field: the F2 field's box (bg, radius 8, 32 on both
// platforms, padding 0 12), its ring a step quieter than an editable field's (border), the value in body
// strong-muted and lock 12 muted-fg at its end. Nothing opens it: no hover, no focus.
function LockedField({ value }) {
  return (
    <div aria-readonly="true" style={{ height: 32, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, background: 'var(--bg)', boxShadow: ring('var(--border)'), display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, flexShrink: 0 }}>
      <span style={{ ...T.body, color: 'var(--strong-muted)', ...ONE_LINE }}>{value}</span>
      <Icon name="lock" size={12} color="var(--muted-fg)" />
    </div>
  );
}

// The radio 16 and its gap 12: a checkbox row this far in, by its own padding, puts its mark under the
// label of the choice it belongs to.
const UNDER_CHOICE_LABEL = 28;

// Where a group of the user's own applies, open under its row: «All servers» (the default), or «Selected
// servers» and, under its label, the server groups as checkbox rows — the user's own servers, then each
// provider. Any set may be ticked; a set left empty applies nowhere, never on all servers. Rows 8 apart on
// the phone, 0 on the desktop (draft strings).
function AppliesToChoice({ group }) {
  const all = !group.servers;
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      <ChoiceRow label={ALL_SERVERS} selected={all} />
      <ChoiceRow label={SELECTED_SERVERS} selected={!all} />
      {!all && (
        <div role="group" style={{ paddingLeft: UNDER_CHOICE_LABEL, display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
          {SERVER_GROUPS.map((name) => (
            <ChoiceRow key={name} mark="checkbox" label={serverGroupLabel(name)} selected={group.servers.includes(name)} />
          ))}
        </div>
      )}
    </div>
  );
}

// Every group says where it applies, as the first row of its head. A provider's group applies on its
// provider's servers alone: they stand in a locked field. A group of the user's own carries the server
// groups it applies to as the row's value and › 12; a tap opens its choice in a drawer (desktop) or a
// sheet (phone), AppliesToDrawer and AppliesToSheet. Desktop: a DisclosureRow. Phone: a row of the group's
// F19 block, the value as its second line.
function AppliesToRow({ group, phone = false, state }) {
  if (group.provider) {
    const field = <LockedField value={providerServers(group.provider)} />;
    if (phone) return <SettingsGroupRow icon={APPLIES_TO.icon} label={APPLIES_TO.title} control={field} />;
    return <DisclosureRow icon={APPLIES_TO.icon} title={APPLIES_TO.title} kind={null} control={field} />;
  }
  const value = groupScope(group);
  if (phone) return <SettingsGroupRow icon={APPLIES_TO.icon} label={APPLIES_TO.title} value={value} trail="link" state={state} />;
  return <DisclosureRow icon={APPLIES_TO.icon} title={APPLIES_TO.title} kind="link" value={value} state={state} />;
}

// «Applies to» of a group of the user's own: the choice as the body of the F6 sheet without × on the phone
// and of the F12 drawer on the desktop, titled with the row's label. A tap changes it at once and the panel
// stays open, so a set of server groups is ticked in one visit; closing keeps what is set.
function AppliesToSheet({ group }) {
  return (
    <Sheet title={APPLIES_TO.title} icon={APPLIES_TO.icon} close={false} maxHeight={PHONE_SHEET_MAX}>
      <AppliesToChoice group={group} />
    </Sheet>
  );
}

function AppliesToDrawer({ group }) {
  return (
    <RightDrawer title={APPLIES_TO.title}>
      <AppliesToChoice group={group} />
    </RightDrawer>
  );
}

// The confirmation Delete opens (F13): the title names the group, the body says its rules go with it
// (draft strings).
function DeleteGroupDialog({ group = groupById('work'), desktop = false }) {
  return <Dialog icon="delete_forever" title={`Delete "${groupName(group)}"?`} body="Its rules are deleted with it." verb="Delete" desktop={desktop} />;
}

// What a new group starts from: nothing, a copy of another group's rules, or rules imported from a file
// or a link.
const NEW_GROUP_SOURCES = [
  { id: 'empty', label: 'Empty' },
  { id: 'copy', label: 'Copy rules from another group' },
  { id: 'file', label: 'Import from file' },
  { id: 'link', label: 'Import from link' },
];

// The New group form, the F12 drawer's body on the desktop and the F6 sheet's on the phone: «Name» over the
// F2 app-input, then the source as choice rows. Copy rules from another group opens, 4 under its row, the
// K14 select of the group to copy (`from`, any group, a provider's included): its rules are copied once, on
// Create, and the new group is the user's — it does not follow the provider's later updates. Import from
// link opens the app-input for the address 4 under its row, Import from file picks the file on Create. A new
// group applies to all servers until its Applies to is changed. Footer: the F1 secondary «Create» across
// the width, disabled until the group has a name (draft strings).
function NewGroupForm({ name = '', source = 'empty', link = '', from = 'example-vpn-rules', nameState = 'focused' }) {
  const held = {
    copy: <SettingsSelect value={groupName(groupById(from))} />,
    link: <Field type="app-input" state={link ? 'filled' : 'default'} value={link} placeholder="https://" />,
  };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={SET_LABEL}>Name</span>
        <Field type="app-input" state={nameState} value={name} placeholder="Group name" />
      </div>
      <Section title="Rules">
        <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
          {NEW_GROUP_SOURCES.map((o) => (
            <div key={o.id} style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <ChoiceRow label={o.label} selected={o.id === source} />
              {o.id === source && held[o.id]}
            </div>
          ))}
        </div>
      </Section>
    </div>
  );
}

function NewGroupFooter({ valid = false }) {
  return <BtnSecondary label="Create" state={valid ? 'calm' : 'disabled'} block />;
}

function NewGroup({ container = 'drawer', ...form }) {
  const footer = <NewGroupFooter valid={Boolean(form.name)} />;
  if (container === 'sheet') {
    return (
      <Sheet title="New group" close={false} footer={footer}>
        <NewGroupForm {...form} />
      </Sheet>
    );
  }
  return (
    <RightDrawer title="New group" footer={footer}>
      <NewGroupForm {...form} />
    </RightDrawer>
  );
}

Object.assign(window, {
  ROUTING_GROUPS,
  EMPTIED_GROUP,
  groupById,
  groupName,
  groupApplies,
  groupScope,
  ORDERED_GROUPS_COLUMN,
  ROUTING_RIGHT_ADVANCED,
  UngroupedSettings,
  PreviewAction,
  OrderedGroupsList,
  ProviderProfileState,
  RoutingGroupHeader,
  AppliesToChoice,
  AppliesToRow,
  AppliesToSheet,
  AppliesToDrawer,
  DeleteGroupDialog,
  NewGroupForm,
  NewGroupFooter,
  NewGroup,
});
