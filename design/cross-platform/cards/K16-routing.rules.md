# K16 · Routing — rules under the card
Status: proposal #1368

## The model and the layout

- Both modes edit the same data: an ordered list of rule groups (My rules — the default group, the person's own
  groups, and each provider's group). Each group has its rules, Split tunneling, Geo files and DNS (K19). Outside
  the groups — Catch All and FakeIp. Standard is a projection: what it cannot show (keyword, regexp, full, a
  provider's process) is not deleted, and it is counted as one F1 link, «3 more rules in Advanced mode».
- Where a group applies (B-0398). A provider's group — only on that provider's servers, and this does not change.
  A group of the person's own (and My rules) — on every server («All servers», the default) or on any set of
  server groups marked with checkboxes: the person's own servers (My own servers) and any providers. A provider
  removed from the set leaves the set. A set that has emptied — the group applies nowhere, and it says so in the
  header. It does not widen to every server. An example: 1 My rules on all, 2 Example VPN, 3 NotAVPN, 4 Work on My
  own servers and Example VPN servers — on a server of the person's own, 1 and 4 are in force; on a NotAVPN
  server, 1 and 3; on an Example VPN server, 1, 2 and 4. With Auto across providers — only the groups for every
  server. Each group has a toggle, on or off. The first group in order that applies wins (for process rules too).
  DNS is the first applying group's that sets it. The list of groups does not depend on the server: what is in
  force for a server is shown by the preview «See what applies to a server».
- The page is sections, not cards: an overline and rows. 24 between sections, 12 from the heading to the rows.
  A list's rows are one F19 block, as on the phone, with no gap (on the desktop 40, and 48 with a second line; on
  the phone 48 and 56). The main sections do not collapse. Only a provider's rule list collapses. In a row, every
  control is one height and on one axis.
- The outbound selector: segments side by side, 24 (32 beside a field of 32), padding 0 8, label 14/20, the row
  rounded 8. Unselected — the outbound's own accent-bg underlay, the text fg. Selected — its accent as the fill,
  the text bg. Keyboard focus — an F1 ring of 2px focus (strong-muted) with an inset of 2 outside the segment,
  over the neighbours. The gap of 2 between the ring and the segment is painted bg — so the ring is separate both
  from the filled selected segment and from the tinted neighbour. The colour is neutral, not accent-blue-fg: a
  blue ring on a selected direct, filled with the same blue, held only on the gap. The arrows move the choice from
  segment to segment, and the focus goes with it.
- The outbound selector whose labels do not fit (#784, the person, 2026-12-16) takes K14's forms by K14's rule
  («Segments that do not fit»): one row, two even rows, a column with the check. Its own numbers: the line is label,
  20, so a row of 32 is 40 at 1.4 and 52 at 2.0, a row of 24 is 32 and 44, and a column's row is 48 and 60. Padding
  0 8 in rows and 0 12 in the column. The separator is a gap of 1 that shows the ground, between rows and between
  cells; the one row has none. Four choices: rows 81 and 105, the column 195 and 243. In rows and in the column the
  switch fills its column's width; one row keeps its natural width. Radius 8 on the outer corners, no ring. The check
  is bg, as the chosen label. A press does not change a fill. The focus ring is the one row's, outside the segment and
  over every neighbour, above and below too. An outcome a rule cannot take is left out, not disabled.
- An edit takes hold by itself: while connected the app reconnects a moment after the last one, or once the open container
  or the television's choice in place closes, half a minute after the last touch at the latest, and says nothing (the person, 2026-12-24). A change that does not take hold is told by the connect failure's toast. × on a record — a toast «Rule removed» (a success, accent-green) with «Undo»,
  and no dialog.

## Standard

- The toolbar: on the desktop one row of 32 — an F1 secondary «Add rule» on the left, Routing mode «All through
  VPN | Selected only» at the column's right edge (the segments raised to 32, the button's height). On the phone
  «Add rule» at the full width, and 8 under it the segments at the full width.
- The mode's list — an overline BYPASS VPN or THROUGH VPN. Empty — one row «No rules». BLOCK: first a preset row
  «Ads and trackers» with a toggle, then the records. PROVIDER RULES: a provider's group — a surface block with
  no ring (radius 8 on the desktop, 12 on the phone) with a header row (a chevron, the name, a tag «Its servers
  only» — a draft, a toggle; opened — the rules read-only in the same block), then a row «Priority: My rules |
  Provider rules». The provider row's toggle ends at the inset of 12, like the column's other rows. The label
  «Priority» and the segments stand on one line while they fit whole. When they do not (a long translation, a
  narrow column), the segments go under the label, to the left, and the row grows — neither the label nor a
  segment is cut. In Standard a provider's group applies only to its own servers, and the person's rules apply to
  all. There is no «Applies to», and the set of servers marked for a group of one's own in Advanced does not act
  here.
- The last section is DNS SERVER (K19, DnsStandard). Standard does not show the Connection tab, and it has no DNS
  tab or screen of its own.
- A record's row is a row of one F19 block, on the desktop and on the phone: on the desktop 40, and 48 with a
  status (on the phone 48 and 56). Padding 0 12, border lines with an inset of 12 between the rows. Hover is
  surface2 on the row. A column of 24 (public, an app icon of 24, a flag or a code on a plate of 24×16, lan), the
  value in code-s and a tag in body-s muted (Site, App, Country, IP address), a status «Downloading…» with a bar,
  «IP only», the reason a record does not apply, in muted with the row itself at 0.4 — «Geo file missing», «Not
  supported on Android» (drafts), «Overrides Example VPN rule», × 12 in a slot of 32.
- Where a line's parts do not fit — a large text size — what does not fit goes under, at the left edge, and nothing is
  cut (K27's rule for its time; approved 2026-12-22, #909, NM68): the bar and the size go together under «Downloading…», the bar
  taking what the size leaves, 24 at least; the tag goes under the value. The row grows, 8 above and below. Rejected:
  dropping the bar or the size — a long download then reads as stuck.
- An app rule — in the Standard list, and in a provider's rule rows — carries the app's icon of 24 in the column
  of 24. In the Advanced table (RuleRow) the icon of 16 stands on the value's first line, 8 before it. An app's
  icon is its own, of the installed app, clipped to a circle, and the same in every theme. Until it has arrived,
  for an app with no icon, or one that is not installed — a placeholder: a surface3 disc with a border ring and
  grid_view (the App type's glyph) in muted-fg — 16 in 32, 12 in 24, and no glyph in 16. The pictures on the
  pages are made-up placeholders, not logos.
- Phone: the rows of one list are one block, an F19 settings group. A row of 48, and 56 with a status, padding 0
  12, border lines with an inset of 12 between the rows. × 12 ends at the row's inset, like a chevron. BLOCK — the
  preset and the records in one block. In PROVIDER RULES the providers' groups stay their own surface blocks — a
  group has its own content. Priority under them is a block of one row, and the segments in it are a surface2
  plate with no ring.

## A rule that waits for its geo file

Approved 2026-12-23, #1001. Ads and trackers, a country, and in Advanced a geosite or geoip rule need a file that may not be
there yet. It comes in a second, in half a minute, or not at all.

- Coming — the rule's second line is «Downloading…» with the bar and the size, on Ads and trackers as on a country's
  record (NS37, NM70, TB44, TV181). Until the size is known the words stand alone. The row grows as for any status, the
  switch is on and nothing is dimmed or blocked. The line stands only while a file is coming: with the file
  already there, turning a rule on shows nothing.
- There — the line goes, and the rule takes hold by itself (NS38, NM71, TB45, TV182). Any other change made while a file for
  this connection is coming waits for it, half a minute at the longest, and one reconnect takes them all.
- It did not come — the reason from geo.refresh.* in danger-fg in the same line, wrapping, never cut. In Standard the
  row gets Refresh, K17's F1 ghost reset, before the switch or the × (NS39, NM72, TB46): Standard has no Geo files row. No
  toast: the session runs as it did. The rule stays on. An automatic retry shows «Downloading…» again, and Refresh does so
  at once.
- Another change beside it does not wait. A rule without its file stops neither a Connect nor a Reconnect, whatever it does with its
  sites (the person, 2026-12-24): the session runs without it, and the other change takes hold as usual.
- Connect asks for the file again once the VPN is up, also where it failed a moment before: with the Kill switch on it can come only
  then. Until it is there a blocked site is not blocked, and the row says so; under Only selected K4's warning tells of sites that go direct.
- Not there and nothing bringing it — after a restart, or with background downloads held: «Not downloaded yet» in muted, K17's word,
  with the same Refresh. «Geo file missing» stays for a file that is there and has no such country, or no
  such list for Ads and trackers, whose switch stays on.
- Two rules, one file — each waiting row shows the same line with the same numbers, and Refresh on either row
  fetches for both. A country that waits for both files adds their sizes up; while one size is not known, the words alone.
- Turned off or removed while the file comes — the line goes at once with no toast, since the session never had the
  rule; a change to something else that waited for it then takes hold. The download is not stopped: turned on again, the
  row picks up the same progress.
- Leaving and coming back — the download is the app's, not the screen's: the row shows where it stands.
- Not connected — the same lines. A Disconnect ends the wait. A connection that began without a rule's file,
  the person's own or a provider's (K4), takes it up by itself once the file is there, with no press and no toast (the person,
  2026-12-24).
- In a group that is switched off a rule fetches nothing and says nothing. Switching the group on fetches at once.
- Advanced — under the rule's row, where a left-out reason stands: «Downloading…» in muted with no bar, or the reason in
  danger-fg with no ring, the row not dimmed (NP45, NP46, NM73, NM74). The Geo files row says «Downloading…» too, and the
  bar and Refresh are in its panel (K17). A group can hold dozens of such rules, and a moving bar under each is noise.
- On the TV the focus stays on the row (K35).
- Rejected: an F1 loader in place of the switch — it hides the state and the way to turn it off, and says nothing of how long;
  a loader beside it — a second way to say what the bar says; the toast at the press with Reconnect inactive — a
  message that asks for what cannot be done; a toast for the start or the failure — the row already says it, and a
  toast leaves in seconds; turning the switch back off after a failure — it undoes the person's choice.

## Add rule

- An F12 drawer on the desktop, an F6 sheet with no × on the phone. The title «Add rule». The step indicator is
  two bars of 4, 8 apart, the finished ones accent-green. Choice rows — 40 with no gap in the drawer, 48 and 8
  apart in the sheet. Step 1 is four choice rows: Site (public), App (grid_view), Country (language), IP address
  (lan). A press goes to step 2, where ← returns.
- Step 2. Site — an app-input «Domain» with the example example.com, and the check in the message line. A domain
  from the opposite list — a warning «Moves from Through VPN» in the same line. Add is available and moves it.
  App — the K18 body: a search and rows with checkboxes, and several can be chosen. Country — a search and the
  countries as choice rows with a flag or a code, the device's region first, one chosen. IP address — an app-input
  «IP address or range» (192.168.0.0/16).
- Pinned at the bottom: the segments «Bypass VPN | Block» (or «Through VPN | Block») — by default the main list's
  action. For App, Block is unavailable, and under it «Apps can't be blocked». An F1 secondary «Add» at the full
  width (with apps, «Add 2»), inactive until the value is valid. After Add the container closes, and the record
  is in its list.

## Advanced

- The groups column is 256 between insets of 16, with a border line on the right. At the top, the settings
  outside the groups, as column rows with padding 0 12 (the controls end where the groups' toggles end): Catch
  All 40 with direct | proxy, Enable FakeIp — the label, under it the description (it wraps, and it is not cut),
  a checkbox. 12 below, a border separator of 1px, and 12 below that, the groups.
- Every group in one ordered list: a handle, a number, the name, and on a second line where the group applies
  («All servers», «Example VPN servers», the marked server groups comma-separated, or «No servers»; there is no
  rule count), a toggle. 8 under the list, an F1 secondary «New group» (+), and 8 below a line of body-s muted
  «The first group that applies wins». 24 below, at the bottom of the column — «See what applies to a server». It
  is not a setting and not a list button, so it has its own look: the full width of the column, the control's
  height, radius 8, a dash of 1px strong-muted with no fill (hover surface), a visibility icon of 16 and label-s,
  centred. The lines are drafts.
- The content column, with an inset of 24, scrolls as a whole and is shown from the start in the frame. The
  group's header — the name in the title role and ⋮ (F18, the menu at the right edge): a group of the person's
  own has Rename, Export, Delete (danger, opens F13). The default group and a provider's group have only Export.
  Under a provider group's header, 4 below, a line of body-s muted «Changes are reset when the subscription
  updates» (a draft): its rules and DNS are edited, and a subscription update puts them back. DNS records of one's
  own are available in every group you own (K19). 8 under that — the provider profile's state. A profile that arrived over an
  http subscription is not applied until a press — a line of body-s warning-fg «Routing profile not applied» (the
  http warning's tone, text only, no ring on the column) and 8 below an F1 secondary «Apply». After Apply both
  disappear. Records the provider's profile left out — one line of body-s muted «3 entries left out»: on its own,
  when nothing is waiting, or 8 under Apply. The lines are drafts. There is no import into a group: an import is
  a New group from a file or from a link.
- Under the header, rows of 40 with no gap: Applies to, Split tunneling ›, Geo files › and DNS › (an icon of 16,
  row-title, the value in body muted-fg and a glyph of 12 muted-fg at the end; hover surface2), then the Rules
  section. A row opens nothing in place: the value stands in it on one line with an ellipsis, and the settings
  open in an F12 drawer on the desktop and in an F6 sheet with no × on the phone, one panel at a time (B-0438;
  K17, K19). What opens from a panel is a step of the same panel, not a second one.
- Applies to (vpn_lock) — on every group, only in Advanced. A provider's group: a locked field at the edge — an F2
  field box of 32, a border ring (one step quieter than an editable field's), «Example VPN servers» in body
  strong-muted and lock 12 muted-fg at the end. No glyph, no hover and no focus — it does not open. A group of the
  person's own: the value in body muted-fg at the edge — «All servers», or the marked server groups
  comma-separated, «No servers» for an empty set — and ›. A press opens the «Applies to» panel (vpn_lock): K16
  choice rows «All servers» and «Selected servers», and under the selected «Selected servers» label the server
  groups as rows with an F3 checkbox: My own servers, then each provider («Example VPN servers»). The choice
  applies at once and the panel stays open. Closing leaves the set as it is. Any set can be marked. An empty set
  does not mean «every server». When the set has emptied — in the group's header, 4 under the name, a line of
  body-s warning-fg «Applies to no servers». The lines are drafts.
- New group: an F12 drawer on the desktop, an F6 sheet with no × on the phone, «New group»: «Name» and an
  app-input, a Rules label — the choice rows Empty, Copy rules from another group, Import from file, Import
  from link. Copy rules from another group opens a K14 select under the row, of the group whose rules are copied
  — any group, a provider's too. The copy is once, at Create. The new group is one's own. It does not receive the
  provider's updates. Empty, copy and link start on All servers. Import from link reveals an address field.
  The full-width F1 secondary Create needs a name and the selected source. Delete opens F13 «Delete "Work"?»,
  «Its rules are deleted with it.», Cancel and Delete.

## A group’s file

- Export (NM90–NM92, NP55–NP57, #1232) writes a JSON profile. A rule to a server, a provider’s Auto or
  a chain stays out. If the file still has content, ask first in neutral F13 with warning, «Export without
  4 rules?», «Rules to servers, Auto and chains will not be in the file», Cancel and Export. Count each
  excluded rule once. Without omissions go straight to Save. If nothing remains, show just the F8 warning
  with that explanation, or «No rules» for an empty group. Neither opens Save.
- New group › Import from file opens the picker on that row, also to choose again. Cancel preserves the
  draft. A refused profile leaves the previous choice under an F8 warning (NM95, NP60). Fill an empty Name
  from the profile name, else the first geo host if present. Create with a duplicate name keeps the preview
  and shows «A group with this name exists» under Name (NM94, NP59).
- The preview (NM88, NM96, NM89, NP53, NP54) sits below Import from file, above Import from link.
  Keep Create pinned. A file with just a DNS record can create a group with zero rules (NM97, NP61).
  The summary on surface2 shows Rules, Custom DNS records if any, Applies to, Priority,
  geo addresses, DNS through VPN and DNS bypassing VPN, then Domain Strategy where set. Each address wraps
  in full. A picked file can restore home DNS, resolver suffixes, records and local or http geo addresses.
  Show such geo addresses and the record count in warning-fg. A through-VPN resolver that may go direct
  (local, +local or a # suffix) appears under DNS bypassing VPN in warning-fg. Explicit bypass DNS stays fg.
- Show omissions beside their setting in warning-fg, with counts for providers, records and resolvers,
  «Geo file address refused» or «Domain Strategy refused» for those values. A restricted scope keeps only
  unique provider matches by name. No matches means No servers. The switch comes back, with «The group
  will be off» under the summary when off. Priority shows the new place at the end, never the old position.
- Count rules that can bypass the VPN in the F5 warning. In the scrolling list, records come first, with a
  DNS chip, the name and each address beneath it in warning-fg. Records and bypass rules take a warning-mark
  ring, bypass rules also the warning glyph. Values wrap. Rules come back in reject, direct, proxy order,
  the first match kept for repeated matchers. The new group is independent even for a provider’s file.

## What applies and Rules

- The «What applies» preview (an F12 drawer on the desktop, an F6 sheet on the phone), read only. At the top, the
  server — select-server-btn, as on Home (a surface2 fill on surface; Change on the desktop, › on the phone),
  chosen as on Home — a provider, then a server, Auto across providers among the options. The default is the
  server from Home. Below, sections 24 apart. GROUPS — the groups in force, in order (a number, the name, where it
  applies). DNS — the servers and the Domain Strategy in force, and on the overline's row «From My rules». BLOCK,
  DIRECT, ROUTE TO, PROXY — in the order the core applies them (block > direct > routes to a server, a group or a
  chain > proxy), with the count on the overline's row. A rule is a type chip in a column of 96, the value in
  code-s (it wraps), the group in body-s muted at the end. In ROUTE TO, 4 under the value, on the value's and the
  group's columns — arrow_forward 12 muted and the target, as the rules table writes it: a server as flag and
  name, a group as vpn_lock 12 and «<Provider> Auto», a chain as the servers one per line of 16 with numbers. A
  server a provider's profile names in `routes` is a server. A rule an earlier group decides is not shown. The last line is
  «Everything else → Proxy» — the Catch All outcome in the outbound's colour. The lines are drafts.
- Rules is a section, not a card. A row of 32 — the overline RULES, an F2 compact search at a fixed width of 240,
  «Table | Text» raised to 32. Every control is 32, centred on the row. There is no chevron — a main section does
  not collapse. 8 under it, the filter chips, or «3 selected» with Direct, Proxy, Block, Delete — compact 24,
  wrapping at the column's edge. The search does not give them its width.
- The rule rows lie on the page. No fill at rest, hover surface2, a marked one a surface3 fill with no ring, and
  it does not change under the pointer. The checkbox is F3 as it is. Radius 8, the rows 4 apart, so two marked
  ones do not merge into one fill. A type chip — a surface3 fill, with no ring.
- A rule's value is not cut (F2, «Width and wrapping»): it wraps at a token boundary (/ . : ,), the row grows by
  lines of 16, and the checkbox, the type, the outbound and the actions stay on the first line. An error under
  the row starts at the type's column. The budget is the row's width, and it is not cut.
  Variant A was chosen 2026-12-15, heights measured: the value wraps, and the list measures each row. The
  same rows on one line with an ellipsis stay in `design/explorations/737-rule-row.html`.
- Adding and editing on the desktop are an F12 drawer with the phone's form (K21, NM24–NM26). An F1 secondary
  «Add rule» with + at the full width, under the Rules heading's row (it is absent in a selection), opens an empty
  «Add rule». A pencil on a rule's row opens «Edit rule» with its values. Type — an F1 secondary 32 (the desktop
  drawer's controls are 32, F12) with one choice, wrapping. The chosen one is the green of a chosen control
  (PICKED). The types are domain, full, keyword, regexp, geosite, geoip, ip/cidr, app, process. Value — an F2
  field in code with a message line. Action — an outbound of 32, and with server, 8 under it, a target of 32 at
  the full column. The footer: Add — an F1 secondary at the full width, inactive with no value. In Edit rule —
  Delete (F1 danger) and Save side by side. A press on the target replaces the drawer's content with the Route to
  choice and a ←. Add and Save stay inactive until there is a target. The drawer closes after Add, Save and
  Delete.
- Text is an editor with line numbers. A line wraps at a token boundary. An error, with its mark and its message,
  is the full width of the text's column, and it is not cut. Save is inactive beside Cancel.

## The outcome — a server, a group, a chain (B-0182)

- Besides reject, direct and proxy, a rule can name where its traffic goes: a server (a provider's, or one's own),
  a group — the provider's balancer, its Auto — or a chain of 2–3 servers, where the last one lets the traffic
  out (B-0177). Auto across providers, groups in a chain, and a server twice are not allowed. app: and process:
  rules do not take this outcome: app has direct | proxy, process has reject | direct | proxy. Advanced only:
  Standard does not show such rules, and it counts them in «N more rules in Advanced mode».
- The outbound: a fourth segment «server» (DRAFT) in proxy's colours — the traffic still goes through the VPN.
  Chosen — 8 under the outbound, the target: a K14 select box (bg, a strong-muted ring, fg under the pointer) at
  the full width of the column. A flag 16×12 and the name in body. A group has vpn_lock 16 and «Example VPN
  Auto». A chain has the servers with arrow_forward 12 muted between them. Names are cut with an ellipsis (F7).
  At the end, arrow_forward_ios 12 muted. Empty — «Choose a server» in muted, and Add is inactive.
- In the table the outcome in the RULE column is the target's name in fg with its mark, as everywhere a target is
  named (K24, What applies). The proxy colour stays only on the selector's «server» segment. A server — the flag
  and the name in code-s. A group — vpn_lock 12 and «<Provider> Auto». A chain — the servers one per line of 16, a
  muted code-s number before each, and the rule's row grows by a line for each further server. A name in a
  provider's `routes` is that provider's server of that name (several with one name — a group), and it is written
  as a server; a chain of names is written as a chain.
- No target — the server was deleted, the provider removed it, a chain lost a server, a server's key or address
  changed. The rule blocks what matched. It is not proxy and not direct, and a chain is not shortened. The row has
  a danger ring, warning 12 in the missing server's flag place, the name in danger, and under the row the reason
  in body-s danger: «Server not found, traffic blocked», «Chain server not found, traffic blocked» (drafts). It is
  counted in Errors. The session's engine cannot build the target (Xray-Core chains only vless, vmess, ss,
  trojan) — the same. The reason, the row at 0.4, names the chain and the engine under it: «Chain not supported
  by Xray-Core» (a draft). With AmneziaWG pinned, rules do not apply: the row at 0.4 and «Not supported by
  AmneziaWG».
- Route to (DRAFT): a press on the target opens the choice — the content of the F12 drawer on the desktop and of
  the F6 sheet on the phone, with ← (a step deeper, and there is no second container). At the top, K14 segments
  «Server | Chain» at the full width. Server is the choice from Home (K10) without Auto across providers: a
  provider leads to its servers (K11, ← and the provider's name, with no subscription summary), and its Auto is a
  group. Choosing a row returns to the rule at once.
- Chain: the servers in order, 8 apart — a muted code-s number in a column of 12, the server as a Home button
  select-server-btn on a surface2 plate (Change on the desktop, › on the phone; chosen as on Home, servers only,
  and one already taken is 0.4), × a ghost icon-btn, unavailable while there are two servers. Empty — the same
  plate with «Choose a server». Under them, while there are fewer than three servers, an F1 link «Add server»
  (add), and a line of body-s muted «Traffic goes through each server in order and exits at the last». The footer
  is an F1 secondary «Done» at the full width, inactive until two servers are chosen. The lines are drafts.
- Proposal #1292 (NM98, NP62, TV211). Only Done puts the chain in the rule. If stepping back to the rule
  would lose a changed chain, Back and the arrow open F13 over the editor. Cancel, Back or Esc keeps every
  hop. Discard returns to the unchanged rule. Closing the entire panel asks nothing. A single server is
  already chosen on press. Keeping an unfinished chain after Discard would contradict the form.
  TV211 shows the remote interaction if the editor is present. K35 offers only Standard routing.
- Text does not show rules with a server, and Save does not touch them. Under the editor, a line of body-s muted
  «3 rules that route to a server are in Table» (a draft).
