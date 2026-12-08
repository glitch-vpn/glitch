# B-0685: Present the repository to an outside reader

Domain: repo, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-08, the person («Readme написать, оформить его по красоте, с баннером»)
Related: B-0684, B-0647

## What happens
`README.md` describes the proprietary client this one grew out of: its API protection, its DNS TXT scheme, its
obfuscated secrets, its Microsoft Store and Google Play builds. There is no CONTRIBUTING or SECURITY.md, the issue
templates predate the decisions of B-0684, and the product names its source as `github.com/glitch-vpn/glitch-client`.

## What should happen
On oss, before B-0684's rewrite:
- `README.md` for someone who lands on the repository. It has a banner (dark and light through `<picture>`), badges
  (CI, licence, platforms, the community chat), the client in one paragraph, what it does, screenshots of the phone,
  the desktop and the TV, where to get it, how to build it from source, where the rules live (AGENTS.md, `docs/map/`),
  how to contribute, how to report a vulnerability, the licence (MPL-2.0 sources; the shipped binary is a GPL-3.0
  combined work) and the engines it is built on. It describes the finished client in the present tense (AGENTS.md,
  *How copy reads*).
- The banner and GitHub's social preview (1280×640) are drawn on the design pages by the `designer` and exported as
  PNG. The screenshots show built frames only, with made-up servers.
- `CONTRIBUTING.md`, `SECURITY.md` (GitHub's private vulnerability reporting) and `.github/ISSUE_TEMPLATE/` as B-0684
  decided: the bug template asks for the version, the platform and the log, and forbids a subscription link or a
  config; questions go to the community chat.
- `glitch-vpn/glitch-client` becomes `glitch-vpn/glitch` wherever the product or the rules name it: About ›
  Open-source licences (`licence_catalogue_provider.dart`), the update check's release path (`release_manifest.dart`)
  and AGENTS.md's hard rule. `glitch-client` has no release, so no installed build loses its updates.

## Notes
The person also plans a Telegram community for support and news (2026-12-08); its shape is asked on the questions
page, and its link goes into the README and the issue templates.
