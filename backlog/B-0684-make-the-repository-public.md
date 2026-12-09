# B-0684: Make the app's repository public, before v1

Domain: repo, release
Kind: decision
Weight: gets in the way
Found: 2026-12-08, the person (free CI for public repositories; «до v1 можем сделать паблик»)
Related: B-0647, B-0014, B-0158, B-0159, B-0685, B-0686

## What happens
The app's repository is private. GitHub Actions on a private repository has a monthly quota (2,000 minutes, Windows
counted twice), so the merge's full suite runs on this machine instead, about 25 minutes that block every other heavy
job (B-0672's builders waited on it, 2026-12-08). The sibling repositories (libglitchcore, glitch_vpn_core_plugin,
the tun2socks fork) are already public. The product names its source as `github.com/glitch-vpn/glitch-client`.

## What should happen
The repository goes public before v1, once the steps below are done, each ticked here with its commit or link. The
release-only items stay on B-0647 (licences, Google Play, the first tag).

1. Audit, read-only, on this machine:
   - secrets across the whole history and every branch (gitleaks or trufflehog), not only the tree;
   - no card from `backlog/private/` ever committed, nor `AGENTS.local.md`, `.env*`, `key.properties`, `local.properties`;
   - the public cards and walk notes read for what the person does not want shown (their provider's link, real
     addresses from the test devices are allowed by `AGENTS.local.md` but not wanted public by default);
   - the repository's weight (B-0647: 1.07 GiB packed, 411 MB of historical goldens).
2. History, decided with the person (B-0647's rule): edited where something must not go public (`git filter-repo` on
   those commits or paths), or an early stretch collapsed up to a point the cards do not cite; the hashes the cards
   cite mapped to the new ones. A secret found is rotated whatever happens to the history.
3. The branches: `oss` becomes the public `main` (AGENTS.md: «main stays untouched until the cut-over»), the default
   branch; old task branches pruned; branch protection on `main` (the merge's checks required).
4. CI for a public repository: workflows that never hand secrets to a fork's pull request (no `pull_request_target`
   with a checkout of the fork; the release workflow's signing secrets only on tags), least `permissions:`, and the
   merge's full suite moved to CI (`merge_task --remote`: the light checks here, the tests and goldens on a pushed
   check branch, `oss` fast-forwarded on green).
5. For an outside reader (B-0685): README and CONTRIBUTING (how to build, how to run the tests, where the rules live:
   AGENTS.md, `docs/map/`), LICENSE (MPL-2.0 for the sources, present; the shipped binary is a GPL-3.0 combined work,
   `docs/map/release.md`), a SECURITY note (how to report privately).
6. The flip: visibility public; `AGENTS.local.md`'s «no remote or cloud agents while the repository is private»
   revisited with the person; the private-card rule (`backlog/private/`) stays.

## Notes
Moved here from B-0647 on 2026-12-08: the history, secrets, branch and README items; B-0647 keeps the release.

## Audit, 2026-12-08 (step 1)
Run on this machine, read-only, over every branch: gitleaks 8.30.1 (checksum checked), `git log --all` pickaxe.
- Secrets: 22 findings in 3,666 commits, none live — the fixtures' base64 of «hello…» as WireGuard and mihomo keys,
  the design kits' sample passwords and a TEST-NET endpoint (203.0.113.24), a test TLS key for a local server, a
  redaction test's `key=`. The report is redacted and stays in the scratchpad.
- Never committed: any `backlog/private/` card, `AGENTS.local.md`, `.env*` (only `.env.release.example`, placeholders,
  since deleted), `key.properties`, `local.properties`, a keystore.
- Personal data, a decision for the person:
  - the author email: a personal Gmail on 3,747 of 3,753 commits (three under the GitHub noreply, two under another
    Gmail); only a history rewrite changes it;
  - real data in walk notes, allowed for test devices by `AGENTS.local.md` but public once the repository is: the
    AmneziaWG server's address (in `B-0642` and `B-0648` now, three commits in all), the home Wi-Fi's name (`B-0473`,
    two commits), a provider server's name (`B-0246`, two commits), the test phone's adb serial (50 commits; harmless);
  - the Figma file key of the old design file in the `icons-sync` and `tokens-sync` skills.
- Not found: subscription links or tokens in URLs in the cards, docs or skills; the provider's domains.
- Weight: 1.07 GiB packed (B-0647).

## Decision, 2026-12-08 (the person, q129–q137)
- **A new repository, `glitch-vpn/glitch`, whose history starts at oss's first commit.** `f91f18438` (2 Aug 2026,
  the commit that deleted the old client's obfuscated secrets) becomes the root: the 169 commits of the proprietary
  client before it go, the 3,550 after it stay with their dates and messages. Every hash changes; filter-repo rewrites
  the ones in commit messages, and one last commit maps the ones the cards and docs cite.
  Weighed: right. GitHub keeps unreachable commits and pull-request refs inside a repository, readable by hash and
  not removable by its owner, so a rewrite inside `glitch-client` would not remove the old client's keys, and those
  cannot be rotated (the Play Store client is out of the person's hands). All 3,550 commits descend from `f91f18438`
  with no merge, and its tree (512 files) holds no key, address or key-like string.
- **Every author and committer becomes the person's GitHub noreply address** (`--mailmap`), and this checkout's
  `user.email` is set to it. Weighed: right; the personal address would be public for good, and the rewrite changes
  every hash anyway.
- **Real data is scrubbed across the whole history in the same pass** (`--replace-text`): the AmneziaWG server's
  address, the home Wi-Fi's name, the provider server's name, the old Figma file's key (the skills and
  `docs/map/design.md`), the old service's API hosts and TXT scheme in README, the old domain's support address in the
  design pages. The test phone's adb serial stays. Weighed: right; free in the same pass, and the old API still serves
  the Play Store client.
- **Only the last commit's goldens stay in history** (about 411 MB less). Weighed: right; an old commit loses its
  golden tests and nothing else, and Git LFS has quotas on GitHub even for public repositories.
- **`glitch-client` is archived and stays private.** Weighed: right; it is the only remote copy of the proprietary
  history.
- **Issues on, with a bug template; pull requests accepted under MPL-2.0 with no CLA; Discussions off.** The template
  asks for the version, the platform and the log, and forbids pasting a subscription link or a config. Weighed: right;
  clients of this kind keep Issues open and their users paste configs there, and inbound = outbound keeps the licence
  simple.
- **Security reports go to GitHub's private vulnerability reporting**, named in SECURITY.md. Weighed: right; no address
  is published, and only the person sees a report.
- **When: after B-0672's step B merges, with no agent running.** First B-0685's commits on oss; then the rewrite in a
  fresh clone (every local branch rewritten in the same pass, the seven with unmerged work among them); then
  `glitch-vpn/glitch` created private, `main` pushed, gitleaks again over the new history, CI green; then the checkout
  and its worktrees switched over. Visibility turns Public only at the person's separate word. Weighed: right; a running
  agent's later commits would land on the old history.
- **Cloud builders are allowed once the repository is public**; QA on the devices and anything holding keys stays on
  this machine. Weighed: right; the rule's reason was the repository's privacy, memory on this machine is the binding
  limit, and neither `backlog/private/` nor `AGENTS.local.md` is in git, so a cloud agent never sees them.

## Decision, 2026-12-08 (the person, q138)
- **The browser extension's pages leave the repository and its history**: «Extension New», «Extension Old», «Extension
  Store Banners», «Extension Promo Video», `promo-video.jsx` and what only they use. They are copied to the extension's
  own repository, `../chromext`, before the rewrite removes them by path (B-0686). Weighed: right; they are the screens
  of another, commercial product (Premium, Trial, Sign in), not this client's sources, and the archived `glitch-client`
  keeps them too. The shared UI-kit stays.
- **The public repositories' commits move to the noreply address too**: libglitchcore (433 commits under the personal
  address), glitch_vpn_core_plugin (151), the tun2socks and sing-tun forks (only the person's own commits; upstream's
  keep their hashes) and docs. In the same freeze as the app's rewrite: each rewritten with `--mailmap`, every tag
  re-pointed at its rewritten commit (the trees are checked equal tag by tag), each release moved to its tag with its
  assets and their sha256 unchanged, a fork's Go versions tagged anew (the Go proxy keeps the old ones under the old
  names), the pin chain core → plugin → app redone, CI green, then force-pushed at the person's word. From then on every
  repository's `user.email` is the noreply address (the person, 2026-12-08).
  Weighed: right while no one has forked or starred them (0 and 0), since the cost only grows once the app is public.
  It hides the address from `git log` and the commit pages but does not take it back: GitHub's public event feed has
  carried it since each repository went public, and archives of that feed keep it. GitHub's «Block command line pushes
  that expose my email» keeps it from coming back.
- **The author's name becomes the GitHub handle, `max-did-it`, in every repository's rewrite**, both spellings of the name
  («max-did-it», «max-did-it») with every personal address. The same pass replaces the name wherever a tree
  holds it: the copyright lines of libglitchcore's `LICENSE` and `third_party/nolzo/LICENSE`, the plugin's `LICENSE`,
  the app's copy of the core's licence (`assets/licenses/libglitchcore.txt`), and the plugin's two podspecs, whose author
  address is a second personal Gmail (the person, 2026-12-08, q145). What the copyright lines say instead is q146.
  Weighed: right; a real name beside a noreply address identifies the author as well as the address did, and a handle
  is common in open source. The GitHub profile's Name field must not hold the name either.
- **The copyright lines say «The Glitch VPN Authors»** in place of the name (q146). Weighed: right; Go, Chromium and
  Flutter write it so, the line need not change when others contribute, and the history says who wrote what.

## Decision, 2026-12-08 (the person, how work merges once public)
- **GitHub flow, not a merge script.** Once the repository is public, a task's branch reaches `main` through a pull
  request: CI on the PR (the tests on Linux, the goldens on Windows, and a job that runs the analyzer and the areas
  check on each of its commits), `main` protected with those checks required and no force-push, merged with «Rebase and
  merge» so history stays linear with the commits as written; a merge queue when PRs run in parallel. `merge_task`
  becomes the local check before a PR (rebase, per-commit analyze, generators) and opens it; the card moves to Done in
  a commit of the PR. Until the flip the local merge stays. Agents push task branches and open PRs in this repository;
  `main` moves only by a merged PR (the person, 2026-12-08, approving the flow).
  Weighed: right; it is how open repositories work and what outside contributors already do, so agents and contributors
  share one path, and GitHub's required checks and merge queue do what the script's lock and test step did here. The
  check-branch mode first planned would have rebuilt a pull request by hand.
- **`merge_task` goes at the flip; nobody merges through a script** (the person, 2026-12-08). A contributor never runs
  it, and every check it ran locally CI now runs on the PR, each commit included («Each commit»), while GitHub's merge
  queue replaces its lock. Agents take the contributor's path: the checks before each commit (AGENTS.md), a pushed
  branch, `gh pr create`, CI, «Rebase and merge»; the coordinator moves the card to Done in a commit of the PR. The
  planned `--pr` mode was dropped before it merged. Until the flip the local merge stays.
  Weighed: right; one path for agents and people, and what the script added over GitHub was a `gh pr create`.

## Decision, 2026-12-08 (the person, on the rewrite's dry run)
The dry run (`scratchpad/rewrite/`, scripts for the app and the public repositories, proved on mirror clones) found what
the audit missed. Corrected: the tree of `f91f18438` is not clean — `link_parser_test.dart` held a real provider VLESS
config (a client UUID, hosts and a Reality key, on the person's own API, no longer live), and `import_link_test.dart` an
Incy subscription URL with its token. Also a second AmneziaWG address, home paths in two cards, the PC's name, and
`android/app/glitch_vpn.lnk` holding a home path, the machine's name and a Windows SID.
- **All of it goes**: replaced in every blob of the history, and in the tree before the rewrite — the two tests get
  made-up values, the shortcut is deleted. Weighed: right; a dead credential still names the person's API, and fixtures
  are made up or redacted (AGENTS.md).
- **`docs/happ/` goes from the tree and the history**: Happ's own pages, under a licence nobody checked. Weighed: right;
  another project's docs cannot be republished without one.
- **A sample server's name and two IPs in the design's samples, possibly real, become placeholders**, in the
  code, the design and the goldens before the rewrite, and in the history by it. Weighed: right; they may be real, and a
  placeholder costs nothing.
- **Before force-pushing the core's tags, its `release.yml` is turned off**: it runs on every `v*` tag and would rebuild
  the release assets, changing the sha256 the plugin pins.

## Decision, 2026-12-09 (the person, the move)
- **`glitch-vpn/glitch` is created private and the rewritten history pushed** once the design's cards and UI-kit are in
  English and no agent runs. Weighed: right; gitleaks and CI are checked on a copy nobody else sees, and visibility stays
  the person's separate word.
- **The public repositories are force-pushed in the same freeze**, confirmed after the trade was set out again: only
  identities and copyright lines change, every hash moves, the core's tags and 46 releases are re-pointed with their
  assets unchanged, and the core's `release.yml` is off while its tags move. Weighed: right; 0 forks and 0 stars make
  now the cheapest moment, though GitHub's public event feed already carried the address, so the gain is `git log` and
  the commit pages, not the address itself.
- **The explorations and the design-system skill's quotes are translated after the move**, in the new repository and
  before the flip. Weighed: right; the rewrite does not depend on the pages' text, and no open branch has to cross it.

## Decision, 2026-12-09 (the person, how a task reaches main)
A task goes: into work, a branch, the work, the tests `tool/areas.dart` names run locally, a pull request, CI runs the
whole suite and the goldens on GitHub's runners, fixes until it is green, the pull request merged. No whole suite on
this machine and no check of each commit: CI's «Each commit» job goes, and `merge_task` goes at the move.
Weighed: right; the local merge spent 15–20 minutes of this machine on every branch, the whole suite included for a
branch with no Dart in it, and every failed attempt spent them again; analysing each commit buys `git bisect` on every
commit, which a project of one person has not needed. Clients of this kind run CI on a pull request's head. What it
changes: CI is what gates `main` (branch protection requires its two jobs), a test outside the changed areas fails on
the pull request rather than on this machine, and the coordinator works on while CI runs.

## Progress, 2026-12-09: the move
- The public repositories rewritten on fresh clones and force-pushed with leases (each remote first checked to equal the
  clone): libglitchcore 49 refs (403 commits, the copyright line in `LICENSE` and `third_party/nolzo/LICENSE` only),
  glitch_vpn_core_plugin 51 refs (151 commits, `LICENSE` and both podspecs' author), tun2socks 11 and sing-tun 11
  (only the person's commits; upstream's hashes kept, trees unchanged, so the Go sums of v2.7.6 and
  v0.4.29-glitch.1 hold). The release workflows of the core and of tun2socks were off for the push and are back on.
  The core's 47 releases kept their assets on the moved tags, none became a draft; v0.2.44's zip still hashes to the
  plugin's pin. gitleaks: test fixtures only, as before the rewrite.
- The app rewritten from the checkout (3671 commits, one identity, nothing of `replace.txt` left in any commit, blob,
  identity or message; 1256 app, 193 core, 83 plugin and 14 fork hashes re-pointed in the cards and docs, and the
  plugin's resolved-ref in `pubspec.lock`), pushed as `main` of the private `glitch-vpn/glitch`. gitleaks: made-up keys
  in tests and design samples.
- This checkout, its worktrees and branches, and the local core, plugin and fork checkouts moved onto the rewritten
  commits; `origin` is `glitch-vpn/glitch`, the old repository stays as the remote `glitch-client`, its old `main` as
  `pre-oss-main`. Worktrees of finished core and plugin cards stay on their old commits.

## Decision, 2026-12-09 (the person, the flip)
«репу открывай, мастер защиту включай»: `glitch-vpn/glitch` is public, and the ruleset on `main` is on (a pull request,
the CI jobs «Analyze and test» and «Goldens» passing on an up-to-date branch, a linear history, no force-push, no
deletion); rebase merges only, auto-merge allowed, a merged branch deleted.
Weighed: right; everything the flip waited for was done — the history rewritten with nothing real or private left in
any commit, the design in English, the pull-request flow and CI, the README, CONTRIBUTING and SECURITY — and the open
pull requests merge as well in a public repository. What it changes: `main` moves only through a green pull request,
CI minutes are free, and cloud builders are allowed (AGENTS.local.md, the person 2026-12-08). The social preview is
the person's to upload: GitHub has no API for it; the picture is exported from K52.

## Done
Public on 2026-12-09 with the ruleset on. The old private repository `glitch-vpn/glitch-client` stays as the backup
until it is archived.

## Decision, 2026-12-09 (the person, the merge queue)
Pull requests reach `main` through GitHub's merge queue, CI running on its merge groups.
Weighed: right; with every pull request closing its card on the board, the strict up-to-date rule made each merge stale
the others and cost another run of CI apiece, serially; the queue keeps the same guarantee — `main` moves only on checks
run against it with the pull requests ahead — without the wait, which is how projects with several open pull requests
merge. What it changes: `ci.yml` runs on `merge_group`, the ruleset gains the queue, and a pull request whose board edit
no longer rebases cleanly leaves the queue and is rebased by hand.
