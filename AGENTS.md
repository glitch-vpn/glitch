# AGENTS.md

This file guides every coding agent that works in this repository. Claude Code reads it through
`CLAUDE.md`; Codex and Antigravity read it as it stands.

Glitch is an open-source, local-first VPN client in the style of Happ, v2rayNG and Hiddify. There
is no backend, no account, no payments and no device registry: every server the app knows came from a
subscription link or a config the user pasted. It runs on Android and Windows; Linux and macOS join
after v1 (B-0190, B-0189) and iOS is a plausible later target, so no shared layer assumes any one
platform. Flutter, package `io.github.glitchvpn.glitch`, Dart `^3.7.2`.

| Topic | Decision |
|---|---|
| Backend | None: no auth, no JWT, no DoH host resolution, no payments, no devices, no obfuscated secrets |
| State and DI | Riverpod, providers generated |
| Persistence | Drift on SQLite3MultipleCiphers, its key sealed by the Android Keystore or DPAPI |
| Strings | slang, in six locales |

The VPN itself is a pinned plugin, `glitch_vpn_core`, over the `libglitchcore` engines (xray, and
mihomo, which also carries AmneziaWG). [docs/map/README.md](docs/map/README.md) names the domains and what crosses between them.
After a context compaction, re-read this paragraph and that file before writing anything premised on
what the project *is*.

## Where the rules live

A rule every session needs is here. A rule of one domain is in `docs/map/<domain>.md`, under
`## Rules and traps`. How code is written once it is allowed — the interactive-state ladder, design
numbers, `Result`, tests, comments — is `docs/code-style.md`, which the `style-reviewer` agent holds a
diff to. A how-to for a situation — a kind of machine, a phone, a merge, the goldens, a release — is a
skill in `.claude/skills/`, loaded when the situation comes up. Facts of this one machine and the person
working on it — its paths, its SDKs, the phone on it, the agent tools and models they have and how they want
them used — are in `AGENTS.local.md`, which is not committed: read it first where it exists. The `setup` skill
asks for them and writes it. A defect not fixed now is an issue of the GitHub project «Backlog», filed
through the `backlog` skill.

Skills and agent roles live where Claude Code finds them: a skill is `.claude/skills/<name>/SKILL.md`,
a role is `.claude/agents/<role>.md`. An agent of another tool reads that file itself wherever this text
says to load a skill or names a role.

A rule learned while working — something the person said, a trap found the hard way — goes into
exactly one of these, in the same commit as the work that taught it; where another place needs it,
that place points to it. Not into a private memory: what is not written down does not exist for the
next session or for anybody else. A rule specifies the code as it is meant to be built; the code it
replaces gets a sentence at most.

## Weigh what the person decides

The person builds this alone, so a session is the only check on their decisions. Whenever they decide, propose,
correct or answer a question — in the chat or on a questions page — the reply weighs it before anything is recorded or
launched: «you are right, because…» or «you are not right, because…», against what clients of this kind usually do,
with the better way where there is one, and what the decision changes in what gets built (a limit of the platform, a
second path it would open, a promise the interface could not keep). Agreement is worth something only when it is earned
(the person, 2026-12-03; skipped and pointed out, 2026-12-07). The weighing is written down with the decision: a
decision recorded on a card, an issue, carries a `Weighed:` line (the `backlog` skill).

## From the user's side

Every defect, design, brief and finding is told first as what somebody at the screen sees, what they take it for and
what they press next; only then as what the code does. The app does by itself what it can: a refusal, a button or a
wait stays only where the choice is really the user's, and its words name the one step that works from there. A message
without a step, two messages that point at each other, a way out nobody is told of, a button whose purpose has to be
explained: each is a defect that blocks a release, never a «workaround» to report. How rare a state is gets counted in
the people who meet it, new ones who set everything up before the first connect among them, not in providers, settings
or code paths (the person, 2026-12-24, after three such findings in one day were passed on as acceptable).

The goal is a client that works well, and the first release can wait for it (the person, 2026-12-24). Beside the
defects above, what leaves somebody without a working VPN, lets traffic past it, loses what they have or makes the app
say what is not so is mended before the candidate; everything else is Later. There is no bin «after the candidate»,
and a date is never the reason. A candidate is the release: it is put off for a defect with which the release could not
go out, and it holds all that was planned for it, with no second one for the rest. A time named to the person is theirs
to move: say at once what threatens it, and ask (the person, 2026-12-28).

## How work runs

Every task — a feature, a fix, a change — goes through the `task` skill, and its roles are the agent
types in `.claude/agents/`. A defect found along the way is fixed in the task when it is of the same kind
and in the code the task already changes; anything else that does not block the task goes to the backlog
(*Finishing the work*).

An agent's report to the coordinator is at most 15 lines, in the order its agent type gives: the
coordinator reads every line of every report, and its context is what runs out first. Measurements,
per-test results, the images looked at and the options rejected go into `report.md` in the agent's
scratch folder, and the report names that file. Before reporting, an agent stops every background
command it started: one still running delivers the report again when it ends.

Either Claude Code or Codex can coordinate. Each `.claude/agents/<role>.md` defines both CLI defaults
and the shared instructions. The `agent-clis` skill covers launch, overrides, fallbacks and syncing the
Codex files. Read `AGENTS.local.md` for available tools and limits. Keep personal settings local.

**Effort ceiling.** Set model and effort explicitly. The highest automatic effort is `xhigh` for every
coordinator, agent, retry and fallback. Only the person may authorize `max` or `ultra` for a named
task or run at that level. Before proposing it, explain the obstacle, what the extra effort could gain,
the expected cost if known and the cheaper alternatives in plain language. Wait for explicit approval.
Never inherit this exception, delegate the decision or treat a deadline as consent.

The coordinator loads `usage` at task start and records its own work as well as every agent round.
Use `handoff` for checkpoints and recovery. Proactively suggest a fresh session when carrying the context
costs more than it helps. Explain why and wait for the person's choice before switching.

## Environment

Before running anything, load the `setup` skill; on Windows also `windows-host`. Running
the thing and finding out is part of the work, not something to hand back: this kind of machine builds
and runs the Windows app and drives a phone, so do not hedge with "if the toolchain is set up".

## Which language

Answer in the language the person is writing in. Everything that lands in the repository is in English:
code, comments, identifiers, commit messages, docs, issues, briefs for agents, and the source locale of
every string the product shows — a line written in the language of one conversation is a line the next
reader cannot search for.

Anything the person will pass on rather than read — a prompt for the design agent, a message for
someone else, a config to paste — goes in a fenced code block, holding exactly what gets sent, with any
framing outside it. A blockquote carries its `>` into the clipboard.

## How copy reads

Product text reads like a settings interface, not a chat. Use the field's standard terms for buttons,
labels and descriptions. Never restate what the label, the content or the behaviour already shows — in
a hint, a tag, a status line or an extra element. A description is one short line, and only where the
control is not self-explanatory; a warning is a few words. The full rule for interface copy is the
`glitch-design-system` skill's «Review rules», *Copy*; the terms are in `docs/map/copy.md`.

Text a user or a provider reads describes the finished client, in the present tense: no `[planned]`,
no "not yet in a release", no phase or roadmap language. Write from the reader's position, not from the
codebase just read, and ask before inventing a format or a schema for them.

Text that presents the client — a README, a banner, a store listing, a community's description — says what it is in
plain words, a VPN client, and stops. No slogan, no claim that sets it against other clients («no account»,
«local-first», «every screen»: a client has no account, and a reader cannot tell what the others mean), and no list
of platforms, which grow (the person, 2026-12-08). It names what the client does — the protocols it reads, not the
engines that carry them, which are the core's and differ by platform; the engines appear only where a licence
asks (the person, 2026-12-08).
Which features such text names is the person's choice: an inventory of what the code does reads padded, and what
every client of this kind has (QR import, themes, an automatic server) hides the few things a reader looks for.
Phrase what they name as labels and terms the reader knows («Remnawave subscriptions»), not as a run of
same-shaped sentences with explaining tails (the person, 2026-12-08).

What is written to the person, and every brief for an agent, is short and plain too: cut to the
instruction, drop the mechanism unless a reader would do the wrong thing without it.

## Every string is in six locales

A string the product shows is a slang key in each of `lib/i18n/{en,ru,tr,zh,es,de}.i18n.json`, added
to all six in the same change. The `copywriter` agent writes them: the person approves the English and
the Russian, and the other four say the same. The rest is in `docs/map/copy.md`.

## Hard rules

- **No telemetry, analytics, crash reporting or any phone-home** — not behind a flag, not opt-in. A
  dependency that adds one does not go in, and every new dependency's licence is checked first: a
  GPL-incompatible one is refused. The only traffic the app starts on its own: the subscription
  addresses the user gave and, when one fails, the `fallback-url` its own answer named (held to that
  subscription's transport and address rules, asked with the same `x-hwid`),
  and the new address an answer named or a permanent redirect to another host led to
  (`https` only, the same `x-hwid`), at each update until it gives servers or the provider withdraws it,
  name lookups by the system's
  or the session's resolvers, and by 1.1.1.1 (8.8.8.8 too under mihomo on Android and Windows, or under Xray
  when the device's DNS gives no address, and 2606:4700:4700::1111 where the session's WireGuard tunnel carries
  IPv6 only) where a session names none, a request outside the VPN to the DNS server a link names for its
  ECH key, giving the name the key belongs to, the core's probes (liveness, a balancer's health check, ping) to the user's
  ping address, by default Google's generate_204, one empty UDP datagram inside the tunnel to 192.0.2.1:9
  ([2001:db8::1]:9 where the tunnel has no IPv4 address), once for each newly made device of an AmneziaWG 3 server
  with S4 above zero, the routing profile at an address a subscription
  named in its own answer (`autorouting`, held to that subscription's transport), geo databases from
  addresses the user can change, or that an enabled provider's routing profile (held to the same
  origin rules as `autorouting`) or a routing link the user imported named, by default v2fly's latest releases on
  GitHub about once a week (the addresses once a month), or once a day while they do not come, as long as a rule reads them, and, inside the tunnel while connected, the echo naming the exit's
  IPv4, IPv6 and country, asked of Cloudflare's trace by address and of ipify only when the trace does
  not answer: one request per family when the session's exit is chosen, again when the server
  changes or the link comes back, and IPv6 only until its answer is known
  (`docs/map/vpn.md`, *Reattach, and what the core owns*). While the Windows kill switch holds, a download of a
  subscription goes past it, with the lookup of each name it leads to (by the device's DNS, then by the servers the person, the
  provider or an imported profile chose, or by Cloudflare and Google over HTTPS where the DNS setting in use names
  none), only when the person says so in the question their press on Update, Update all or Add brings: one download of the subscription it
  names, or of each of them for Update all, from the address they are shown to wherever the provider leads it over `https`, and over plain `http`
  to a host they were not shown only after another question, or where that of Update all said that not all is encrypted. Where the
  service was not there and nothing was sent, Try again of one subscription goes on with that answer (`docs/map/data.md`, *One download past the Windows kill switch*).
  With «Through a server» chosen, downloads go on while it holds, by the service's connection to the addresses of that
  server, of which an XHTTP or a TUIC one may have two and a WireGuard or AmneziaWG one as many as it has peers, and the lookup of their names by the device's DNS; a choice of several is pinged first, eight at a time and 48 for one download at most. With
  «Directly» a pressed Update tries that subscription's own servers so, eight of them, before the question. A server that would
  show the network whom a download is from, or whose link holds a setting not known to be harmless, such as a DNS server to ask, carries none (`docs/map/data.md`, *Downloads through a server past the Windows kill switch*).
  Glitch can ping a list when you add a subscription or server, an edited server at its new host or port,
  and several servers when choosing one for a download.
  Before connecting to an Auto that leaves servers out, Glitch pings the choice's servers if fewer than
  ten answered in the last six hours (on a shorter list, if any did not answer). After a Disconnect
  with the link down it checks on each such start until a server answers.
  When an Auto session has a network but its link stays down for ten seconds, the app also pings
  servers of that choice outside the session, waiting five minutes between attempts. Both checks
  skip servers that no available engine can use or that a pinned engine cannot use.
  While the Windows kill switch holds, the service pings only servers whose links have only settings
  known to be harmless, looking up their names through the device's DNS.
  On Windows, while the VPN service is not running, a connection attempt to an address that belongs to nobody
  (`192.0.2.1`, `2001:db8::1`), by the app where the Kill switch's filters are installed and by the core's ping, to
  know whether they block. Unless turned off in Settings, the app reads the latest release's
  `release.json` from the public repository's GitHub releases by its download address with no identifier
  at most once a day (B-0149). With «Test versions» on, as it is by default in a pre-release, it reads instead the
  feed of those releases, `releases.atom`, and the `release.json` of the newest published version above the running
  one, trying the next version down while one is still a draft. On Windows, if that check failed outside the
  tunnel, the app tries once
  more when the tunnel connects. A diagnostics run the user starts reaches up to 50 servers from one
  list they choose and, through them only, check addresses they can see and change. The report stays
  on the device until the user saves, shares or sends it (`docs/map/vpn.md`, *Diagnostics for a provider's support*).
  When checking a VPN server's certificate on a ping or connection, Windows itself may fetch a missing
  issuer certificate from the address in the server's certificate, a root certificate such as Google's,
  or Microsoft's list of trusted roots. The recipient sees the source IP address, and over plain HTTP
  anyone on the network path can read the request.
- **No first-party endpoints in code**: no `glitch.zone` API host, no DNS-TXT host resolution, no
  bundled account service. A Glitch subscription is just another URL the user pastes. A documentation
  address handed to the browser on an explicit tap is not an endpoint, since the app never opens a
  connection to it. Three qualify: `glitch-vpn.github.io/docs` in the add-config flow, the source
  repository `github.com/glitch-vpn/glitch` at the running version's tag in About › Open-source
  licences, which GPL-3.0 asks for (the person, 2026-11-16), and the community group
  `t.me/glitch_vpn_client` in About (the person, 2026-12-08 q141 and 2026-12-09).
- **The core is a pinned dependency.** `glitch_vpn_core` is a git dependency pinned by ref, not a
  submodule and not editable from here; a change it needs lands in `glitch-vpn/libglitchcore`,
  `glitch-vpn/glitch_vpn_core_plugin` or the `glitch-vpn/tun2socks` fork and comes back as a new ref. The
  coordinating session has that chain run without asking: a separate reviewer reads the change, since these
  repositories are public, and a builder lands it, in the core and the plugin through a pull request and
  their merge queue, in a fork by pushing its branch and waiting for green CI. Green CI of a core or plugin
  commit means the queue's run for that very commit. A release is tagged, and the pin bumped in the next
  repository down, only once the change has passed the checks of a real
  system (the `task` skill, section 9) on a local build of the app (`LIBGLITCHCORE_LOCAL`, a
  `pubspec_overrides.yaml`; §8a there); changes that wait for them gather on `main` and leave in one
  release, never a tag per change (the person, 2026-12-09). Its
  `lib/src/bindings_generated.dart` is ffigen output and is never edited.
- **Delete rather than deprecate.** No compatibility shims, no parallel old and new paths, no dead code
  kept "until later": what is superseded goes in the same change.
- **Fixtures are made up, or redacted.** No live credential belongs in a file under this repository, a
  throwaway test included. Signing keys, store credentials and tokens live in GitHub Secrets. A config,
  key or subscription address handed over for debugging goes in the scratchpad or an environment
  variable for one command. A test fixture is a real payload with its keys replaced. A hook
  (`.claude/hooks/block_secrets.sh`) refuses edits to `.env*`, `local.properties` and
  `obfuscated_secrets.dart`. Claude Code's hooks run in Claude Code only: an agent of another tool
  keeps their rules itself, and never edits those files.
- **No machine-specific paths.** An absolute path naming somebody's home directory is not a secret, but
  it is permanent once committed and this repository is public. Take a path from the environment or
  pass it in; this machine's paths are in `AGENTS.local.md`.
- **No scratch files under `lib/` or `test/`.** A probe, a preview renderer, a one-off script lives in
  the scratchpad: those two are tracked, and `git add -A` sweeps them in. Render, look, delete in the
  same step, and list any file you made that is not part of the deliverable.
- **Report honestly.** A failing test is reported with its output, skipped scope is named with its
  reason, and no build is claimed that was not run. Say what was verified and what was inferred.

## A build does not run what it did not generate

`flutter build` and `flutter test` compile the Dart as it stands. They do not regenerate anything, so a
change to a source a generator reads, left ungenerated, tests yesterday's code — and a partial
regeneration leaves `flutter analyze` misleading. The `codegen` skill runs them together.

| Changed | Run first |
|---|---|
| a Drift table or DAO, or any line of an `@riverpod` provider's class or function — a private method or its doc comment too, since the generator hashes the source | `dart run build_runner build --delete-conflicting-outputs` |
| `lib/i18n/*.i18n.json` | `dart run slang` |
| the schema (with `schemaVersion` bumped) | `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/`, then `schema generate drift_schemas/ test/data/db/schema/`, then `schema steps drift_schemas/ lib/data/db/schema_versions.dart` — in that order; `make-migrations` wants a `build.yaml` this repository does not have |
| `assets/icons_src/*.svg` | the icon font command (the `icons-sync` skill) |
| unreleased core work | `LIBGLITCHCORE_LOCAL=<core checkout>/build_output/ffi flutter build …` |

The native libraries are not generated here; how the platform builds fetch and pin them:
`docs/map/vpn.md`, *The plugin is the only way in*.

## One number lives in one place

The design's pages in `design/` are the source of the tokens: their token block is what
`lib/core/theme/` holds, read as `context.tokens.*`, and the `tokens-sync` skill carries a change from
the pages into Dart — never the other way, and never by hand-copying a value into a widget. A token
the design has and the code lacks goes into `lib/core/theme/` before a widget uses it. The icon font is
built from the vectors in `assets/icons_src/` (`icons-sync`). Where a second copy of a number is
unavoidable, say so in a comment at every copy, naming the others.

Nothing generated is edited by hand: every `*.g.dart` (Riverpod, Drift), `lib/i18n/translations*.g.dart`
(slang), `lib/core/theme/glitch_icons.g.dart` (the icon font, also excluded from analysis),
`lib/data/db/schema_versions.dart`, `test/data/db/schema/*.dart` and `drift_schemas/*.json` (drift_dev).
They are committed, and an edit to one is lost the next time its command runs.

## The design is upstream of the screens

The design pages in `design/` are the drawing the code is held against, frame by frame: a screen, a card or a
state is named by its id on the pages (`K10`, `SM1`, `F12`) in comments, in code and in conversation. A
frame named anywhere has to exist on the pages; check the id before writing it. Load the
`glitch-design-system` skill before designing, building or reviewing any screen — it is the digest of
the pages, and the pages win where they disagree. A change that moves the interface goes back to the
design through the coordinator, as `docs/map/design.md` says.

## Finishing the work

What the task's card asks is finished in full, the last ten percent too: goldens that moved, a test that
encoded the old contract, a stale comment, a domain file the change made untrue. Findings a review made
on the task's own diff are fixed, then reported — not handed back as a menu; ask only where a fix needs
a product decision the code cannot settle. A defect of the same kind in the code the card already changes —
the same widget or function, or a sibling the same fix covers — is fixed in the card: a card of its own would
cost a second review and merge for the same lines, and the reviewer is already reading that code; the builder
names it in its report (the person, 2026-12-07). A defect elsewhere or of another kind that does not block the
card — yours, an agent's, or one that was already there — goes to the backlog through the coordinator, so a
card's diff stays the change it describes. Where something
waits on a decision only the person can make, it ends the run in the list the `task` skill's *Close*
describes: context, proposal, use case and the frames, every open question again before stopping.

Check every claim at its source before acting on it: an agent's finding, a reviewer's, the person's
own. Two reviewers agreeing is not evidence; they may have read the same code the same wrong way. A
change to connection behaviour, permissions, the tray or elevation is held by a check that runs on a real system,
since goldens cannot see it; nobody walks it by hand (the `task` skill, section 9).

When the work is finished and green, commit it — split into commits that each say one thing — without
stopping to ask. Leaving it uncommitted is work left undone and a tree at risk. A commit covers this
repository and this task's paths: never a sibling repository, never a file someone left untracked on
purpose. A task's branch is pushed to open or update its pull request; `main` moves only when a pull request
merges, and nothing else is pushed unless the person asks.

## Before every commit

Run `/writing-evergreen-comments`, `/naming-by-domain` and `/naming-variables` against the staged diff,
and the `style-reviewer` agent over it — each commit, not once a session. An agent of another tool
reads those three skills and that role from their files and applies them itself. They catch what the analyzer
and the tests let through: a comment that defines code by what it used to do, a name left behind when
what it named changed, a second way of doing what the tree does one way. Comments: prefer silence
(`docs/code-style.md` §6). Spell names out: the only abbreviations are the core's own domain terms
`dns`, `tun`, `vpn`, `awg`, `mtu`, `udp`. Every new Dart source opens with the MPL-2.0 header, and that
header is the file's whole header — the `ABOUTME:` lines the comment skill asks for are not used here.

Then the format, the analyzer, and the tests of the areas the commit touches. A hook
(`.claude/hooks/format_dart.sh`) formats every Dart file a Claude Code agent writes, an agent of another
tool runs `dart format` on the files it wrote, and `dart format lib test tool` covers the rest. `flutter analyze` is clean. `dart run tool/areas.dart --files <changed files>` lists
the tests to run (`docs/map/areas/README.md`), and `dart run tool/areas.dart --check` passes, run after
`git add` since it reads tracked files only: a file the commit adds sits in an area. The whole suite and the goldens
run in CI, on the pull request's head (the `task` skill). Never bypass a hook or signing.

## What a commit message says

The subject is what the change does, in the imperative, in the product's own words rather than the
code's — `Keep a user's block rule when a provider's group arrives`, not `fix(routing): rule bug`. The
body is prose: what was wrong, what is true now, and why it is worth the cost. No bullet lists, no
ticket numbers, no summary of the diff — the diff is in the commit. End with the model's `Co-Authored-By` line, and
never a `Claude-Session` link: it names a private session to readers who cannot open it (the person, 2026-12-09;
`.claude/settings.json` turns it off for Claude Code).

Split by what changed, not by what file it was in: a defect and the clean-up it turned up are two
commits. A task's branch comes off `main`, is named after its issue — `142-portable-zip` — and reaches it through a
pull request. The pull request's title is the change in the product's words, and its description follows
`.github/pull_request_template.md`: `Closes #142`, what changes, how it was checked, what was not. The merge closes
the issue and the project moves it to Done, so `main` never holds merged work under an open card; the commits carry
no id and none touches the board (`backlog` skill, *Closing*). One pull request is one task, or several whose
branches hold each other's commits (the `task` skill, *One piece in one hand*). It merges once CI is green
(`docs/map/release.md`).

## Commands

Every domain's own commands are in its file under `docs/map/`.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift and Riverpod
dart run slang                                             # after a lib/i18n change
dart format lib test tool
flutter analyze
dart run tool/areas.dart --files <paths>                   # the tests and flows a change touches
dart run tool/areas.dart --check                           # every tracked file in an area
flutter test                                               # every suite, goldens included
flutter test --update-goldens <files>                      # only when the design moved them: the goldens skill
flutter run -d windows                                     # the desktop app, in debug
```
