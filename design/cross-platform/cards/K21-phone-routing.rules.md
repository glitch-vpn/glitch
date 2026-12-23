# K21 · The Routing screen on the phone — rules under the card

Status: approved 2026-12-23 #963

## Screens

- Routing shares the settings home’s F19 group with Interface, Notifications and Connection (K13).
  Each row has an icon of 16, its label and › 12 muted-fg at the right inset, hover surface2. Each opens its own screen. There is no DNS screen: DNS is part of Routing (in Standard, the DNS SERVER section; in Advanced, a
  group's DNS section, K19).
- The screen: the iOS status bar, a header of 56 surface — an F1 icon-btn arrow_back_ios and the title in the title
  role. The body scrolls with insets of 16. The bottom navigation stays, and settings is the active one.
- In Standard, the link for more rules returns to the list and brings Advanced settings into view and keyboard focus.
- Advanced settings in General sets the screen's depth. Standard — the same sections as on the desktop (K16, DNS SERVER from
  K19 last). Advanced — below.

## Advanced

- The desktop's columns, one under the other. Settings outside the groups — an F19 block: Catch All 48, Enable
  FakeIp 56. Every group in order (a handle, a number, where it applies, a toggle; a long press drags). Under them
  an F1 secondary «New group» at full width (an F6 sheet), the line «The first group that applies wins», and 24
  below a dashed action «See what applies to a server» (an F6 sheet of the preview, K16). Every line is a draft.
- The selected group's section. The header is the name in the title role and ⋮ (F18: one's own group — Rename,
  Export, Delete; the default and a provider's — Export). Under a provider group's header, a line of body-s muted
  «Changes are reset when the subscription updates», and 8 below the profile's state (K16: «Routing profile not
  applied» and Apply, «3 entries left out»). One's own group whose set has emptied shows «Applies to no servers» in
  body-s warning-fg. Then one F19 block: Applies to (vpn_lock), Split tunneling ›, Geo files › and DNS › — each
  opens an F6 sheet (K17, K19). Then a RULES section with «Table | Text» on the overline's row.
- Applies to (K16, B-0398). A provider's group: a row of 48 with a locked field of 32 on the right («Example VPN
  servers» and lock 12). One's own group: a row of 56 — the label, the marked server groups on a second line («All
  servers», comma-separated, or «No servers») and ›. A press raises an F6 sheet «Applies to» with no ×: K16 choice
  rows of 48, 8 apart — «All servers», «Selected servers», and under the selected «Selected servers» label the
  server groups as rows with an F3 checkbox — My own servers, then each provider. The lines are drafts.
- Table: under the overline, an F1 secondary «Add rule» at full width, then 12 below the filter chips (All, Errors,
  Unsupported, with counts). Rows 8 apart. There is no input row. A long press on any rule turns selection on: that
  rule is marked, every row has a checkbox, and in place of Add rule and the filters — «2 selected» and an F1
  secondary compact «Cancel» on one line, and under it Direct, Proxy, Block, Delete, wrapping at the column's edge.
  Cancel, or clearing the last mark, leaves the selection, and the checkboxes hide. Text is the same editor as on
  the desktop.
- Adding and editing are an F6 sheet with no ×. «Add rule» opens an empty «Add rule». A press on a rule opens
  «Edit rule» with its values. The form, 24 apart: Type — F1 secondary buttons of 40 with one choice, wrapping,
  gaps of 8. The chosen type is the green of a chosen control, as a chosen filter chip (PICKED: an accent-bg-green
  fill, a ring of 1px and the label accent-green; the ring is inset — the sheet's edge cuts nothing). The rest are
  F1 secondary as they are (domain, full, keyword, regexp, geosite, geoip, ip/cidr, app; process is not offered on
  Android). Value — an F2 field in code with its message line (a parse error in danger). Action — an outbound of 32
  (reject, direct, proxy, server; app has direct and proxy, process has no server). With server, 8 under the
  outbound, a target of 40 at the full column — a select box with the flag and the server's name, a group's
  «Example VPN Auto», or the chain's servers, and ›. A press replaces the sheet's content with the Route to choice
  and a ← (K16). Add and Save stay inactive until there is a target. The footer: Add — an F1 secondary at full
  width, inactive with no value. In Edit rule — Delete (F1 danger) and Save side by side. Delete removes with an
  Undo toast, and no dialog. The lines are DRAFTS.
- Groups stay their own rows. Split tunneling, Geo files and DNS are F19 block rows with ›, and they open sheets.
  Rules in RULES are an editor with its own selection and errors, like the desktop table, not a settings group.
  Delete is an F13 dialog. New group is an F6 sheet with no × (K16).
- Geo files opens an F6 sheet with no ×: two K17 geodat, 24 apart, with no cards of their own. No cards inside
  cards.

## A rule

- A rule's row: from 40, padding 4 12, radius 12, surface2, gap 8 — the type's tag in a column of 72, the value in
  code-s (an app rule carries the app's icon of 16 on the value's first line, 8 before it), the outcome in code-s
  in its own accent at the end. There is no ⋮ — a press opens Edit rule. There are no checkboxes at rest. In a
  selection every row has an F3 checkbox on the left. Marked rows take a surface3 fill, one step above surface2,
  with no ring.
- The value is not cut (F2, «Width and wrapping»): it wraps at a token boundary, and the row grows by lines of 16.
  The tag and the outcome stay on the first line.
- An outcome with a server (K16, B-0182) at the end of the row, no wider than 128, the target's name in fg with its
  mark: the flag and the name in code-s, an ellipsis by F7. A group — vpn_lock 12 and «Example VPN Auto». A chain —
  the servers one per line of 16 with a muted number, and the row grows. No target — a danger ring, warning 12 and
  the name in danger, and under the row the reason in body-s danger from the value's column.
- An error — a danger ring, the reason under the row in body-s danger from the value's column. The budget is that
  column's width, and the error is not cut.
- A rule whose geo file is coming, or did not come (#1001) — «Downloading…» in muted, or the reason in danger-fg, in the
  same place under the row, the row at full strength (K16; NM73, NM74).
- A rule that does not reach the connection (Unsupported) — the row's content at 0.4, and under the row, from the
  value's column, the reason in body-s muted: «Not supported on Android» for a provider's process rule, «Geo file
  missing» for a geo rule with no file (drafts).
