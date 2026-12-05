---
name: task
description: How the coordinating session runs any piece of work on Glitch VPN — a feature, a fix, a change asked for by the person or taken from the backlog. Load it before planning or launching agents for a task, and whenever unsure what the next step of a task is.
---

# Running a task

The main session coordinates; agents build. The coordinator measures, decides, writes the card and
the briefs, launches the agent types in `.claude/agents/`, reads their reports, merges, runs the whole
suite and the one golden pass, hands the person their checklists, sends the design its prompt and
keeps the backlog. It reads maps and reports, not whole domains: its context carries the decisions,
and spending it on edits and test loops is what forces a compaction. A one-line fix it makes itself
only where launching an agent would cost more.

## 1. The card

Every task has a file in `backlog/` (the `backlog` skill says how one is made). A task the person asks
for gets one too, straight into In progress. Its `## Card` section is what every agent of the task
reads instead of a long brief:

```
## Card
Goal: <one or two sentences, in the product's words>
Out of scope: <what this task does not do; what goes to the backlog instead>
Domains: <each domain touched, with what changes in it>
Contract: <the type, provider, method or format the domains share — or "none">
Design: <for UI: the frames by id, the container each lives in, the measurements already taken — or "none">
Copy: <new or changed strings: screen, intent — or "none">
Flows: <the flow sections (AF-NN/<section>) and user checklists (UC-NN) that show this change, from the areas it touches>
Done when: <commands to run and what each must show>
Base: oss at <sha>
```

Read `docs/map/README.md` to name the domains and the contracts; open a domain's own file only where
the card needs a fact from it. `docs/map/areas/<domain>.yaml` gives the areas, their tests, their flow
sections and which are high-risk (`dart run tool/areas.dart --files <paths>`).

**One mechanism.** Before a card asks for new code, its `Contract:` line names the existing mechanism the
feature is an instance of, and the parameters by which it differs: Favourites is a group of servers, as
a provider's is, that has no subscription and shows each row's provider. How the pages draw or word a
thing ("not a pool") does not make it a kind of its own in code. A second path for what the tree already
does is a blocking review finding. The person, 2026-11-17: the work has to stay coherent, or the code
grows expensive to write even with agents.

## 2. Size: one agent or several

- **fullstack** — one or two domains, no contract other code depends on, a diff of about 300 lines or
  less. One agent, one worktree, done.
- **domains** — anything larger. Contract first, then a `domain-dev` per domain in parallel.

When unsure, split: a fullstack agent that grows carries every domain's context on every call.

A UI card splits by screen as well as by domain. Every turn re-reads the whole context, so a run's cost
grows with the square of its length. One `domain-dev` given the TV shell, Home and the server choice
ran 309 turns to a context of 660k (2026-11-16). Each screen or shell piece is a run of its own, on the
last one's merged commit. A builder writes its goldens and looks only at the ones it is fixing; the
reader of §2a reads them all once. The walk on a device is `qa`'s, never part of a builder's run.
A screen of many frames splits further, by its sections: Settings on the TV, eight frames in one run,
took 609k. A fix found while a builder runs goes to a run of its own, not into the running one's brief.

## 2a. Which model, and how hard it thinks

Each agent type names its model and its usual effort in its frontmatter: the builders (`domain-dev`,
`fullstack`), `copywriter` and `design-system-sync` run on Sonnet, the reviewers, `qa` and `designer`
on Opus. Drawing on the design pages is the `designer`'s, never a builder's: a builder's drawing came
back usable and ugly (the person, 2026-11-16). A design round holds one or two points of a review and goes to a
fresh designer: points added to a running designer kept it working for an hour on a context of half
a million tokens.
Pass `effort` on a launch where this table differs from the type's own:

| Role | Ordinary areas | A high-risk area touched |
|---|---|---|
| `domain-dev` | the type's own | the type's own |
| `fullstack` | the type's own | the type's own |
| `domain-reviewer` | `effort: "high"` | `effort: "xhigh"` |
| `security-reviewer` | — | the type's own |
| `copywriter` | `effort: "medium"` | — |
| `qa` | `effort: "medium"` | `effort: "medium"` |
| reading and rewriting: a map, an area file, moving text | `effort: "low"` | the same |
| continuing a branch after a second blocking review | — | `effort: "high"` |

**Spend.** At most three agents run at once. A separate reviewer goes to a branch that touches a
high-risk area, the core or the plugin (both public), or what leaves outside the tunnel; any other
branch the coordinator reads whole against its card and runs its tests. The goldens of a milestone
are read once, by one reader, after its last component or screen merges.

Effort buys reasoning at each step; what an agent reads costs the same whatever it is. So it goes
where something must be thought through — a review, a change where a mistake is quiet — and not where
something must be carried over carefully. `max` is for the person to ask for.

**Which tool.** Builders run by default in another tool — Codex, Antigravity or Cursor, on the role's
`codex-model`, `agy-model` or `cursor-model` (AGENTS.md, *How work runs*) — so Claude's limits go to coordinating,
the designer, the copywriter and QA that needs Marionette's MCP (the person, 2026-12-04). A reviewer is a model
other than the builder's; a branch in the core, the plugin or what crosses a trust boundary gets two reviewers of
two other models. On 4–5 Dec 2026 each model caught bugs the builder and a same-model reviewer had passed (a muted
shade, a tray close that never closed, a lookalike route left open). A tool's limit runs out mid-task; another
tool finishes the work from the same brief. Work never waits for a limit to reset while another tool or model
can do it: a limit message names one pool, so try the other models with a one-line prompt before deferring, and a
review with no other model left runs in Claude Code with a fresh context (the person, 2026-12-05). Machine facts about each tool — paths, permissions, quotas — are in
`CLAUDE.local.md`.

**One heavy job at a time.** A merge's whole suite, `flutter build windows` with a running app, and a Go build of
the core each take several gigabytes; two of them beside each other and the session's harness stops background
jobs for low memory (it stopped three on 5 Dec 2026). Reviews, analyses and design run beside one heavy job.
Stop the Gradle daemons after an APK build (`android/gradlew --stop`): idle, they hold about 2.5 GB.
A builder in another tool that runs the core's gate is a heavy job too, for as long as it runs. A job the harness
stopped for low memory is started again without asking once what crowded it has ended (the person, 2026-12-05);
look first for what survived, since the harness ends the shell and a merge's own process may run on, and start a
builder again in its worktree, its brief told to continue from the work there.

Blocking review findings go back to the agent that wrote the change, once. If its next round still has
one, or it reports it is stuck, a new agent continues on the same branch, given the card, the branch
and the findings. A builder whose context has passed about 300k tokens hands its review round to a new agent
at once: every turn re-reads the whole context, and a fresh agent given the findings costs less
(2026-11-19, a 480k overlay builder).

## 3. Copy before UI

If the card has copy, launch `copywriter` with the card. It returns a table (key, screen, EN, RU,
budget). Show it to the person for the approval AGENTS.md, *Every string is in six locales*, names;
the copywriter then writes all six locales and commits. Merge that before any UI is drawn, so goldens
are drawn once.

The person reviews copy as a list, one line per string: screen → section → element → where it is on
the pages (frame id), then the English and the Russian. While they have handed a run of milestones
over, the copywriter's draft goes in as it is and the list waits for the next time they are called;
a change they make then moves strings, not structure.

## 4. Design before UI

A UI card is written against the pages, not from memory:

- Check each frame the card names exists, and read its container and its children off the assembled
  frame (`docs/map/design.md`, *Reading the pages*). The card states the container.
- Put the measurements already taken on the card's `Design:` line, and say the pages win where they
  disagree.
- If the design added tokens or glyphs since the last sync, run `tokens-sync` or `icons-sync` first, or
  the UI is off-design by construction. A builder that meets a token or glyph the code lacks stops.
- Every UI brief carries the layout rules of the `glitch-design-system` skill's «Review rules»,
  *Layout*, and the states the screen must draw (`docs/map/app-ui.md`, *Widgets*).

## 5. Contract

If the card names one, a `domain-dev` for the domain that owns it builds it with its tests. Merge it
before the other domains start; they build against the merged contract, not a description of it.

## 6. Domains

Launch one `domain-dev` per remaining domain, together, each with `isolation: "worktree"`. A worktree
branches from a commit, so the work it builds on is committed first: an uncommitted tree hands the
agent a checkout without it. The prompt is short, because the agent type already says what to read
and how to report:

```
Card: backlog/B-xxxx-<slug>.md
Domain: <domain>
Base: oss at <sha> (reset to it if your worktree started elsewhere and has no commits)
Your part: <the domain's line from the card, sharpened>
Contract: <where it is merged: commit and files>
```

What a brief adds, when it adds anything:

- **Pin every fact the agent would look up** — a stored value's mapping, a setter's name, a file's
  place — and cap its reads. An agent that spends ten quiet minutes reading before its first write
  trips the stream watchdog and stalls with nothing written. Ask for incremental writes. If a previous
  attempt stalled, say so; resume one with partial work on disk (`SendMessage`), and re-dispatch one
  that stalled at nothing with a brief pinned harder.
- **Name the trap** the agent will otherwise fall into (`docs/map/<domain>.md`, *Rules and traps*).
- **Ask for the cause, not the symptom**, and for the failing case reproduced before the fix.
- **Done when as commands**, and a report of deviations rather than a claim of success, with the files
  it made that are not part of the deliverable.
- **Its own scratch folder.** Every agent of a session shares one scratchpad, so an agent keeps its files
  in `<scratchpad>/<card>-<role>/` and runs only scripts it wrote there: a script lying elsewhere in the
  scratchpad is another agent's, aimed at another tree.

Where two agents must share one tree rather than worktrees, the `merge-parallel-work` skill, *One tree,
several agents*.

## 7. Review

For each domain's branch, a `domain-reviewer` with the card, the domain and the commit range; where
the branch touches a high-risk area that crosses a trust boundary — keys, subscription or deep-link
input, what leaves outside the tunnel — a `security-reviewer` beside it. Ask a reviewer to measure,
not to reason. Check a finding as AGENTS.md, *Finishing the work*, says, and say so when a reviewer
turns out to be wrong. Blocking findings go back to that domain's agent
(`SendMessage`), not to a new one — once; then as step 2a says. A branch whose code diff is about 100
lines or fewer, and touches no high-risk area, the coordinator reads whole itself instead.

## 8. Merge and the whole suite

Load `merge-parallel-work`. Rebase each branch onto `oss` and fast-forward. Run the generators the
merge needs (AGENTS.md, *A build does not run what it did not generate*). Then the whole suite but the
goldens, once per merge: `flutter analyze`, every test outside `test/golden`, `dart run slang` and the
design index with the tree left unchanged. The goldens are checked once per batch of merged UI work —
the cards of one feature, or what merged since the last pass — by one agent: it runs `test/golden`,
redraws what the merged changes moved and looks at every image (the `goldens` skill, *Redrawing*). A
builder draws the goldens of its own frames only; an image its change moved elsewhere is the batch's.
Until the pass, a golden failure on `oss` outside a builder's frames is not that builder's, and its brief
says so (the person, 2026-12-02: waiting for every image on every small merge cost more than it caught).
A builder checks its branch with the tests `dart run tool/areas.dart --files <changed files>` names, then
`dart run tool/merge_task.dart <branch> --dry-run --no-tests`: per-commit analyze and areas check, and the
generators' no-diff check. Never the whole suite or the goldens of others: builders running them beside
the coordinator's merge ran out the machine's memory (2026-12-04). The merge runs the whole suite.
Remove the worktrees and branches.

Nothing is committed to `oss` while a merge runs: the merge fast-forwards `oss` at its end and fails if `oss`
moved. A branch and its worktree are removed only after the merge printed `merged:`; a merge that failed leaves the
branch as the only copy of its commits (both broken on 5 Dec 2026, recovered from the commit's SHA). `--card` moves
the card to Done on the board: pass it only when the merge finishes the card.

## 8a. Core and plugin changes: walk on a local link, release once

A change in the core, the sing-tun fork or the plugin is walked on a local link, not on a release:
the fork through a `replace` to its worktree in the core's `go.mod` (or a scratch `-modfile`), the core
built on this machine with mingw into `<core worktree>/build_output/ffi/windows` — `libglitchcore.dll`,
`glitch_vpn_core_service.exe` (`-tags service`) and Wintun's `wintun.dll`, with the Makefile's tags and
ldflags — and the app built with `LIBGLITCHCORE_LOCAL=<core worktree>/build_output/ffi`; a plugin change
through a `pubspec_overrides.yaml` naming its worktree, never committed. Tags, CI and the pin bump come
once the feature has passed the walk (a tag of the core, the plugin or the fork is cut only on a commit
whose CI is green). A release of the sing-tun fork starts by merging upstream's newest release into `glitch`;
a fork patch that upstream now carries is dropped, not kept beside it (the person, 2026-11-23), in one release for everything it needed; a fix the walk turns up
goes into the same local build, not a release of its own (the person, 2026-11-18).

## 9. QA and the person's checklists

Launch `qa` with the card and the merged commit. It runs the agent flows the card's `Flows:` line
names, and only those. Skip `qa` when the agent that built the change walked those flows on the commit
the merge fast-forwards to, from a build that held it; say so in the close. Give the person the user
checklists the card names, as a short list to tick, in their language.

A card whose screens no flow section covers is walked all the same: the brief names its screens and
their main actions, on the phone and on Windows. Walks are not saved up for a milestone's end: what
merged since the last walk is walked before the next card is taken, so a defect a merge brought in is
found while it is still that merge's (the person, 2026-11-14).

## 10. Design

If the interface moved, it goes back to the design (`docs/map/design.md`). The coordinator does it.

## 11. Close

- Every defect an agent reported and did not fix: the `backlog` skill — a security defect as a private
  card.
- The card's item to Done on the board, with its commits.
- The item's `## Cost`: for each agent its role, model and effort, its tokens, tool calls and minutes
  from its notification, and how many blocking findings its review had. It is what step 2's size
  threshold and step 2a's table are tuned by.
- Tell the person: what changed, what is verified and how, what is not, their checklists, decisions
  waiting on them. Short. A user checklist goes to them only for a change they can see on a screen;
  a theme, data or engine change is walked by the coordinator itself, on the phone over adb and on
  Windows. Questions for them are collected and asked together, not one at a time and not scattered
  through progress messages: each with what it is about, the options, a recommendation, and the link to
  the frame on the comparison page where it can be seen. They can go on one private page (an Artifact)
  with a place to answer each, the design's renders or the app's screenshots beside every UI question;
  once an answer is recorded on its card, the question leaves the page (the person, 2026-11-24).
- At the end of a long run, before stopping, every question that came up during it and is still open
  is written out again in one list — the ones already asked mid-run too, since a question in a
  progress message is a question lost. Each says: the context (what the code or the product does today,
  and where), what is proposed and the alternatives, the use case it serves (who meets it, doing what),
  the recommendation, and the design frames it touches by id (`K20`, `DS1`), or that none exists yet
  (the person, 2026-11-14, after asking more than once). A message never points at a question instead
  of holding it — no "the questions in my last message": each is written out whole wherever it is
  mentioned (the person, 2026-11-16).

## 12. Streams: more than one coordinating session

One coordinating session holds every decision of its work in one context, and that context is what
runs out first. Work that does not share screens, goldens or a device is split into streams, each run
by a coordinating session of its own (the person, 2026-12-02). The board's *Streams* line names each
stream, its cards and its device. A stream starts from that line and its cards: nothing a stream needs
lives only in a session.

- **A session works its own stream.** It launches agents for its cards, edits their files and their
  lines on the board, and files what it finds for another stream's code in Later, for that stream to take.
- **One checkout, so no edit is left lying.** Sessions share the working tree: the board or a card is
  edited and committed in one step (`git commit -- <paths>`), after `git status --short` shows no
  uncommitted change of another session's in those paths. A new card takes its number from `ls backlog
  backlog/private` at that moment and is committed at once.
- **One merge at a time.** A branch reaches `oss` through `dart run tool/merge_task.dart`, which holds a
  lock; a session that finds it held waits. A stream rebases onto what the others merged.
- **One stream per device.** The phone, the stick and an emulator each belong to the stream the board
  names, and no other stream's agent touches them.
- **One golden pass at a time.** The session that starts it adds a line for it under In progress, and
  the others merge no UI work until it lands.
- **The person's questions** are asked by the session whose stream they belong to, on a page of its
  own or in its own chat; a session never answers for another stream.
