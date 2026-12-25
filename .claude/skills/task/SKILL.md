---
name: task
description: How the coordinating session runs any piece of work on Glitch — a feature, a fix, a change asked for by the person or taken from the backlog. Load it before planning or launching agents for a task, and whenever unsure what the next step of a task is.
---

# Running a task

The main session coordinates; agents build. The coordinator measures, decides, writes the card and
the briefs, launches the agent types in `.claude/agents/`, reads their reports, says when a branch lands,
hands the person their checklists, sends the design its prompt and keeps the backlog. It neither checks nor
mends the work itself, not the last ten lines either (the person, 2026-12-24). It reads maps and reports, not
whole domains: its context carries the decisions, and spending it on edits and test loops is what forces a
compaction.

Load `usage` when opening a card. Mark the coordinator's starting boundary before delegation and record
each round as it ends. Checkpoint with `handoff` at milestones, before a limit or transfer and on a pause.
Propose a new session when the next stage has little use for the old context or repeated compactions lose
decisions. Explain the benefit and keep the session active until the person decides.

## 1. The card

Every task has an issue (the `backlog` skill says how one is made). A task the person asks for gets one too,
straight into In progress. Its `## Card` section, added to the issue's body, is what every agent of the task
reads instead of a long brief; the coordinator saves the body as `card.md` in each agent's scratch folder
(`backlog`, *Taking a card into work*):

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
Base: main at <sha>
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

**One piece in one hand.** Adjacent pieces go to one builder (the person, 2026-12-24). Branches that hold each
other's commits land as one pull request: each run of a merge queue costs a quarter of an hour or more and may fall
by chance. The joined whole is read once by somebody fresh before a release (2026-12-25).

**A design names its size**, in lines added without tests and generated files, and the brief carries it. A branch
that passes twice that stops. A fresh reviewer is then asked first what a version of a third of it would keep, and
answers with a prototype. On 25 December 2026 such a prototype, 390 lines, took the place of 1,750 in the core and did
better, and the app's reconnecting by itself lost two fifths of its lines and the passwords it stored.

A UI card splits by screen as well as by domain. Every turn re-reads the whole context, so a run's cost
grows with the square of its length. One `domain-dev` given the TV shell, Home and the server choice
ran 309 turns to a context of 660k (2026-11-16). Each screen or shell piece is a run of its own, on the
last one's commit. A builder writes its goldens and looks only at the ones it is fixing. The
walk on a device is `qa`'s, never part of a builder's run.
A screen of many frames splits further, by its sections: Settings on the TV, eight frames in one run,
took 609k. A fix found while a builder runs goes to a run of its own, not into the running one's brief.

## 2a. Which model, and how hard it thinks

Use `agent-clis` and the contributor's available tools. Either CLI can coordinate, launch work in the other,
and recover it. Ordinary coordination uses Opus medium or Sol high. For a complex decision use Opus high
or Astra high. Preserve an explicit session choice. Apply the AGENTS.md effort ceiling to every run.

- Give each agent a fresh, bounded brief with the relevant sources, constraints and stop conditions.
  Keep full logs in scratch. Prefer a script for repeatable steps, `runner` for a bounded operation
  and `explorer` for facts. The latter two report evidence and leave decisions to their owners.
  Send visual walks to `qa`. For UI style review use Haiku high or Sol medium with the style role brief.
  Reserve Luna for non-UI style checks. Escalate uncertain findings to a fresh Sonnet or Sol review.
- Use the role's defaults for ordinary work. Raise a difficult build or investigation to high when a
  counterexample or a blocked review warrants it. After two unsuccessful lightweight attempts,
  pass evidence, failed approaches and remaining work to Sonnet or Sol. A permission refusal remains binding.
- Tests are written by a strong model (the person, 2026-12-24): those that run the app itself, `integration_test/` and
  `test/engines`, by Opus high or Astra high, whatever the role's default.
- For high-risk domain review use Opus high or Astra high. Reserve xhigh for a specific unresolved
  architectural question with competing constraints or difficult failure paths. Record why effort changed.
- Only `designer` draws on the design pages. Give a fresh designer one or two review points per round.

**Spend.** How many agents run at once is set by the machine's free memory, not by a count (the person,
2026-12-14 and 2026-12-15): `AGENTS.local.md` gives this machine's numbers — what a builder costs, the headroom to
keep, and no more than two Flutter builders in their test phase at once. Reviews, design and reads are light.
Goldens run in CI on the pull request's head (section 8).

**Who reviews.** A reviewer is never the agent that built the change: it is a fresh agent, given the card, the
branch and the commit range, and nothing of the build's context. Where the contributor has another model
(`AGENTS.local.md`), the reviewer runs on it: on 4–5 Dec 2026 each other model caught bugs the builder and a
same-model reviewer had passed (a muted shade, a tray close that never closed, a lookalike route left open). A
branch in the core, the plugin or what crosses a trust boundary gets a second fresh reviewer, on yet another model
where there is one, and not shown the first review. No review waits for a limit to reset (`agent-clis`, *Which
tool*).

**One heavy job at a time.** `flutter build windows` with a running app, and a Go build of
the core, each take several gigabytes; two of them beside each other and the session's harness stops background
jobs for low memory (it stopped three on 5 Dec 2026). Reviews, analyses and design run beside one heavy job.
Stop the Gradle daemons after an APK build (`android/gradlew --stop`): idle, they hold about 2.5 GB.
A builder in another tool that runs the core's tests is a heavy job too, for as long as they run. A job the harness
stopped for low memory is started again without asking once what crowded it has ended (the person, 2026-12-05);
look first for what survived, since the harness ends the shell and the job's own process may run on (a builder:
`agent-clis`, *A run that stops part-way*).

Blocking review findings go back to the agent that wrote the change, once. After a second blocked round there is no
third patch: a fresh `architect` is asked whether the mechanism is needed at all. On 24 December 2026 a second start
over a broken geo file, five rounds and 611 lines, became a check inside the one start, and the watch for a server
that a network cuts became a ping. A builder that reports it is stuck is followed on the same branch by a new agent,
given the card, the branch and the findings; so is one whose context has passed about 300k tokens when its review
comes: every turn re-reads the whole context, and a fresh agent given the findings costs less
(2026-11-19, a 480k overlay builder).

## 2b. Architecture before implementation

Use both `architect` and `architecture-reviewer` for a new cross-domain contract, a change in resource
ownership or cross-repository architecture, or a material change to VPN lifetime or security guarantees.
For a recurring systemic defect use an architect and review the design if risk warrants it. Use judgment
for large features and migrations. Skip this stage for local fixes, known patterns and prepared UI designs.

The coordinator does not propose how the code should work: whether a defect needs a change, which change, the
threshold or limit that decides it. It brings the facts and the question to `architect`, which reads the code and
proposes; a reviewer checks the proposal where the conditions above hold, and the person decides (the person,
2026-12-22, #887). An agent that measures reports numbers and draws no conclusion from them.

Start with the existing mechanism. Choose the simplest change that meets today's requirements. Limit scope,
prefer deletion and a single owner of each fact, and minimize mutable state. No speculative extension
points, parallel paths or unrelated redesigns. Each extra mechanism needs a concrete case that breaks
the simpler solution. These rules apply to builders and reviewers throughout implementation.

1. Give the architect the card, constraints, pinned sources and a private location for `architecture.md`.
   A finding that the existing design suffices is a valid result.
2. Give a fresh reviewer the same inputs and the proposal. Prefer the other CLI family. Require separate
   checks for correctness and simplicity. Unjustified complexity blocks implementation.
3. The coordinator verifies evidence, constraints and disposition of findings. Resolve disagreement at the
   source, then with a bounded experiment if needed. Reassess with new evidence. If still unresolved,
   escalate the precise question for expert or user judgment. Do not loop or choose by persuasiveness.
4. Record the accepted contract, owners and checks on the card before section 5. Keep product decisions with the
   person. Architecture review never substitutes for implementation reviews in section 7.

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
Card: <scratch folder>/card.md
Domain: <domain>
Base: main at <sha> (reset to it if your worktree started elsewhere and has no commits)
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
- **Name the specification by its heading.** A card keeps a superseded plan beside the person's revision of it;
  the brief says which section is the one to build and that the person's later decisions win. A builder sent to
  B-0179's first plan built the design the person had already revised, and both reviews found its central defect
  (2026-12-09).
- **Ask for the cause, not the symptom**, and for the failing case reproduced before the fix.
- **Done when as commands**, and a report of deviations rather than a claim of success, with the files
  it made that are not part of the deliverable.
- **Its own scratch folder.** Every agent of a session shares one scratchpad, so an agent keeps its files
  in `<scratchpad>/<card>-<role>/` and runs only scripts it wrote there: a script lying elsewhere in the
  scratchpad is another agent's, aimed at another tree.

Where two agents must share one tree rather than worktrees, the `merge-parallel-work` skill, *One tree,
several agents*.

## 7. Review

Require two independent reviewers for core and plugin branches and every trust boundary (section 2a).
Give a `domain-reviewer` the card, domain and commit range. For keys, untrusted inputs or what leaves
the tunnel, assign a `security-reviewer` independently. Require evidence for each finding.
Check a finding as AGENTS.md, *Finishing the work*, says, and say so when a reviewer
turns out to be wrong. Blocking findings go back to that domain's agent
(`SendMessage`), not to a new one — once; then as step 2a says. The last mends of a review are looked at by an agent
that did not make them. The precommit style review still applies.

## 8. The pull request

The repository is `glitch-vpn/glitch`. A task's branch comes off `main`; the local `main` tracks
`origin/main`. The builder runs the tests `dart run tool/areas.dart --files <changed files>` names,
with `flutter test --concurrency=2`.

Landing is a builder's: the one that wrote the branch or a fresh one, whose brief says that it lands it. No other
builder pushes. Before the first push it runs what CI would refuse at once: `dart run tool/areas.dart --check` after
`git add` (a new test file needs an area) and `build_runner` from a clean cache (`.dart_tool/build` removed first),
whose output must leave no diff; the tile's pull request failed on each once (2026-12-17). Then it pushes the branch
and opens the pull request with `gh pr create`. The branch is named after the issue, `<number>-<word>`
(`142-portable-zip`), and the description follows `.github/pull_request_template.md`, whose first line
`Closes #<number>` closes the card at the merge (`backlog`, *Closing*). One pull request is one task, or several as
section 2 says (*One piece in one hand*), with a `Closes` line for each.

CI (`.github/workflows/ci.yml`; `docs/map/release.md`, *What CI runs*) runs on the pull request's head,
not on each commit: the generators' no-diff check, the analyzer, `dart run tool/areas.dart --check`,
the whole suite on Ubuntu, the goldens on Windows and the scenarios on Android and Windows. A failure is fixed on the branch and pushed
again. A golden CI reports moved is redrawn by that pull request's own builder, who looks at every
image it redraws (the `goldens` skill). No whole suite and no golden pass run on this machine.

Once CI is green and the coordinator says so, the builder puts it in the merge queue with `gh pr merge --rebase`;
the queue runs the two jobs on the pull request rebased onto `main` with those ahead of it, then merges. Branch
protection on `main` requires that pull request and the two CI jobs (`docs/map/release.md`, *Branch protection*).
Several pull requests can be open at once. One the queue drops, or that conflicts after another merged, is rebased onto
`origin/main` and pushed again (`merge-parallel-work`). After the pull request merges, bring the local `main` onto
`origin/main` with `git pull --rebase` (a rebase merge gives the commits new hashes), and remove the
worktree with `cmd /c rd /s /q "\\?\<path>"` and its branch (`merge-parallel-work`, *A worktree that will not
delete*).

## 8a. Core and plugin changes: walk on a local link, release once

A change in the core, the sing-tun fork or the plugin is walked on a local link, not on a release:
the fork through a `replace` to its worktree in the core's `go.mod` (or a scratch `-modfile`), the core
built on this machine with mingw into `<core worktree>/build_output/ffi/windows` — `libglitchcore.dll`,
`glitch_vpn_core_service.exe` (`-tags service`) and Wintun's `wintun.dll`, with the Makefile's tags and
ldflags — and the app built with `LIBGLITCHCORE_LOCAL=<core worktree>/build_output/ffi`; a plugin change
through a `pubspec_overrides.yaml` naming its worktree, never committed. Releases and the pin bump come
once the feature has passed the walk. A change of the core or the plugin, the plugin's release commit
included, reaches `main` through a pull request and the merge queue (`gh pr merge --rebase`;
`docs/map/release.md`, *The core's and the plugin's `main`*), and a tag goes only on a commit whose CI is
green: in those two the queue's `merge_group` run for that very commit
(`gh run list -R <repository> --workflow ci.yml --event merge_group --commit <sha>`), which a commit in
the middle of a pull request does not have; in a fork the run of its push. The tag is a step of its own,
after that run reads success, job by job: `gh run list` without those filters mixes other workflows with
CI, and a tag pushed in the same command as a glance at the Wiki's
run left the core an empty `v0.2.50` on a red commit (2026-12-17). A release of the sing-tun fork starts by merging upstream's newest release into `glitch`;
a fork patch that upstream now carries is dropped, not kept beside it (the person, 2026-11-23), in one release for everything it needed; a fix the walk turns up
goes into the same local build, not a release of its own (the person, 2026-11-18).

## 9. QA and the person's checklists

The person wants no walk by hand at all (2026-12-24). What the app does is held by checks that run by themselves
(`docs/qa/agent-flows.md`, *What runs without a walk*), and a path they hold is not walked again. What is still walked
is walked only until a set of checks reaches it, and this list is meant to get empty. A set that
`docs/qa/agent-flows.md` does not say how to run is still to be built.

| Still walked | What takes it |
|---|---|
| Android: the app opened while the tile connects, a second crash, the shortcut, an update to a newer version | more of the checks that outlive the app (`integration_test/outlives`) |
| A phone maker's own order of restarts | the same checks, run on that phone |
| Windows: the tray, the service or the app or the tunnel ending, the Kill switch, an update, an uninstall, the proxy given back | the installed set: the shipped app, checked from outside on GitHub's Windows |
| Windows: the network cut, the power cut, a sign-in with no network | the virtual machine's set |
| The core or the plugin before its release (section 8a) | the engines' tests and the two sets above, on the change |
| A card's own screens, their main actions once | the widget tests and goldens the card brings, and a scenario where the path is new |
| A television | nothing yet |
| A phone that restarts, the system's share window, a real server or site, a second device | nothing yet |

A break that a walk finds becomes a test, at the cheapest level that fails on it. The pull request that brings a check
deletes the section it replaces, with its name in `docs/map/areas/`, and the line here once nothing of it is left.

Launch `qa` with the card and the merged commit. It runs the agent flows the card's `Flows:` line
names, and only those. Skip `qa` when the agent that built the change walked those flows on the commit
the pull request merges, from a build that held it; say so in the close. Give the person the user
checklists the card names, as a short list to tick, in their language. Where no flow section covers a card's screens,
the brief names them.

Those walks are not saved up for a milestone's end: they are walked before the next card is taken, so a defect a
merge brought in is found while it is still that merge's (the person, 2026-11-14).

## 10. Design

If the interface moved, it goes back to the design (`docs/map/design.md`). The coordinator does it.

## 11. Close

- Every defect an agent reported and did not fix: the `backlog` skill — a security defect as a private
  card.
- The card's `## Done` and `## Cost`, as a comment on the issue at the merge (`backlog`, *Closing*). Use the
  `usage` skill's public summary. Keep financial estimates, subscription data, limits and raw logs local.
  - Tell the person: what changed, what is verified and how, what is not, their checklists, decisions
  waiting on them. Short. A user checklist goes to them only for a change they can see on a screen;
  any other walk that section 9 leaves is QA's. Questions for them are collected and asked together, not one
  at a time and not scattered through progress messages: each with what it is about, the options, a recommendation, and the link to
  the frame on the comparison page where it can be seen. They go on one private page (an Artifact), not
  into the chat: each with its options to choose, the design's renders or the app's screenshots beside the option they show,
  and a comment field (the person, 2026-12-16); the chat carries the link;
  once an answer is recorded on its card, the question leaves the page (the person, 2026-11-24). A question
  about what the interface draws or how it moves goes to them only with its visual proposal — the frames, and
  for motion a live page of the options (`design/explorations/`) — so the designer draws it before it is asked
  (the person, 2026-12-15).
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
by a coordinating session of its own (the person, 2026-12-02). A card's Stream field (home, core or tv) names
its stream. A stream starts from its cards: nothing a
stream needs lives only in a session.

- **A session works its own stream.** It launches agents for its cards, edits their issues and their
  place on the board, and files what it finds for another stream's code in Later, for that stream to take.
- **Several pull requests at once.** Each stream's branch is pushed and its pull request opened on
  its own. A branch that conflicts after another merged is rebased onto `origin/main` and pushed
  again.
- **One stream per device.** The phone and the Windows machine belong to home, the stick to tv; an emulator
  belongs to the stream that started it, and no other stream's agent touches them.
- **Goldens run on the pull request.** CI runs them on its head. The pull request's builder redraws
  an image CI reports moved and looks at every image it redraws (the `goldens` skill).
- **The person's questions** are asked by the session whose stream they belong to, on a page of its
  own or in its own chat; a session never answers for another stream.
